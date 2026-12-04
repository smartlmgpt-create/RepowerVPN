param(
  [string]$SourceDir = (Join-Path (Split-Path $PSScriptRoot -Parent | Split-Path -Parent) 'RepowerVPN-source-1.1.0-warp\repower'),
  [string]$ApktoolJar = (Join-Path $env:TEMP 'apktool_2.9.3.jar'),
  [string]$OutputPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'RepowerVpn-1.2.0.apk'),
  [string]$KeyStore,
  [string]$KeyAlias = 'repower',
  [switch]$UseDebugKey
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$sdk = if ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } else { $env:ANDROID_HOME }
if (-not $sdk) { throw 'Set ANDROID_SDK_ROOT or ANDROID_HOME to your Android SDK directory.' }
$buildTools = Join-Path $sdk 'build-tools\34.0.0'
$zipalign = Join-Path $buildTools 'zipalign.exe'
$apksigner = Join-Path $buildTools 'apksigner.bat'
$aapt = Join-Path $buildTools 'aapt.exe'
foreach ($file in @($ApktoolJar, $zipalign, $apksigner, $aapt)) {
  if (-not (Test-Path $file -PathType Leaf)) { throw "Required build tool not found: $file" }
}

$abis = @('arm64-v8a', 'armeabi-v7a', 'x86', 'x86_64')
foreach ($abi in $abis) {
  $native = Join-Path $SourceDir "app\lib\$abi\libgojni.so"
  if (-not (Test-Path $native -PathType Leaf)) { throw "Required native library not found: $native" }
}
foreach ($dex in @('build_classes2.dex', 'build_classes3.dex', 'build_classes4.dex')) {
  if (-not (Test-Path (Join-Path $repo "prebuilt\$dex") -PathType Leaf)) { throw "Required DEX not found: $dex" }
}

if ($UseDebugKey) {
  $KeyStore = Join-Path $env:USERPROFILE '.android\debug.keystore'
  $KeyAlias = 'androiddebugkey'
  if (-not (Test-Path $KeyStore -PathType Leaf)) { throw "Android debug keystore not found: $KeyStore" }
  $env:KS_PASS = 'android'
} else {
  if (-not $KeyStore) { $KeyStore = Join-Path $SourceDir 'repower.keystore' }
  if (-not (Test-Path $KeyStore -PathType Leaf)) { throw "Signing keystore not found: $KeyStore" }
  $securePassword = Read-Host 'Keystore password (entered locally; not saved)' -AsSecureString
  $passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
  try { $env:KS_PASS = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer) }
  finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer) }
}

$work = Join-Path $env:TEMP ("repower-v120-build-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
$app = Join-Path $work 'app'
$unsigned = Join-Path $work 'Repower-unsigned.apk'
$aligned = Join-Path $work 'Repower-aligned.apk'
$outputFullPath = [IO.Path]::GetFullPath($OutputPath)

try {
  Copy-Item -Path (Join-Path $repo 'app') -Destination $work -Recurse
  foreach ($abi in $abis) {
    $libDir = Join-Path $app "lib\$abi"
    New-Item -ItemType Directory -Path $libDir -Force | Out-Null
    Copy-Item (Join-Path $SourceDir "app\lib\$abi\libgojni.so") $libDir -Force
  }

  & java -jar $ApktoolJar b -f --use-aapt2 $app -o $unsigned
  if ($LASTEXITCODE -ne 0) { throw "apktool build failed with exit code $LASTEXITCODE" }

  $injectScript = @'
import os
import sys
import zipfile

apk, repo, source = sys.argv[1:]
with zipfile.ZipFile(apk, "a", compression=zipfile.ZIP_DEFLATED) as archive:
    existing = set(archive.namelist())
    for name in ("build_classes2.dex", "build_classes3.dex", "build_classes4.dex"):
        entry = name.replace("build_", "")
        if entry not in existing:
            archive.write(os.path.join(repo, "prebuilt", name), entry)
            existing.add(entry)
    for abi in ("arm64-v8a", "armeabi-v7a", "x86", "x86_64"):
        entry = "lib/{}/libgojni.so".format(abi)
        if entry not in existing:
            archive.write(os.path.join(source, "app", "lib", abi, "libgojni.so"), entry)
            existing.add(entry)
    dex = sorted(name for name in existing if name.startswith("classes") and name.endswith(".dex"))
    libs = sorted(name for name in existing if name.startswith("lib/") and name.endswith("/libgojni.so"))
    if len(dex) < 4 or len(libs) != 4:
        raise SystemExit("APK is missing required DEX or native libraries")
    print("DEX files: {}; native ABI libraries: {}".format(len(dex), len(libs)))
'@
  $injectScript | & python - $unsigned $repo $SourceDir
  if ($LASTEXITCODE -ne 0) { throw "APK packaging failed with exit code $LASTEXITCODE" }

  & $zipalign -f -p 4 $unsigned $aligned
  if ($LASTEXITCODE -ne 0) { throw "zipalign failed with exit code $LASTEXITCODE" }
  & $apksigner sign --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true `
    --ks $KeyStore --ks-pass env:KS_PASS --ks-key-alias $KeyAlias --key-pass env:KS_PASS `
    --out $outputFullPath $aligned
  if ($LASTEXITCODE -ne 0) { throw "APK signing failed with exit code $LASTEXITCODE" }

  & $apksigner verify $outputFullPath
  if ($LASTEXITCODE -ne 0) { throw 'APK signature verification failed.' }
  & $zipalign -c -p 4 $outputFullPath
  if ($LASTEXITCODE -ne 0) { throw 'APK alignment verification failed.' }
  & $aapt dump badging $outputFullPath | Select-String '^(package|launchable-activity|native-code)'
  Get-Item $outputFullPath | Select-Object FullName, Length
}
finally {
  Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item Env:\KS_PASS -ErrorAction SilentlyContinue
}
