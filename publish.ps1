# 새 버전을 릴리스에 올리고 updates.json 을 고친 뒤 푸시한다.
param(
    [Parameter(Mandatory)][string]$App,
    [Parameter(Mandatory)][string]$Version,
    [Parameter(Mandatory)][string]$File,
    [string]$Notes = ""
)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$Version = $Version.TrimStart("v", "V")
if ($App -notmatch '^[a-z0-9_-]+$') { throw "앱 이름은 영소문자·숫자·-·_ 만" }
if ($Version -notmatch '^\d+\.\d+(\.\d+)?$') { throw "버전 형식: 0.1.6" }
$item = Get-Item $File
$name = $item.Name
$tag = "$App-v$Version"
$sha = (Get-FileHash $item.FullName -Algorithm SHA256).Hash.ToLower()

git pull --ff-only | Out-Null
$exists = $true
try { gh release view $tag 2>$null | Out-Null } catch { $exists = $false }
if ($LASTEXITCODE -ne 0) { $exists = $false }
if ($exists) {
    gh release upload $tag $item.FullName --clobber
} else {
    gh release create $tag $item.FullName --title "$App $Version" --notes $(if ($Notes) { $Notes } else { "$App $Version" })
}
if ($LASTEXITCODE -ne 0) { throw "릴리스 올리기 실패" }

$path = Join-Path $PSScriptRoot "updates.json"
$m = Get-Content $path -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable
if (-not $m.apps) { $m.apps = [ordered]@{} }
$m.apps[$App] = [ordered]@{
    version   = $Version
    url       = "https://github.com/cocochrispark/update/releases/download/$tag/$name"
    sha256    = $sha
    size      = $item.Length
    notes     = $Notes
    published = (Get-Date -Format "yyyy-MM-dd")
}
($m | ConvertTo-Json -Depth 5) + "`n" | Set-Content $path -Encoding utf8NoBOM -NoNewline

# 올라간 파일이 목록과 맞는지 받아서 확인한다.
$tmp = Join-Path ([IO.Path]::GetTempPath()) "update_check_$App.bin"
Invoke-WebRequest $m.apps[$App].url -OutFile $tmp -UseBasicParsing
$ok = (Get-FileHash $tmp -Algorithm SHA256).Hash.ToLower() -eq $sha
Remove-Item $tmp -Force
if (-not $ok) { git checkout -- updates.json; throw "올라간 파일의 해시가 다릅니다" }

git add updates.json
git commit -m "$App $Version" | Out-Null
git push
Write-Host "완료: $App $Version ($sha)"
