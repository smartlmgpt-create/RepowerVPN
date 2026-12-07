param(
  [ValidateSet('AssetPack', 'ContentPack', 'DeltaRelease')]
  [string]$Mode = 'AssetPack',
  [int]$Version = 0,
  [int]$MinVersionCode = 15,
  [int]$MaxVersionCode = 999,
  [string]$DescriptionFa = 'به‌روزرسانی رابط کاربری و تنظیمات سبک بدون نیاز به نصب مجدد',
  [string]$DescriptionEn = 'Lightweight UI and configuration pack update without APK reinstall',
  [string]$DescriptionRu = 'Лёгкое обновление интерфейса и конфигурации без переустановки APK',
  [string[]]$IncludeFiles = @('app\assets\index.html', 'app\assets\config.json'),
  [string]$BaseApk,
  [string]$TargetApk,
  [int]$FromVersionCode = 15,
  [string]$VersionName,
  [int]$VersionCode,
  [switch]$Push
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if ($Mode -eq 'AssetPack') {
  Add-Type -AssemblyName System.IO.Compression
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $dir = Join-Path $repo 'updates\asset-packs'
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  $manPath = Join-Path $dir 'manifest.json'
  if ($Version -le 0) {
    $Version = 1
    if (Test-Path $manPath) {
      $prev = Get-Content -Raw -Encoding UTF8 $manPath | ConvertFrom-Json
      if ($prev.version) { $Version = [int]$prev.version + 1 }
    }
  }
  $zipName = "asset-pack-$Version.zip"
  $zipPath = Join-Path $dir $zipName
  if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
  $assetsRoot = Join-Path $repo 'app\assets'
  $zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
  try {
    foreach ($rel in $IncludeFiles) {
      $full = if ([IO.Path]::IsPathRooted($rel)) { $rel } else { Join-Path $repo $rel }
      if (-not (Test-Path $full -PathType Leaf)) { throw "Missing asset file: $full" }
      $entryName = if ($full.StartsWith($assetsRoot, [StringComparison]::OrdinalIgnoreCase)) {
        $full.Substring($assetsRoot.Length + 1).Replace('\', '/')
      } else { [IO.Path]::GetFileName($full) }
      [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $full, $entryName, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
  } finally { $zip.Dispose() }
  $bytes = [IO.File]::ReadAllBytes($zipPath)
  $sha = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
  $manifest = [ordered]@{
    schema = 1; packageName = 'io.repower.vpn'; version = $Version
    minVersionCode = $MinVersionCode; maxVersionCode = $MaxVersionCode
    file = $zipName; size = $bytes.Length; sha256 = $sha
    description = [ordered]@{ fa = $DescriptionFa; en = $DescriptionEn; ru = $DescriptionRu }
  }
  [IO.File]::WriteAllText($manPath, (($manifest | ConvertTo-Json -Depth 6) + "`n"), $utf8NoBom)
  Write-Host "Created $zipName ($([math]::Round($bytes.Length/1KB,1)) KB, sha256=$sha)" -ForegroundColor Green
} elseif ($Mode -eq 'ContentPack') {
  if ($Version -le 0) { throw 'Specify -Version for ContentPack' }
  $packFile = Join-Path $repo "updates\content-packs\content-pack-$Version.json"
  & python (Join-Path $repo 'scripts\create_content_pack_manifest.py') --pack-file $packFile --version $Version --min-version-code $MinVersionCode --description-fa $DescriptionFa --description-en $DescriptionEn --description-ru $DescriptionRu
  if ($LASTEXITCODE -ne 0) { throw 'create_content_pack_manifest.py failed' }
} elseif ($Mode -eq 'DeltaRelease') {
  if (-not $BaseApk -or -not $TargetApk -or -not $VersionName -or $VersionCode -le 0) { throw 'Provide -BaseApk, -TargetApk, -VersionName, -VersionCode' }
  $outDir = Join-Path $repo "updates\release-$VersionName-v$VersionCode"
  & python (Join-Path $repo 'scripts\create_delta_release.py') --base-apk $BaseApk --target-apk $TargetApk --from-version-code $FromVersionCode --version-name $VersionName --version-code $VersionCode --output-dir $outDir
  if ($LASTEXITCODE -ne 0) { throw 'create_delta_release.py failed' }
  $relMan = Get-Content -Raw -Encoding UTF8 (Join-Path $outDir 'update-manifest.json') | ConvertFrom-Json
  $relMan | Add-Member -NotePropertyName tag -NotePropertyValue "v$VersionName" -Force
  [IO.File]::WriteAllText((Join-Path $repo 'updates\release-manifest.json'), (($relMan | ConvertTo-Json -Depth 8) + "`n"), $utf8NoBom)
  Write-Host "Delta release files in $outDir + updates/release-manifest.json" -ForegroundColor Green
}
if ($Push) {
  & git -C $repo add updates/
  & git -C $repo commit -m "updates: publish $Mode v$Version"
  & git -C $repo push origin main
}