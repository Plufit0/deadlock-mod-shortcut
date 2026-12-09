# Core functions for Deadlock Mod Shortcut (PowerShell 5.1 compatible)
# Designed for clean separation between logic, GUI, and automated testing.

Set-StrictMode -Version Latest

. (Join-Path $PSScriptRoot 'Strings.ps1')

$script:GameInfoMarker = '// deadlock-mod-shortcut'
$script:Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$script:ActiveLanguage = 'en'

function Get-ToolRoot {
    return (Split-Path -Parent $PSScriptRoot)
}

function Get-ToolDataDir {
    param(
        [string]$DataDir = ''
    )
    if (-not [string]::IsNullOrWhiteSpace($DataDir)) {
        return $DataDir
    }
    return (Join-Path (Get-ToolRoot) 'profiles')
}

function Get-SettingsPath {
    param([string]$DataDir = '')
    return (Join-Path (Get-ToolDataDir -DataDir $DataDir) 'settings.json')
}

function Get-AppLanguage {
    param([string]$DataDir = '')
    $settingsPath = Get-SettingsPath -DataDir $DataDir
    $lang = 'en'
    if (Test-Path -LiteralPath $settingsPath -PathType Leaf) {
        try {
            $obj = ConvertFrom-Utf8JsonFile -Path $settingsPath
            $langVal = Get-SafePropValue -Object $obj -Name 'Language'
            if ($langVal) {
                $lang = Resolve-AppLanguage -Lang ($langVal.ToString())
            }
        }
        catch {
            $lang = 'en'
        }
    }
    $script:ActiveLanguage = $lang
    return $lang
}

function Set-AppLanguage {
    param(
        [Parameter(Mandatory = $true)][string]$Language,
        [string]$DataDir = ''
    )
    $resolved = Resolve-AppLanguage -Lang $Language
    $settingsPath = Get-SettingsPath -DataDir $DataDir
    $settingsObj = [pscustomobject]@{
        Language   = $resolved
        UpdatedUtc = (Get-Date).ToUniversalTime().ToString('o')
    }
    Write-Utf8NoBomText -Path $settingsPath -Content ($settingsObj | ConvertTo-Json -Depth 3)
    $script:ActiveLanguage = $resolved
    return $resolved
}

function Get-EffectiveLanguage {
    param(
        [string]$Lang = '',
        [string]$DataDir = ''
    )
    if (-not [string]::IsNullOrWhiteSpace($Lang)) {
        return (Resolve-AppLanguage -Lang $Lang)
    }
    if (-not [string]::IsNullOrWhiteSpace($DataDir)) {
        $settingsPath = Get-SettingsPath -DataDir $DataDir
        if (Test-Path -LiteralPath $settingsPath -PathType Leaf) {
            return (Get-AppLanguage -DataDir $DataDir)
        }
    }
    return (Resolve-AppLanguage -Lang $script:ActiveLanguage)
}

function Get-AppIconPath {
    param(
        [Parameter(Mandatory = $true)][string]$FileName,
        [string]$IconsDir = ''
    )
    $baseDir = if (-not [string]::IsNullOrWhiteSpace($IconsDir)) {
        $IconsDir
    } else {
        (Join-Path (Get-ToolRoot) 'icons')
    }
    $candidate = Join-Path $baseDir $FileName
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
        return $candidate
    }
    return $null
}

function Get-ScaledButtonImage {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][int]$SizePx
    )
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return $null
    }
    try {
        $bytes = [IO.File]::ReadAllBytes($Path)
        $ms = New-Object System.IO.MemoryStream(, $bytes)
        $src = [System.Drawing.Image]::FromStream($ms)
        try {
            $bmp = New-Object System.Drawing.Bitmap($SizePx, $SizePx, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            try {
                $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
                $g.Clear([System.Drawing.Color]::Transparent)
                $g.DrawImage($src, 0, 0, $SizePx, $SizePx)
            }
            finally {
                $g.Dispose()
            }
            return $bmp
        }
        finally {
            $src.Dispose()
            $ms.Dispose()
        }
    }
    catch {
        return $null
    }
}

function New-AppDialogForm {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [string]$Title = '',
        [ValidateSet('OK', 'YesNo')][string]$Buttons = 'OK',
        [System.Windows.Forms.MessageBoxIcon]$Icon = [System.Windows.Forms.MessageBoxIcon]::Information,
        [string]$Lang = '',
        [string]$IconsDir = '',
        [System.Windows.Forms.IWin32Window]$Owner = $null
    )

    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    $resolvedLang = Get-EffectiveLanguage -Lang $Lang
    $dlgTitle = if ([string]::IsNullOrWhiteSpace($Title)) {
        Get-AppString -Key 'AppTitle' -Lang $resolvedLang
    } else {
        $Title
    }

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $dlgTitle
    $dlg.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $dlg.MaximizeBox = $false
    $dlg.MinimizeBox = $false
    $dlg.ShowInTaskbar = ($null -eq $Owner)
    $dlg.TopMost = ($null -eq $Owner)
    $dlg.StartPosition = if ($Owner) { [System.Windows.Forms.FormStartPosition]::CenterParent } else { [System.Windows.Forms.FormStartPosition]::CenterScreen }
    $dlg.BackColor = [System.Drawing.Color]::White
    $dlg.AutoScaleDimensions = New-Object System.Drawing.SizeF(96, 96)
    $dlg.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::Dpi

    $fontRegular = New-Object System.Drawing.Font('Segoe UI', 9.25)
    $fontBold = New-Object System.Drawing.Font('Segoe UI', 9.25, [System.Drawing.FontStyle]::Bold)
    $dlg.Font = $fontRegular

    $appIco = Get-AppIconPath -FileName 'app.ico' -IconsDir $IconsDir
    if ($appIco) {
        try {
            $dlg.Icon = New-Object System.Drawing.Icon($appIco)
        }
        catch { }
    }

    $sysIcon = switch ($Icon) {
        ([System.Windows.Forms.MessageBoxIcon]::Error) { [System.Drawing.SystemIcons]::Error }
        ([System.Windows.Forms.MessageBoxIcon]::Warning) { [System.Drawing.SystemIcons]::Warning }
        ([System.Windows.Forms.MessageBoxIcon]::Question) { [System.Drawing.SystemIcons]::Question }
        default { [System.Drawing.SystemIcons]::Information }
    }

    $pic = New-Object System.Windows.Forms.PictureBox
    $pic.Image = $sysIcon.ToBitmap()
    $pic.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::StretchImage
    $pic.Location = New-Object System.Drawing.Point(20, 20)
    $pic.Size = New-Object System.Drawing.Size(32, 32)
    $dlg.Controls.Add($pic)

    $msgMaxWidth = 420
    $flags = [System.Windows.Forms.TextFormatFlags]::WordBreak -bor [System.Windows.Forms.TextFormatFlags]::TextBoxControl
    $measured = [System.Windows.Forms.TextRenderer]::MeasureText($Text, $fontRegular, (New-Object System.Drawing.Size($msgMaxWidth, 0)), $flags)
    $textWidth = [Math]::Max(260, [Math]::Min($msgMaxWidth, $measured.Width + 8))
    $textHeight = [Math]::Max(36, [Math]::Min(360, $measured.Height + 6))

    $lblMsg = New-Object System.Windows.Forms.Label
    $lblMsg.Name = 'lblDialogMessage'
    $lblMsg.AutoSize = $false
    $lblMsg.Font = $fontRegular
    $lblMsg.ForeColor = [System.Drawing.Color]::FromArgb(31, 35, 40)
    $lblMsg.Location = New-Object System.Drawing.Point(66, 20)
    $lblMsg.Size = New-Object System.Drawing.Size($textWidth, $textHeight)
    $lblMsg.Text = $Text
    $dlg.Controls.Add($lblMsg)

    $bodyBottom = [Math]::Max(68, 20 + $textHeight + 18)
    $footerHeight = 52
    $clientWidth = [Math]::Max(380, 66 + $textWidth + 22)

    $footer = New-Object System.Windows.Forms.Panel
    $footer.BackColor = [System.Drawing.Color]::FromArgb(245, 247, 250)
    $footer.Location = New-Object System.Drawing.Point(0, $bodyBottom)
    $footer.Size = New-Object System.Drawing.Size($clientWidth, $footerHeight)
    $dlg.Controls.Add($footer)

    if ($Buttons -eq 'YesNo') {
        $btnYes = New-Object System.Windows.Forms.Button
        $btnYes.Name = 'btnDialogYes'
        $btnYes.Text = Get-AppString -Key 'BtnYes' -Lang $resolvedLang
        $btnYes.Font = $fontBold
        $btnYes.Size = New-Object System.Drawing.Size(92, 28)
        $btnYes.Location = New-Object System.Drawing.Point(($clientWidth - 204), 12)
        $btnYes.DialogResult = [System.Windows.Forms.DialogResult]::Yes
        $btnYes.FlatStyle = [System.Windows.Forms.FlatStyle]::Standard
        $footer.Controls.Add($btnYes)

        $btnNo = New-Object System.Windows.Forms.Button
        $btnNo.Name = 'btnDialogNo'
        $btnNo.Text = Get-AppString -Key 'BtnNo' -Lang $resolvedLang
        $btnNo.Font = $fontRegular
        $btnNo.Size = New-Object System.Drawing.Size(92, 28)
        $btnNo.Location = New-Object System.Drawing.Point(($clientWidth - 106), 12)
        $btnNo.DialogResult = [System.Windows.Forms.DialogResult]::No
        $btnNo.FlatStyle = [System.Windows.Forms.FlatStyle]::Standard
        $footer.Controls.Add($btnNo)

        $dlg.AcceptButton = $btnYes
        $dlg.CancelButton = $btnNo
    }
    else {
        $btnOk = New-Object System.Windows.Forms.Button
        $btnOk.Name = 'btnDialogOk'
        $btnOk.Text = Get-AppString -Key 'BtnOk' -Lang $resolvedLang
        $btnOk.Font = $fontBold
        $btnOk.Size = New-Object System.Drawing.Size(96, 28)
        $btnOk.Location = New-Object System.Drawing.Point(($clientWidth - 112), 12)
        $btnOk.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $btnOk.FlatStyle = [System.Windows.Forms.FlatStyle]::Standard
        $footer.Controls.Add($btnOk)

        $dlg.AcceptButton = $btnOk
        $dlg.CancelButton = $btnOk
    }

    $dlg.ClientSize = New-Object System.Drawing.Size($clientWidth, ($bodyBottom + $footerHeight))
    return $dlg
}

function Show-AppDialog {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [string]$Title = '',
        [ValidateSet('OK', 'YesNo')][string]$Buttons = 'OK',
        [System.Windows.Forms.MessageBoxIcon]$Icon = [System.Windows.Forms.MessageBoxIcon]::Information,
        [string]$Lang = '',
        [System.Windows.Forms.IWin32Window]$Owner = $null
    )
    $dlg = New-AppDialogForm -Text $Text -Title $Title -Buttons $Buttons -Icon $Icon -Lang $Lang -Owner $Owner
    try {
        if ($Owner) {
            return $dlg.ShowDialog($Owner)
        }
        return $dlg.ShowDialog()
    }
    finally {
        $dlg.Dispose()
    }
}

function Ensure-Directory {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        [void](New-Item -ItemType Directory -Path $Path -Force)
    }
}

function Read-Utf8Text {
    param([Parameter(Mandatory = $true)][string]$Path)
    return [IO.File]::ReadAllText($Path, $script:Utf8NoBom)
}

function ConvertFrom-Utf8JsonFile {
    param([Parameter(Mandatory = $true)][string]$Path)
    $raw = (Read-Utf8Text -Path $Path).TrimStart([char]0xFEFF)
    return ($raw | ConvertFrom-Json)
}

function Get-SafePropValue {
    param(
        $Object,
        [Parameter(Mandatory = $true)][string]$Name,
        $Default = $null
    )
    if ($null -eq $Object) { return $Default }
    $prop = $Object.PSObject.Properties[$Name]
    if ($null -eq $prop) { return $Default }
    return $prop.Value
}

function Write-Utf8NoBomText {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Content
    )
    $parent = Split-Path -Parent $Path
    if ($parent) { Ensure-Directory -Path $parent }
    [IO.File]::WriteAllText($Path, $Content, $script:Utf8NoBom)
}

function Test-DeadlockRunning {
    return [bool](Get-Process -Name 'deadlock' -ErrorAction SilentlyContinue)
}

function Get-SteamInstallPath {
    param([string]$OverrideSteamPath = '')

    if (-not [string]::IsNullOrWhiteSpace($OverrideSteamPath)) {
        $normalized = $OverrideSteamPath.Replace('/', '\').TrimEnd('\')
        if (Test-Path -LiteralPath $normalized) {
            return $normalized
        }
        return $null
    }

    $regPaths = @(
        @{ Path = 'HKCU:\Software\Valve\Steam'; Prop = 'SteamPath' },
        @{ Path = 'HKCU:\Software\Valve\Steam'; Prop = 'SteamExe' },
        @{ Path = 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam'; Prop = 'InstallPath' },
        @{ Path = 'HKLM:\SOFTWARE\Valve\Steam'; Prop = 'InstallPath' }
    )

    foreach ($entry in $regPaths) {
        try {
            $item = Get-ItemProperty -Path $entry.Path -ErrorAction Stop
            $val = $item.$($entry.Prop)
            if (-not [string]::IsNullOrWhiteSpace($val)) {
                $candidate = $val.ToString().Replace('/', '\').TrimEnd('\')
                if ($entry.Prop -eq 'SteamExe') {
                    $candidate = Split-Path -Parent $candidate
                }
                if (Test-Path -LiteralPath $candidate) {
                    return $candidate
                }
            }
        }
        catch {
            # Ignore missing registry keys
        }
    }

    $fallback = Join-Path ${env:ProgramFiles(x86)} 'Steam'
    if ($fallback -and (Test-Path -LiteralPath (Join-Path $fallback 'steam.exe'))) {
        return $fallback
    }
    return $null
}

function Get-SteamLibraryPaths {
    param([Parameter(Mandatory = $true)][string]$SteamPath)

    $libs = New-Object System.Collections.Generic.List[string]
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

    $rootNorm = $SteamPath.Replace('/', '\').TrimEnd('\')
    if ($seen.Add($rootNorm)) {
        [void]$libs.Add($rootNorm)
    }

    $vdfPath = Join-Path $rootNorm 'steamapps\libraryfolders.vdf'
    if (-not (Test-Path -LiteralPath $vdfPath)) {
        return @($libs)
    }

    $vdf = Read-Utf8Text -Path $vdfPath

    # Modern Steam VDF format: "path" "D:\\SteamLibrary"
    $modernMatches = [regex]::Matches($vdf, '"path"\s+"([^"]+)"')
    foreach ($m in $modernMatches) {
        $lib = $m.Groups[1].Value.Replace('\\', '\').Replace('/', '\').TrimEnd('\')
        if (-not [string]::IsNullOrWhiteSpace($lib) -and $seen.Add($lib)) {
            [void]$libs.Add($lib)
        }
    }

    # Legacy Steam VDF format: "1" "D:\\SteamLibrary"
    $legacyMatches = [regex]::Matches($vdf, '(?m)^\s*"\d+"\s+"([A-Za-z]:[^"]+)"')
    foreach ($m in $legacyMatches) {
        $lib = $m.Groups[1].Value.Replace('\\', '\').Replace('/', '\').TrimEnd('\')
        if (-not [string]::IsNullOrWhiteSpace($lib) -and $seen.Add($lib)) {
            [void]$libs.Add($lib)
        }
    }

    return @($libs)
}

function Resolve-DeadlockCitadelPath {
    param([string]$InputPath)

    if ([string]::IsNullOrWhiteSpace($InputPath)) {
        return $null
    }

    $clean = $InputPath.Trim().Trim('"').Replace('/', '\').TrimEnd('\')
    if ($clean -match '^[A-Za-z]:$') {
        $clean += '\'
    }
    $candidates = @(
        $clean,
        (Join-Path $clean 'citadel'),
        (Join-Path $clean 'game\citadel')
    )

    foreach ($c in $candidates) {
        $gi = Join-Path $c 'gameinfo.gi'
        if (Test-Path -LiteralPath $gi -PathType Leaf) {
            return $c
        }
    }
    return $null
}

function Find-DeadlockCitadelPath {
    param([string]$OverrideSteamPath = '')

    $steam = Get-SteamInstallPath -OverrideSteamPath $OverrideSteamPath
    if (-not $steam) {
        return $null
    }

    $libs = Get-SteamLibraryPaths -SteamPath $steam
    foreach ($lib in $libs) {
        $candidate = Join-Path $lib 'steamapps\common\Deadlock\game\citadel'
        $resolved = Resolve-DeadlockCitadelPath -InputPath $candidate
        if ($resolved) {
            return $resolved
        }
    }
    return $null
}

function Get-DeadlockExePath {
    param([Parameter(Mandatory = $true)][string]$CitadelPath)
    $gameDir = Split-Path -Parent $CitadelPath
    $exe = Join-Path $gameDir 'bin\win64\deadlock.exe'
    if (Test-Path -LiteralPath $exe -PathType Leaf) {
        return $exe
    }
    return $null
}

function Test-ValidMapName {
    param([string]$MapName)
    if ([string]::IsNullOrWhiteSpace($MapName)) {
        return $true
    }
    return ($MapName.Trim() -match '^[a-zA-Z0-9_\-\/]+$')
}

function Get-SourceModPackages {
    param([Parameter(Mandatory = $true)][string]$SourceDir)

    if (-not (Test-Path -LiteralPath $SourceDir -PathType Container)) {
        return @()
    }

    $allVpks = @(Get-ChildItem -LiteralPath $SourceDir -Filter '*.vpk' -Recurse -File |
        Sort-Object FullName)

    if ($allVpks.Count -eq 0) {
        return @()
    }

    $byDir = @{}
    foreach ($file in $allVpks) {
        $dir = $file.DirectoryName
        if (-not $byDir.ContainsKey($dir)) {
            $byDir[$dir] = New-Object System.Collections.Generic.List[System.IO.FileInfo]
        }
        [void]$byDir[$dir].Add($file)
    }

    $packages = New-Object System.Collections.Generic.List[psobject]
    $sourceRootClean = $SourceDir.Replace('/', '\').TrimEnd('\')
    if ($sourceRootClean -notmatch '\\$') {
        $sourceRootClean += '\'
    }

    foreach ($dir in ($byDir.Keys | Sort-Object)) {
        $filesInDir = $byDir[$dir]
        $claimed = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

        # First pair *_dir.vpk with matching *_NNN.vpk chunks in the same folder
        foreach ($f in $filesInDir) {
            if ($f.Name -match '^(.+)_dir\.vpk$') {
                $prefix = $Matches[1]
                [void]$claimed.Add($f.FullName)
                $chunks = New-Object System.Collections.Generic.List[psobject]
                foreach ($candidate in $filesInDir) {
                    if ($candidate.Name -match ('^' + [regex]::Escape($prefix) + '_(\d{3})\.vpk$')) {
                        $chunkIndex = $Matches[1]
                        [void]$claimed.Add($candidate.FullName)
                        [void]$chunks.Add([pscustomobject]@{
                            SourceFile = $candidate.FullName
                            ChunkSuffix = '_' + $chunkIndex + '.vpk'
                        })
                    }
                }
                $relPath = if ($f.FullName.StartsWith($sourceRootClean, [System.StringComparison]::OrdinalIgnoreCase)) {
                    $f.FullName.Substring($sourceRootClean.Length)
                } else {
                    $f.Name
                }
                [void]$packages.Add([pscustomobject]@{
                    DisplayName = $relPath
                    DirFile     = $f.FullName
                    ChunkFiles  = @($chunks)
                })
            }
        }

        # Any remaining standalone *.vpk becomes a pakNN_dir.vpk entry
        foreach ($f in $filesInDir) {
            if (-not $claimed.Contains($f.FullName)) {
                $relPath = if ($f.FullName.StartsWith($sourceRootClean, [System.StringComparison]::OrdinalIgnoreCase)) {
                    $f.FullName.Substring($sourceRootClean.Length)
                } else {
                    $f.Name
                }
                [void]$packages.Add([pscustomobject]@{
                    DisplayName = $relPath
                    DirFile     = $f.FullName
                    ChunkFiles  = @()
                })
            }
        }
    }

    return @($packages | Sort-Object DisplayName)
}

function Get-RegistryPath {
    param([string]$DataDir = '')
    return (Join-Path (Get-ToolDataDir -DataDir $DataDir) 'managed_vpks.json')
}

function Get-ManagedVpkRegistry {
    param([string]$DataDir = '')
    $regPath = Get-RegistryPath -DataDir $DataDir
    if (-not (Test-Path -LiteralPath $regPath -PathType Leaf)) {
        return [pscustomobject]@{
            ManagedByCitadel = @{}
        }
    }
    try {
        $obj = ConvertFrom-Utf8JsonFile -Path $regPath
        $map = @{}
        $managedNode = Get-SafePropValue -Object $obj -Name 'ManagedByCitadel'
        if ($managedNode) {
            foreach ($prop in $managedNode.PSObject.Properties) {
                $items = @()
                if ($prop.Value) {
                    $items = @($prop.Value | ForEach-Object { $_.ToString() })
                }
                $map[$prop.Name] = $items
            }
        }
        return [pscustomobject]@{
            ManagedByCitadel = $map
        }
    }
    catch {
        return [pscustomobject]@{
            ManagedByCitadel = @{}
        }
    }
}

function Save-ManagedVpkRegistry {
    param(
        [Parameter(Mandatory = $true)]$Registry,
        [string]$DataDir = ''
    )
    $regPath = Get-RegistryPath -DataDir $DataDir
    $json = $Registry | ConvertTo-Json -Depth 6
    Write-Utf8NoBomText -Path $regPath -Content $json
}

function Get-ManagedFilesForCitadel {
    param(
        [Parameter(Mandatory = $true)][string]$CitadelPath,
        [string]$DataDir = ''
    )
    $reg = Get-ManagedVpkRegistry -DataDir $DataDir
    foreach ($key in $reg.ManagedByCitadel.Keys) {
        if ([string]::Equals($key, $CitadelPath, [System.StringComparison]::OrdinalIgnoreCase)) {
            return @($reg.ManagedByCitadel[$key])
        }
    }
    return @()
}

function Set-ManagedFilesForCitadel {
    param(
        [Parameter(Mandatory = $true)][string]$CitadelPath,
        [AllowEmptyCollection()][string[]]$Files,
        [string]$DataDir = ''
    )
    $reg = Get-ManagedVpkRegistry -DataDir $DataDir
    $existingKey = $null
    foreach ($key in @($reg.ManagedByCitadel.Keys)) {
        if ([string]::Equals($key, $CitadelPath, [System.StringComparison]::OrdinalIgnoreCase)) {
            $existingKey = $key
            break
        }
    }
    if (-not $existingKey) { $existingKey = $CitadelPath }

    if ($Files -and $Files.Count -gt 0) {
        $reg.ManagedByCitadel[$existingKey] = @($Files)
    }
    else {
        [void]$reg.ManagedByCitadel.Remove($existingKey)
    }
    Save-ManagedVpkRegistry -Registry $reg -DataDir $DataDir
}

function Get-ForeignVpkFiles {
    param(
        [Parameter(Mandatory = $true)][string]$CitadelPath,
        [string]$DataDir = ''
    )
    $addonsDir = Join-Path $CitadelPath 'addons'
    if (-not (Test-Path -LiteralPath $addonsDir -PathType Container)) {
        return @()
    }

    $managed = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($f in (Get-ManagedFilesForCitadel -CitadelPath $CitadelPath -DataDir $DataDir)) {
        [void]$managed.Add($f)
    }

    $foreign = New-Object System.Collections.Generic.List[string]
    $existing = Get-ChildItem -LiteralPath $addonsDir -Filter '*.vpk' -File | Sort-Object Name
    foreach ($file in $existing) {
        if (-not $managed.Contains($file.Name)) {
            [void]$foreign.Add($file.Name)
        }
    }
    return @($foreign)
}

function Get-OccupiedPakSlotSet {
    param([string[]]$ForeignFileNames)
    $occupied = New-Object 'System.Collections.Generic.HashSet[int]'
    foreach ($name in $ForeignFileNames) {
        if ($name -match '^pak(\d+)(?:_dir|_\d{3})?\.vpk$') {
            [void]$occupied.Add([int]$Matches[1])
        }
    }
    return ,$occupied
}

function Sync-ModPackagesToAddons {
    param(
        [Parameter(Mandatory = $true)][string]$CitadelPath,
        [AllowEmptyString()][string]$SourceModsDir = '',
        [string]$DataDir = '',
        [string]$Lang = ''
    )

    $effectiveLang = Get-EffectiveLanguage -Lang $Lang -DataDir $DataDir

    $addonsDir = Join-Path $CitadelPath 'addons'
    Ensure-Directory -Path $addonsDir

    # 1. Remove ONLY VPK files previously managed by this tool (never touch foreign VPKs)
    $prevManaged = @(Get-ManagedFilesForCitadel -CitadelPath $CitadelPath -DataDir $DataDir)
    $remainingPrev = New-Object 'System.Collections.Generic.List[string]'
    foreach ($oldName in $prevManaged) {
        [void]$remainingPrev.Add($oldName)
    }
    try {
        foreach ($oldName in $prevManaged) {
            $oldPath = Join-Path $addonsDir $oldName
            if (Test-Path -LiteralPath $oldPath -PathType Leaf) {
                Remove-Item -LiteralPath $oldPath -Force
            }
            [void]$remainingPrev.Remove($oldName)
        }
        Set-ManagedFilesForCitadel -CitadelPath $CitadelPath -Files @() -DataDir $DataDir
    }
    catch {
        Set-ManagedFilesForCitadel -CitadelPath $CitadelPath -Files @($remainingPrev) -DataDir $DataDir
        throw
    }

    # 2. Identify remaining (foreign/user) VPKs and their occupied pakNN slots
    $foreignFiles = @(Get-ForeignVpkFiles -CitadelPath $CitadelPath -DataDir $DataDir)
    $occupiedSlots = Get-OccupiedPakSlotSet -ForeignFileNames $foreignFiles

    # 3. Scan source mods and allocate free pakNN slots
    # @() outside the if: PowerShell unrolls 0/1 item arrays and StrictMode then fails on .Count
    $packages = @(if (-not [string]::IsNullOrWhiteSpace($SourceModsDir)) {
        Get-SourceModPackages -SourceDir $SourceModsDir
    })

    $installed = New-Object System.Collections.Generic.List[string]
    $mappings = New-Object System.Collections.Generic.List[psobject]
    $slot = 1

    try {
        foreach ($pkg in $packages) {
            while ($occupiedSlots.Contains($slot)) {
                $slot++
            }
            $prefix = ('pak{0:D2}' -f $slot)
            $targetDirName = $prefix + '_dir.vpk'
            $targetDirPath = Join-Path $addonsDir $targetDirName

            # Safety double check: never overwrite an unmanaged file
            if (Test-Path -LiteralPath $targetDirPath) {
                throw (Get-AppString -Key 'ErrOverwriteVpk' -Lang $effectiveLang -FormatArgs @($targetDirName))
            }

            Copy-Item -LiteralPath $pkg.DirFile -Destination $targetDirPath -Force
            [void]$installed.Add($targetDirName)

            $copiedChunks = New-Object System.Collections.Generic.List[string]
            foreach ($chunk in $pkg.ChunkFiles) {
                $targetChunkName = $prefix + $chunk.ChunkSuffix
                $targetChunkPath = Join-Path $addonsDir $targetChunkName
                if (Test-Path -LiteralPath $targetChunkPath) {
                    throw (Get-AppString -Key 'ErrOverwriteChunk' -Lang $effectiveLang -FormatArgs @($targetChunkName))
                }
                Copy-Item -LiteralPath $chunk.SourceFile -Destination $targetChunkPath -Force
                [void]$installed.Add($targetChunkName)
                [void]$copiedChunks.Add($targetChunkName)
            }

            [void]$mappings.Add([pscustomobject]@{
                Source      = $pkg.DisplayName
                TargetDir   = $targetDirName
                TargetChunk = @($copiedChunks)
            })

            [void]$occupiedSlots.Add($slot)
            $slot++
        }
    }
    catch {
        # Roll back partial copy so half-copied VPKs never become orphaned as foreign VPKs
        $stillOnDisk = New-Object System.Collections.Generic.List[string]
        foreach ($copiedName in $installed) {
            $copiedPath = Join-Path $addonsDir $copiedName
            if (Test-Path -LiteralPath $copiedPath -PathType Leaf) {
                try {
                    Remove-Item -LiteralPath $copiedPath -Force
                }
                catch {
                    [void]$stillOnDisk.Add($copiedName)
                }
            }
        }
        Set-ManagedFilesForCitadel -CitadelPath $CitadelPath -Files @($stillOnDisk) -DataDir $DataDir
        throw
    }

    Set-ManagedFilesForCitadel -CitadelPath $CitadelPath -Files @($installed) -DataDir $DataDir

    return [pscustomobject]@{
        InstalledFiles = @($installed)
        PackageCount   = $packages.Count
        ForeignVpks    = $foreignFiles
        Mappings       = @($mappings)
    }
}

function Test-GameInfoStatus {
    param([Parameter(Mandatory = $true)][string]$CitadelPath)

    $giPath = Join-Path $CitadelPath 'gameinfo.gi'
    if (-not (Test-Path -LiteralPath $giPath -PathType Leaf)) {
        return [pscustomobject]@{
            Exists              = $false
            HasAnchor           = $false
            IsPatchedByTool     = $false
            HasUnmanagedAddons  = $false
        }
    }

    $text = Read-Utf8Text -Path $giPath
    $hasAnchor = ($text -match '(?m)^([ \t]*)Game[ \t]+citadel[ \t]*\r?$')
    $isPatched = $text.Contains($script:GameInfoMarker)

    # Check if there is any Game citadel/addons line NOT marked by this tool
    $unmanagedAddons = $false
    foreach ($line in ($text -split "\r?\n")) {
        if ($line -match '^\s*Game\s+citadel/addons\b' -and -not $line.Contains($script:GameInfoMarker)) {
            $unmanagedAddons = $true
            break
        }
    }

    return [pscustomobject]@{
        Exists             = $true
        HasAnchor          = $hasAnchor
        IsPatchedByTool    = $isPatched
        HasUnmanagedAddons = $unmanagedAddons
    }
}

function Restore-GameInfo {
    param(
        [Parameter(Mandatory = $true)][string]$CitadelPath,
        [switch]$SkipProcessCheck,
        [string]$Lang = ''
    )

    $effectiveLang = Get-EffectiveLanguage -Lang $Lang
    if (-not $SkipProcessCheck -and (Test-DeadlockRunning)) {
        throw (Get-AppString -Key 'ErrDeadlockRunningRestore' -Lang $effectiveLang)
    }

    $giPath = Join-Path $CitadelPath 'gameinfo.gi'
    if (-not (Test-Path -LiteralPath $giPath -PathType Leaf)) {
        return $false
    }

    $text = Read-Utf8Text -Path $giPath
    if (-not $text.Contains($script:GameInfoMarker)) {
        return $false
    }

    $pattern = '(?m)^[^\r\n]*' + [regex]::Escape($script:GameInfoMarker) + '\r?\n?'
    $restored = [regex]::Replace($text, $pattern, '')
    Write-Utf8NoBomText -Path $giPath -Content $restored
    return $true
}

function Invoke-PatchGameInfo {
    param(
        [Parameter(Mandatory = $true)][string]$CitadelPath,
        [switch]$SkipProcessCheck,
        [string]$Lang = ''
    )

    $effectiveLang = Get-EffectiveLanguage -Lang $Lang
    if (-not $SkipProcessCheck -and (Test-DeadlockRunning)) {
        throw (Get-AppString -Key 'ErrDeadlockRunningPatch' -Lang $effectiveLang)
    }

    $giPath = Join-Path $CitadelPath 'gameinfo.gi'
    if (-not (Test-Path -LiteralPath $giPath -PathType Leaf)) {
        throw (Get-AppString -Key 'ErrGameInfoNotFound' -Lang $effectiveLang -FormatArgs @($giPath))
    }

    # Restore any leftover marker first (e.g., after an unexpected shutdown)
    [void](Restore-GameInfo -CitadelPath $CitadelPath -SkipProcessCheck:$SkipProcessCheck -Lang $effectiveLang)

    $text = Read-Utf8Text -Path $giPath
    $pattern = '(?m)^([ \t]*)Game[ \t]+citadel[ \t]*\r?$'
    $match = [regex]::Match($text, $pattern)
    if (-not $match.Success) {
        throw (Get-AppString -Key 'ErrGameInfoAnchorMissing' -Lang $effectiveLang)
    }

    $newline = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $indent = $match.Groups[1].Value
    $extra = @(
        'Game citadel/addons',
        'Mod citadel',
        'Write citadel'
    ) | ForEach-Object { "$indent$_ $($script:GameInfoMarker)$newline" }
    $insertBlock = $extra -join ''

    $patched = $text.Insert($match.Index, $insertBlock)
    Write-Utf8NoBomText -Path $giPath -Content $patched
    return $true
}

function Get-SafeSlug {
    param([Parameter(Mandatory = $true)][string]$Text)
    $slug = ($Text -replace '[^a-zA-Z0-9_\-]', '_').Trim('_')
    if ([string]::IsNullOrWhiteSpace($slug)) {
        $slug = 'default'
    }
    return $slug.ToLowerInvariant()
}

function Get-ProfileIdFromName {
    param([Parameter(Mandatory = $true)][string]$Name)
    $slug = Get-SafeSlug -Text $Name
    if ($slug.Length -gt 40) {
        $slug = $slug.Substring(0, 40).TrimEnd('_', '-')
        if ([string]::IsNullOrWhiteSpace($slug)) {
            $slug = 'default'
        }
    }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = $script:Utf8NoBom.GetBytes($Name.ToLowerInvariant())
        $hashBytes = $sha.ComputeHash($bytes)
        $hex = ([BitConverter]::ToString($hashBytes, 0, 6)).Replace('-', '').ToLowerInvariant()
    }
    finally {
        $sha.Dispose()
    }
    return "${slug}_${hex}"
}

function Test-PathFitsAnsiCodePage {
    param([Parameter(Mandatory = $true)][string]$Path)
    $acp = [System.Text.Encoding]::Default
    return ($acp.GetString($acp.GetBytes($Path)) -eq $Path)
}

function Test-IsManagedShortcut {
    param([Parameter(Mandatory = $true)][string]$ShortcutPath)
    if (-not (Test-Path -LiteralPath $ShortcutPath -PathType Leaf)) {
        return $false
    }
    $tmpRead = ''
    try {
        $readPath = $ShortcutPath
        if (-not (Test-PathFitsAnsiCodePage -Path $ShortcutPath)) {
            $tmpRead = Join-Path ([IO.Path]::GetTempPath()) ("dms_chk_" + [Guid]::NewGuid().ToString('N') + '.lnk')
            Copy-Item -LiteralPath $ShortcutPath -Destination $tmpRead -Force
            $readPath = $tmpRead
        }
        $wsh = New-Object -ComObject WScript.Shell
        $sc = $wsh.CreateShortcut($readPath)
        $target = [string]$sc.TargetPath
        $args = [string]$sc.Arguments
        if ([string]::IsNullOrWhiteSpace($target) -or [string]::IsNullOrWhiteSpace($args)) {
            return $false
        }
        $targetName = [IO.Path]::GetFileName($target)
        if (-not [string]::Equals($targetName, 'powershell.exe', [System.StringComparison]::OrdinalIgnoreCase)) {
            return $false
        }
        $launchScript = Join-Path $PSScriptRoot 'Launch.ps1'
        $expectedFileArg = '-File "' + $launchScript + '"'
        return ($args.IndexOf($expectedFileArg, [System.StringComparison]::OrdinalIgnoreCase) -ge 0)
    }
    catch {
        return $false
    }
    finally {
        if ($tmpRead -and (Test-Path -LiteralPath $tmpRead -PathType Leaf)) {
            Remove-Item -LiteralPath $tmpRead -Force -ErrorAction SilentlyContinue
        }
    }
}

function Get-ProfileFilePath {
    param(
        [Parameter(Mandatory = $true)][string]$ProfileId,
        [string]$DataDir = ''
    )
    return (Join-Path (Get-ToolDataDir -DataDir $DataDir) ("$ProfileId.json"))
}

function Get-SavedProfiles {
    param([string]$DataDir = '')
    $dir = Get-ToolDataDir -DataDir $DataDir
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        return @()
    }
    $list = New-Object System.Collections.Generic.List[psobject]
    $files = Get-ChildItem -LiteralPath $dir -Filter '*.json' -File |
        Where-Object { $_.Name -ne 'managed_vpks.json' -and $_.Name -ne 'settings.json' } |
        Sort-Object LastWriteTime -Descending
    foreach ($f in $files) {
        try {
            $obj = ConvertFrom-Utf8JsonFile -Path $f.FullName
            if ($obj -and (Get-SafePropValue -Object $obj -Name 'ProfileId')) {
                [void]$list.Add($obj)
            }
        }
        catch {
            # Skip malformed profile json
        }
    }
    return @($list)
}

function Save-Profile {
    param(
        [Parameter(Mandatory = $true)]$Profile,
        [string]$DataDir = ''
    )
    $path = Get-ProfileFilePath -ProfileId $Profile.ProfileId -DataDir $DataDir
    Write-Utf8NoBomText -Path $path -Content ($Profile | ConvertTo-Json -Depth 6)
}

function Get-ProfileById {
    param(
        [Parameter(Mandatory = $true)][string]$ProfileId,
        [string]$DataDir = ''
    )
    $path = Get-ProfileFilePath -ProfileId $ProfileId -DataDir $DataDir
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        return $null
    }
    return (ConvertFrom-Utf8JsonFile -Path $path)
}

function New-ModShortcutFile {
    param(
        [Parameter(Mandatory = $true)][string]$ShortcutPath,
        [Parameter(Mandatory = $true)][string]$LaunchScriptPath,
        [Parameter(Mandatory = $true)][string]$ProfileId,
        [Parameter(Mandatory = $true)][string]$WorkingDir,
        [string]$IconLocation = '',
        [string]$Description = '',
        [string]$DataDir = '',
        [string]$Lang = ''
    )

    $effectiveLang = Get-EffectiveLanguage -Lang $Lang -DataDir $DataDir
    $resolvedDesc = if ([string]::IsNullOrWhiteSpace($Description)) {
        Get-AppString -Key 'ShortcutDescDefault' -Lang $effectiveLang
    } else {
        $Description
    }

    $parent = Split-Path -Parent $ShortcutPath
    if ($parent) { Ensure-Directory -Path $parent }

    $argParts = @(
        '-NoProfile',
        '-ExecutionPolicy', 'Bypass',
        '-STA',
        '-WindowStyle', 'Hidden',
        '-File', ('"' + $LaunchScriptPath + '"'),
        '-ProfileId', ('"' + $ProfileId + '"')
    )
    if (-not [string]::IsNullOrWhiteSpace($DataDir)) {
        $argParts += @('-DataDir', ('"' + $DataDir + '"'))
    }

    $useTempStage = -not (Test-PathFitsAnsiCodePage -Path $ShortcutPath)
    $savePath = if ($useTempStage) {
        Join-Path ([IO.Path]::GetTempPath()) ("dms_new_" + [Guid]::NewGuid().ToString('N') + '.lnk')
    } else {
        $ShortcutPath
    }

    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($savePath)
    $sc.TargetPath = 'powershell.exe'
    $sc.Arguments = ($argParts -join ' ')
    $sc.WorkingDirectory = $WorkingDir
    $sc.WindowStyle = 7
    $sc.Description = $resolvedDesc
    if (-not [string]::IsNullOrWhiteSpace($IconLocation)) {
        $sc.IconLocation = $IconLocation
    }
    $sc.Save()

    if ($useTempStage) {
        Move-Item -LiteralPath $savePath -Destination $ShortcutPath -Force
    }
    return $ShortcutPath
}

function Install-ModShortcut {
    param(
        [Parameter(Mandatory = $true)][string]$DeadlockInputPath,
        [AllowEmptyString()][string]$SourceModsDir = '',
        [AllowEmptyString()][string]$ShortcutFolder = '',
        [AllowEmptyString()][string]$ShortcutName = '',
        [AllowEmptyString()][string]$CustomIconPath = '',
        [AllowEmptyString()][string]$MapName = '',
        [bool]$LoadMapTwice = $false,
        [bool]$SvCheats = $false,
        [bool]$CreateShortcut = $true,
        [string[]]$AcknowledgedForeignVpks = @(),
        [string]$DataDir = '',
        [string]$Lang = '',
        [switch]$SkipProcessCheck
    )

    $effectiveLang = Get-EffectiveLanguage -Lang $Lang -DataDir $DataDir

    if (-not $SkipProcessCheck -and (Test-DeadlockRunning)) {
        throw (Get-AppString -Key 'ErrDeadlockRunningInstall' -Lang $effectiveLang)
    }

    $citadelPath = Resolve-DeadlockCitadelPath -InputPath $DeadlockInputPath
    if (-not $citadelPath) {
        throw (Get-AppString -Key 'ErrInvalidDeadlockInstall' -Lang $effectiveLang)
    }

    if (-not [string]::IsNullOrWhiteSpace($SourceModsDir) -and -not (Test-Path -LiteralPath $SourceModsDir -PathType Container)) {
        throw (Get-AppString -Key 'ErrSourceModsNotExist' -Lang $effectiveLang -FormatArgs @($SourceModsDir))
    }

    $cleanMap = if ($MapName) { $MapName.Trim() } else { '' }
    if (-not (Test-ValidMapName -MapName $cleanMap)) {
        throw (Get-AppString -Key 'ErrInvalidMapName' -Lang $effectiveLang)
    }

    $defaultShortcutName = Get-AppString -Key 'DefaultShortcutName' -Lang $effectiveLang
    $cleanName = if ([string]::IsNullOrWhiteSpace($ShortcutName)) {
        $defaultShortcutName
    } else {
        ($ShortcutName.Trim() -replace '[\\/:*?"<>|]', '_')
    }
    if ([string]::IsNullOrWhiteSpace($cleanName)) {
        $cleanName = $defaultShortcutName
    }

    $resolvedFolder = if ([string]::IsNullOrWhiteSpace($ShortcutFolder)) {
        [Environment]::GetFolderPath('Desktop')
    } else {
        $ShortcutFolder.Trim().Trim('"')
    }

    $shortcutPath = if ($CreateShortcut) {
        Join-Path $resolvedFolder ($cleanName + '.lnk')
    } else {
        ''
    }

    $iconLoc = ''
    if (-not [string]::IsNullOrWhiteSpace($CustomIconPath)) {
        $cleanIcon = $CustomIconPath.Trim().Trim('"')
        if (-not (Test-Path -LiteralPath $cleanIcon -PathType Leaf)) {
            throw (Get-AppString -Key 'ErrCustomIconNotFound' -Lang $effectiveLang -FormatArgs @($cleanIcon))
        }
        $iconLoc = "$cleanIcon,0"
    }
    else {
        $dlExe = Get-DeadlockExePath -CitadelPath $citadelPath
        if ($dlExe) {
            $iconLoc = "$dlExe,0"
        }
    }

    $profileId = Get-ProfileIdFromName -Name $cleanName

    # Sync mods into addons\ without touching foreign VPKs
    $syncResult = Sync-ModPackagesToAddons -CitadelPath $citadelPath -SourceModsDir $SourceModsDir -DataDir $DataDir -Lang $effectiveLang

    $toolRoot = Get-ToolRoot
    $launchScript = Join-Path $PSScriptRoot 'Launch.ps1'

    if ($CreateShortcut) {
        $shortcutDesc = Get-AppString -Key 'ShortcutDescNamed' -Lang $effectiveLang -FormatArgs @($cleanName)
        [void](New-ModShortcutFile `
            -ShortcutPath $shortcutPath `
            -LaunchScriptPath $launchScript `
            -ProfileId $profileId `
            -WorkingDir $toolRoot `
            -IconLocation $iconLoc `
            -Description $shortcutDesc `
            -DataDir $DataDir `
            -Lang $effectiveLang)
    }

    $ackList = @($AcknowledgedForeignVpks)
    if ($ackList.Count -eq 0 -and $syncResult.ForeignVpks.Count -gt 0) {
        $ackList = @($syncResult.ForeignVpks)
    }

    $existingProfile = Get-ProfileById -ProfileId $profileId -DataDir $DataDir
    $trackedShortcutPaths = New-Object System.Collections.Generic.List[string]
    $seenShortcutPaths = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    if ($existingProfile) {
        $prevPaths = Get-SafePropValue -Object $existingProfile -Name 'ShortcutPaths'
        if ($prevPaths) {
            foreach ($sp in $prevPaths) {
                if (-not [string]::IsNullOrWhiteSpace($sp) -and $seenShortcutPaths.Add($sp)) {
                    [void]$trackedShortcutPaths.Add($sp)
                }
            }
        }
        $prevSinglePath = Get-SafePropValue -Object $existingProfile -Name 'ShortcutPath'
        if (-not [string]::IsNullOrWhiteSpace($prevSinglePath) -and $seenShortcutPaths.Add($prevSinglePath)) {
            [void]$trackedShortcutPaths.Add($prevSinglePath)
        }
    }
    if ($CreateShortcut -and -not [string]::IsNullOrWhiteSpace($shortcutPath) -and $seenShortcutPaths.Add($shortcutPath)) {
        [void]$trackedShortcutPaths.Add($shortcutPath)
    }

    $profile = [pscustomobject]@{
        ProfileId               = $profileId
        ShortcutName            = $cleanName
        ShortcutPath            = $shortcutPath
        ShortcutPaths           = @($trackedShortcutPaths)
        CitadelPath             = $citadelPath
        SourceModsPath          = $SourceModsDir
        CustomIconPath          = $CustomIconPath
        MapName                 = $cleanMap
        LoadMapTwice            = [bool]($LoadMapTwice -and -not [string]::IsNullOrWhiteSpace($cleanMap))
        SvCheats                = [bool]$SvCheats
        AcknowledgedForeignVpks = @($ackList)
        UpdatedUtc              = (Get-Date).ToUniversalTime().ToString('o')
    }
    Save-Profile -Profile $profile -DataDir $DataDir

    return [pscustomobject]@{
        Profile        = $profile
        SyncResult     = $syncResult
        ShortcutPath   = $shortcutPath
    }
}

function Uninstall-AllManaged {
    param(
        [string]$CitadelPath = '',
        [string]$DataDir = '',
        [switch]$SkipProcessCheck,
        [string]$Lang = ''
    )

    $effectiveLang = Get-EffectiveLanguage -Lang $Lang -DataDir $DataDir
    if (-not $SkipProcessCheck -and (Test-DeadlockRunning)) {
        throw (Get-AppString -Key 'ErrDeadlockRunningUninstall' -Lang $effectiveLang)
    }

    $citadelTargets = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    if (-not [string]::IsNullOrWhiteSpace($CitadelPath)) {
        $resolved = Resolve-DeadlockCitadelPath -InputPath $CitadelPath
        if ($resolved) { [void]$citadelTargets.Add($resolved) }
        elseif (Test-Path -LiteralPath $CitadelPath -PathType Container) { [void]$citadelTargets.Add($CitadelPath) }
    }

    $reg = Get-ManagedVpkRegistry -DataDir $DataDir
    foreach ($k in $reg.ManagedByCitadel.Keys) {
        [void]$citadelTargets.Add($k)
    }

    $profiles = @(Get-SavedProfiles -DataDir $DataDir)
    foreach ($p in $profiles) {
        if ($p.CitadelPath) {
            [void]$citadelTargets.Add($p.CitadelPath)
        }
    }

    $repairedGameInfoCount = 0
    $removedVpkCount = 0
    $remainingForeignVpks = New-Object System.Collections.Generic.List[string]
    $unmanagedAddonsWarnings = New-Object System.Collections.Generic.List[string]

    foreach ($cPath in $citadelTargets) {
        if (Restore-GameInfo -CitadelPath $cPath -SkipProcessCheck:$SkipProcessCheck -Lang $effectiveLang) {
            $repairedGameInfoCount++
        }
        $giStatus = Test-GameInfoStatus -CitadelPath $cPath
        if ($giStatus.HasUnmanagedAddons) {
            [void]$unmanagedAddonsWarnings.Add($cPath)
        }

        $addonsDir = Join-Path $cPath 'addons'
        $managedFiles = @(Get-ManagedFilesForCitadel -CitadelPath $cPath -DataDir $DataDir)
        foreach ($mf in $managedFiles) {
            $fp = Join-Path $addonsDir $mf
            if (Test-Path -LiteralPath $fp -PathType Leaf) {
                Remove-Item -LiteralPath $fp -Force
                $removedVpkCount++
            }
        }
        Set-ManagedFilesForCitadel -CitadelPath $cPath -Files @() -DataDir $DataDir

        foreach ($fv in (Get-ForeignVpkFiles -CitadelPath $cPath -DataDir $DataDir)) {
            [void]$remainingForeignVpks.Add($fv)
        }
    }

    $removedShortcuts = 0
    $checkedShortcutPaths = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($p in $profiles) {
        $candidatePaths = New-Object System.Collections.Generic.List[string]
        $pPaths = Get-SafePropValue -Object $p -Name 'ShortcutPaths'
        if ($pPaths) {
            foreach ($sp in $pPaths) {
                if (-not [string]::IsNullOrWhiteSpace($sp)) { [void]$candidatePaths.Add($sp) }
            }
        }
        $pSingle = Get-SafePropValue -Object $p -Name 'ShortcutPath'
        if (-not [string]::IsNullOrWhiteSpace($pSingle)) {
            [void]$candidatePaths.Add($pSingle)
        }
        foreach ($sp in $candidatePaths) {
            if ($checkedShortcutPaths.Add($sp) -and (Test-IsManagedShortcut -ShortcutPath $sp)) {
                Remove-Item -LiteralPath $sp -Force
                $removedShortcuts++
            }
        }
        $pFile = Get-ProfileFilePath -ProfileId $p.ProfileId -DataDir $DataDir
        if (Test-Path -LiteralPath $pFile -PathType Leaf) {
            Remove-Item -LiteralPath $pFile -Force
        }
    }

    $regPath = Get-RegistryPath -DataDir $DataDir
    if (Test-Path -LiteralPath $regPath -PathType Leaf) {
        Remove-Item -LiteralPath $regPath -Force
    }

    return [pscustomobject]@{
        RepairedGameInfoCount   = $repairedGameInfoCount
        RemovedVpkCount         = $removedVpkCount
        RemovedShortcutCount    = $removedShortcuts
        RemainingForeignVpks    = @($remainingForeignVpks)
        UnmanagedAddonsWarnings = @($unmanagedAddonsWarnings)
    }
}

function Build-SteamLaunchArgs {
    param(
        [string]$MapName = '',
        [bool]$LoadMapTwice = $false,
        [bool]$SvCheats = $false,
        [string]$Lang = ''
    )

    $effectiveLang = Get-EffectiveLanguage -Lang $Lang
    $args = New-Object System.Collections.Generic.List[string]
    [void]$args.Add('-applaunch 1422450')

    $hasMap = -not [string]::IsNullOrWhiteSpace($MapName)
    if ($hasMap -and $LoadMapTwice) {
        [void]$args.Add('-condebug')
        [void]$args.Add('-console')
    }
    if ($SvCheats) {
        [void]$args.Add('+sv_cheats 1')
    }
    if ($hasMap) {
        $cleanMap = $MapName.Trim()
        if (-not (Test-ValidMapName -MapName $cleanMap)) {
            throw (Get-AppString -Key 'ErrInvalidMapArg' -Lang $effectiveLang -FormatArgs @($cleanMap))
        }
        [void]$args.Add("+map $cleanMap")
    }

    return ($args -join ' ')
}
