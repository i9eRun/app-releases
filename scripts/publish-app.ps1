param(
    [Parameter(Mandatory=$true)][string]$AppId,
    [Parameter(Mandatory=$true)][string]$AppName,
    [string]$Icon = "📱",
    [string]$Category = "Android 앱",
    [string]$Description = "",
    [Parameter(Mandatory=$true)][string]$VersionName,
    [Parameter(Mandatory=$true)][int]$VersionCode,
    [Parameter(Mandatory=$true)][string]$ApkPath,
    [string]$ReleaseNotes = "새로운 기능 및 안정성 개선",
    [string]$HubOwner = "i9eRun",
    [string]$HubRepo = "app-releases"
)

$ErrorActionPreference = "Stop"
$gh = if (Get-Command gh -ErrorAction SilentlyContinue) { "gh" } else { "C:\Program Files\GitHub CLI\gh.exe" }
$repoRoot = Split-Path -Parent $PSScriptRoot
$cleanVer = $VersionName.TrimStart("v", "V")
$releaseTag = "$AppId-v$cleanVer"
$apkFileName = "$AppId.apk"

if (-not (Test-Path $ApkPath)) {
    throw "APK 파일을 찾을 수 없습니다: $ApkPath"
}

$apkSize = (Get-Item $ApkPath).Length
$tempApk = Join-Path $env:TEMP $apkFileName
Copy-Item $ApkPath $tempApk -Force

$downloadUrl = "https://github.com/$HubOwner/$HubRepo/releases/download/$releaseTag/$apkFileName"
$releasePageUrl = "https://github.com/$HubOwner/$HubRepo/releases/tag/$releaseTag"

# 1. 앱별 latest.json 갱신
$appDir = Join-Path $repoRoot "apps\$AppId"
New-Item -ItemType Directory -Force -Path $appDir | Out-Null
$manifestObj = [ordered]@{
    appId = $AppId
    appName = $AppName
    versionName = $cleanVer
    versionCode = $VersionCode
    releaseTag = $releaseTag
    apkDownloadUrl = $downloadUrl
    releasePageUrl = $releasePageUrl
    releaseNotes = $ReleaseNotes
    apkSizeBytes = $apkSize
    updatedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
}
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$manifestPath = Join-Path $appDir "latest.json"
[IO.File]::WriteAllText($manifestPath, ($manifestObj | ConvertTo-Json -Depth 4), $utf8NoBom)

# 2. catalog.json에 새 앱이면 자동 추가
$catalogPath = Join-Path $repoRoot "catalog.json"
$catalog = Get-Content -Raw -Path $catalogPath -Encoding UTF8 | ConvertFrom-Json
$existing = $catalog.apps | Where-Object { $_.appId -eq $AppId }
if (-not $existing) {
    $newEntry = [PSCustomObject]@{
        appId = $AppId
        appName = $AppName
        icon = $Icon
        category = $Category
        description = $Description
        manifestPath = "apps/$AppId/latest.json"
    }
    $catalog.apps = @($catalog.apps) + $newEntry
    [IO.File]::WriteAllText($catalogPath, ($catalog | ConvertTo-Json -Depth 5), $utf8NoBom)
}

# 3. Git 커밋 & 푸시
Push-Location $repoRoot
git add "apps/$AppId/latest.json" catalog.json scripts/publish-app.ps1
$diffOut = git diff --cached --name-only
if ($diffOut) {
    git -c user.name="i9eRun" -c user.email="i9eRun@users.noreply.github.com" commit -m "Release $AppId v$cleanVer"
    git push origin main
}
Pop-Location

# 4. GitHub Release 생성/갱신 및 APK 업로드
$prevPref = $ErrorActionPreference
$ErrorActionPreference = "Continue"
& $gh release view $releaseTag --repo "$HubOwner/$HubRepo" 2>&1 | Out-Null
$exists = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = $prevPref

if ($exists) {
    & $gh release upload $releaseTag $tempApk --repo "$HubOwner/$HubRepo" --clobber
    & $gh release edit $releaseTag --repo "$HubOwner/$HubRepo" --title "$AppName v$cleanVer" --notes $ReleaseNotes
} else {
    & $gh release create $releaseTag $tempApk --repo "$HubOwner/$HubRepo" --title "$AppName v$cleanVer" --notes $ReleaseNotes
}

Write-Output "Published $AppId v$cleanVer -> $downloadUrl"
