[CmdletBinding()]
param(
    [string]$DataDirectory,
    [switch]$NoRestart
)

$ErrorActionPreference = 'Stop'
$registration = Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\BailongEnhanced' -ErrorAction SilentlyContinue
if (-not $DataDirectory) {
    $DataDirectory = if ($registration -and $registration.DataLocation) { $registration.DataLocation } else { Join-Path $env:LOCALAPPDATA 'BailongEnhanced' }
}
$settingsPath = Join-Path $DataDirectory 'settings.json'
if (-not (Test-Path -LiteralPath $settingsPath -PathType Leaf)) {
    throw '未找到白龙桌宠设置。请先安装并启动原作者的白龙桌宠，再运行本配置包。'
}
$preset = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'preset.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$allowed = @('wandering', 'wander_mode', 'wander_zone', 'wander_horizontal_only', 'move_range', 'no_move', 'mouse_through', 'random_actions', 'self_talk', 'commentary', 'on_top', 'window_layer', 'codex_focus_only', 'fullscreen_yield_mode', 'video_fullscreen_yield', 'edge_docking', 'scale', 'move_speed', 'random_interval', 'status_actions', 'drag_physics', 'action_gap', 'playback_speed', 'talk_min', 'talk_max', 'talk_quiet', 'character_visible')
foreach ($property in $preset.PSObject.Properties) {
    if ($property.Name -notin $allowed) { throw ('配置包包含未支持的字段：' + $property.Name) }
}

$petProcess = $null
$petExecutable = $null
$installRoot = if ($registration -and $registration.InstallLocation) { $registration.InstallLocation } else { Join-Path $env:LOCALAPPDATA 'Programs\BailongEnhanced' }
$installRoot = [IO.Path]::GetFullPath($installRoot).TrimEnd('\') + '\'
if (-not $NoRestart) {
    $runtimePath = Join-Path $DataDirectory 'runtime.json'
    if (Test-Path -LiteralPath $runtimePath) {
        $runtime = Get-Content -LiteralPath $runtimePath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($runtime.pid) { $petProcess = Get-Process -Id $runtime.pid -ErrorAction SilentlyContinue }
        if ($petProcess) {
            $petExecutable = $petProcess.Path
            if (-not $petExecutable -or -not $petExecutable.StartsWith($installRoot, [StringComparison]::OrdinalIgnoreCase) -or [IO.Path]::GetFileName($petExecutable) -ne 'BailongEnhanced.exe') {
                throw '运行记录与安装目录不匹配，请从托盘退出白龙桌宠后重试。'
            }
        }
    }
    if (-not $petExecutable) {
        $recordPath = Join-Path $installRoot 'installations.json'
        if (Test-Path -LiteralPath $recordPath) {
            $record = Get-Content -LiteralPath $recordPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($record.current -notmatch '^\d+\.\d+\.\d+-[A-Za-z0-9-]+$') { throw '安装版本记录无效。' }
            $candidate = Join-Path $installRoot ('versions\' + $record.current + '\BailongEnhanced.exe')
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { $petExecutable = $candidate }
        }
    }
}

$restart = $false
try {
    if ($petProcess) {
        $restart = $true
        Start-Process -FilePath $petExecutable -ArgumentList '--quit' -WindowStyle Hidden -Wait
        if (-not $petProcess.WaitForExit(10000)) { throw '桌宠未正常退出，配置未修改。请从托盘退出后重试。' }
    }
    $original = Get-Content -LiteralPath $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($null -eq $original -or $original -is [Array] -or $original -isnot [PSCustomObject]) { throw '现有设置不是有效的 JSON 对象，配置未修改。' }
    $backupDirectory = Join-Path $DataDirectory 'preset-backups'
    New-Item -ItemType Directory -Path $backupDirectory -Force | Out-Null
    $backup = Join-Path $backupDirectory ('settings-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '.json')
    Copy-Item -LiteralPath $settingsPath -Destination $backup -ErrorAction Stop
    foreach ($property in $preset.PSObject.Properties) {
        $original | Add-Member -MemberType NoteProperty -Name $property.Name -Value $property.Value -Force
    }
    $temporary = $settingsPath + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    [IO.File]::WriteAllText($temporary, ($original | ConvertTo-Json -Depth 50), (New-Object System.Text.UTF8Encoding($false)))
    [IO.File]::Replace($temporary, $settingsPath, $backup)
    $restart = -not $NoRestart -and [bool]$petExecutable
    Write-Host '已应用自由漫游配置：全屏活动、始终置顶、不避让、不跟随 Codex 隐藏。'
    Write-Host ('原设置备份：' + $backup)
    if (-not $petExecutable -and -not $NoRestart) { Write-Host '请使用桌面快捷方式启动白龙桌宠。' }
}
finally {
    if ($restart) { Start-Process -FilePath $petExecutable }
}
