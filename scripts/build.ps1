param(
  [string]$SourceDir = (Join-Path (Split-Path $PSScriptRoot -Parent | Split-Path -Parent) 'RepowerVPN-source-1.1.0-warp\repower'),
  [string]$ApktoolJar = (Join-Path $env:TEMP 'apktool_2.9.3.jar'),
  [string]$OutputPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'RepowerVpn-1.3.0-v15.apk'),
  [string]$KeyStore,
  [string]$KeyAlias = 'repower',
  [switch]$UseDebugKey
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$sdk = if ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } else { $env:ANDROID_HOME }
if (-not $sdk) { throw 'Set ANDROID_SDK_ROOT or ANDROID_HOME to your Android SDK directory.' }
$buildTools = Join-Path $sdk 'build-tools\34.0.0'
$androidJar = Join-Path $sdk 'platforms\android-34\android.jar'
$javac = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME 'bin\javac.exe' } else { $null }
$d8 = Join-Path $buildTools 'd8.bat'
$zipalign = Join-Path $buildTools 'zipalign.exe'
$apksigner = Join-Path $buildTools 'apksigner.bat'
$aapt = Join-Path $buildTools 'aapt.exe'
if (-not $javac -or -not (Test-Path $javac -PathType Leaf)) {
  $javac = (Get-Command javac -ErrorAction Stop).Source
}
foreach ($file in @($ApktoolJar, $androidJar, $d8, $javac, $zipalign, $apksigner, $aapt)) {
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
  if (-not $env:KS_PASS) {
    $securePassword = Read-Host 'Keystore password (entered locally; not saved)' -AsSecureString
    $passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
    try { $env:KS_PASS = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer) }
  }
}

$work = Join-Path $env:TEMP ("repower-v130-build-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
$app = Join-Path $work 'app'
$updaterClasses = Join-Path $work 'updater-classes'
$updaterDex = Join-Path $work 'updater-dex'
$classes5 = Join-Path $work 'classes5.dex'
$unsigned = Join-Path $work 'Repower-unsigned.apk'
$aligned = Join-Path $work 'Repower-aligned.apk'
$outputFullPath = [IO.Path]::GetFullPath($OutputPath)

try {
  New-Item -ItemType Directory -Path $updaterClasses, $updaterDex | Out-Null
  $javaSources = @(
    (Join-Path $repo 'java_src\DeltaPatch.java'),
    (Join-Path $repo 'java_src\NetworkPolicy.java'),
    (Join-Path $repo 'java_src\DeltaUpdateManager.java'),
    (Join-Path $repo 'java_src\ContentPackManager.java'),
    (Join-Path $repo 'java_src\OAuthPkce.java'),
    (Join-Path $repo 'java_src\MozillaOAuthConfig.java'),
    (Join-Path $repo 'java_src\MozillaTokenStore.java'),
    (Join-Path $repo 'java_src\MozillaAuthManager.java'),
    (Join-Path $repo 'java_src\UpdateInstallReceiver.java'),
    (Join-Path $repo 'java_src\BrowserActivity.java'),
    (Join-Path $repo 'java_src\FenixCrypto.java'),
    (Join-Path $repo 'java_src\FenixRoots.java'),
    (Join-Path $repo 'java_src\FenixHttp.java'),
    (Join-Path $repo 'java_src\FenixAuth.java'),
    (Join-Path $repo 'java_src\FenixGuardian.java'),
    (Join-Path $repo 'java_src\FenixServers.java'),
    (Join-Path $repo 'java_src\FenixStore.java'),
    (Join-Path $repo 'java_src\FenixConfig.java'),
    (Join-Path $repo 'java_src\FenixEngine.java'),
    (Join-Path $repo 'java_src\FenixWebViewAuth.java'),
    (Join-Path $repo 'java_src\OAuthWebViewActivity.java'),
    (Join-Path $repo 'java_src\NativeLoginActivity.java'),
    (Join-Path $repo 'java_src\LoginChoiceActivity.java'),
    (Join-Path $repo 'java_src\FenixConnectActivity.java'),
    (Join-Path $repo 'java_src\FenixOAuth.java')
  )
  $classpath = "$androidJar"
  $jsonJavaJar = Join-Path $repo 'libs\json-20240303.jar'
  if (Test-Path $jsonJavaJar) { $classpath = (@($jsonJavaJar) + @($classpath)) -join ';' }
  $okhttpJar = Join-Path $repo 'libs\okhttp-3.14.9.jar'
  $okioJar = Join-Path $repo 'libs\okio-1.17.2.jar'
  if (Test-Path $okhttpJar) { $classpath = (@($okhttpJar, $okioJar) + @($classpath)) -join ';' }

  & $javac -encoding UTF-8 -source 8 -target 8 -classpath $classpath -d $updaterClasses $javaSources
  if ($LASTEXITCODE -ne 0) { throw "Java compilation failed with exit code $LASTEXITCODE" }
  $classFiles = @(Get-ChildItem -Path $updaterClasses -Recurse -Filter '*.class' | Select-Object -ExpandProperty FullName)
  $argFile1 = Join-Path $env:TEMP ("d8-args-" + $PID + ".txt")
  $classFiles | Out-File -FilePath $argFile1 -Encoding ASCII
  & $d8 --min-api 24 --lib $androidJar --output $updaterDex "@$argFile1"
  if ($LASTEXITCODE -ne 0) { throw "App DEX conversion failed with exit code $LASTEXITCODE" }
  Copy-Item (Join-Path $updaterDex 'classes.dex') $classes5

  Copy-Item -Path (Join-Path $repo 'app') -Destination $work -Recurse
  foreach ($abi in $abis) {
    $libDir = Join-Path $app "lib\$abi"
    New-Item -ItemType Directory -Path $libDir -Force | Out-Null
    Copy-Item (Join-Path $SourceDir "app\lib\$abi\libgojni.so") $libDir -Force
  }

  & java -jar $ApktoolJar b -f --use-aapt2 $app -o $unsigned
  if ($LASTEXITCODE -ne 0) { throw "apktool build failed with exit code $LASTEXITCODE" }

  $pyLines = @(
    'import os, sys, zipfile'
    'apk, repo, source, classes5 = sys.argv[1:]'
    'with zipfile.ZipFile(apk, "a", compression=zipfile.ZIP_DEFLATED) as archive:'
    '    existing = set(archive.namelist())'
    '    for name in ("build_classes2.dex", "build_classes3.dex", "build_classes4.dex"):'
    '        entry = name.replace("build_", "")'
    '        if entry not in existing:'
    '            archive.write(os.path.join(repo, "prebuilt", name), entry)'
    '            existing.add(entry)'
    '    if "classes5.dex" not in existing:'
    '        archive.write(classes5, "classes5.dex")'
    '        existing.add("classes5.dex")'
    '    for abi in ("arm64-v8a", "armeabi-v7a", "x86", "x86_64"):'
    '        entry = "lib/{}/libgojni.so".format(abi)'
    '        if entry not in existing:'
    '            archive.write(os.path.join(source, "app", "lib", abi, "libgojni.so"), entry)'
    '            existing.add(entry)'
    '    dex = sorted(n for n in existing if n.startswith("classes") and n.endswith(".dex"))'
    '    gojni = sorted(n for n in existing if n.startswith("lib/") and n.endswith("/libgojni.so"))'
    '    if len(dex) < 5 or len(gojni) != 4:'
    '        raise SystemExit("APK is missing required DEX or native libraries")'
    '    print("DEX files: {}; gojni ABIs: {}".format(len(dex), len(gojni)))'
  )
  ($pyLines -join "`n") | & python - $unsigned $repo $SourceDir $classes5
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