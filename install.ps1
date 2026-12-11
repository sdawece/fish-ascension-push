param([string]$DshHome = "$env:USERPROFILE\.dsh")
$ErrorActionPreference = 'Stop'
$DshHome = [System.IO.Path]::GetFullPath($DshHome)
$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = [System.IO.Path]::GetFullPath((Join-Path $DshHome 'plugins\fish-ascension-push'))
$profileDir = Join-Path $DshHome 'profiles\desktop'
$pkgPath = Join-Path $profileDir 'package.json'
$patchPath = Join-Path $profileDir 'cordis.patch.yml'
Write-Host ("来源: " + $src)
Write-Host ("目标: " + $dest)
if (-not (Test-Path $profileDir)) { throw ("找不到 DSH 配置目录: " + $profileDir + " ，请确认 DSH Desktop 已安装并启动过一次") }
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item -Path (Join-Path $src '*.js'),(Join-Path $src 'package.json'),(Join-Path $src 'cordis.patch.yml'),(Join-Path $src 'README.md') -Destination $dest -Force
Write-Host '插件文件已复制。'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
Copy-Item $pkgPath ($pkgPath + ".bak-" + $stamp)
$pkg = Get-Content $pkgPath -Raw | ConvertFrom-Json
$link = 'link:' + ($dest -replace '\\','/')
if (-not $pkg.dependencies) { $pkg | Add-Member -NotePropertyName dependencies -NotePropertyValue ([pscustomobject]@{}) }
$depName = '@local/fish-ascension-push'
if ($pkg.dependencies.PSObject.Properties.Name -notcontains $depName) {
  $pkg.dependencies | Add-Member -NotePropertyName $depName -NotePropertyValue $link
  Write-Host '已写入依赖。'
} else { Write-Host '依赖已存在，跳过。' }
$bundles = @($pkg.dsh.profile.bundles)
if ($bundles -notcontains $depName) {
  $bundles = $bundles + $depName
  $pkg.dsh.profile.bundles = $bundles
  Write-Host '已加入 bundles。'
} else { Write-Host 'bundles 已包含，跳过。' }
$json = $pkg | ConvertTo-Json -Depth 20
[System.IO.File]::WriteAllText($pkgPath, $json, (New-Object System.Text.UTF8Encoding($false)))
Copy-Item $patchPath ($patchPath + ".bak-" + $stamp)
$patch = Get-Content $patchPath -Raw
if ($patch -notmatch 'fish-ascension-push') {
  $nl = [Environment]::NewLine
  $entry = "# 鱼跃仙门提醒插件" + $nl + "- insert:" + $nl + "    - id: fish-ascension-push" + $nl + "      name: " + [char]34 + "@local/fish-ascension-push" + [char]34 + $nl + $nl
  $patch = $entry + $patch
  [System.IO.File]::WriteAllText($patchPath, $patch, (New-Object System.Text.UTF8Encoding($false)))
  Write-Host '已写入 cordis.patch.yml。'
} else { Write-Host 'cordis.patch.yml 已包含，跳过。' }
$modsDir = Join-Path $profileDir 'node_modules\@local'
$linkPath = Join-Path $modsDir 'fish-ascension-push'
if (-not (Test-Path $linkPath)) {
  New-Item -ItemType Directory -Force -Path $modsDir | Out-Null
  try { New-Item -ItemType Junction -Path $linkPath -Target $dest | Out-Null; Write-Host '已建立 node_modules 链接。' } catch { Write-Host '链接创建失败，可忽略。' }
} else { Write-Host 'node_modules 链接已存在，跳过。' }
Write-Host ''
Write-Host '完成。请完全退出 DSH 再重新打开，然后到 设置 -> 鱼跃仙门提醒 填写：'
Write-Host '  服务地址: http://127.0.0.1:3777'
Write-Host '  只读密钥: 在鱼跃仙门网页生成的 fyxn_ 开头密钥'
Write-Host '  目标会话: 你的 AI 鱼所在的那个会话'
Write-Host ''
Write-Host '卸载：删除插件目录，并还原同名的 .bak- 备份文件。'
