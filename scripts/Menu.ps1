# WinForms GUI for Deadlock Mod Shortcut (PowerShell 5.1)

param(
    [string]$DataDir = '',
    [switch]$NoAutoDetect
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

. (Join-Path $PSScriptRoot 'Core.ps1')

function Set-ActionButtonStyle {
    param(
        [Parameter(Mandatory = $true)][System.Windows.Forms.Button]$Button,
        [string]$IconFileName = '',
        [int]$IconSizePx = 16,
        [string]$IconsDir = '',
        [System.Collections.Generic.List[System.Drawing.Image]]$ImageBag = $null
    )

    $Button.AutoSize = $false
    $Button.TextImageRelation = [System.Windows.Forms.TextImageRelation]::ImageBeforeText
    $Button.ImageAlign = [System.Drawing.ContentAlignment]::MiddleCenter
    $Button.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

    if (-not [string]::IsNullOrWhiteSpace($IconFileName)) {
        $iconPath = Get-AppIconPath -FileName $IconFileName -IconsDir $IconsDir
        if ($iconPath) {
            $img = Get-ScaledButtonImage -Path $iconPath -SizePx $IconSizePx
            if ($img) {
                $Button.Image = $img
                if ($null -ne $ImageBag) {
                    [void]$ImageBag.Add($img)
                }
            }
        }
    }
}

function New-DeadlockModShortcutForm {
    param(
        [string]$DataDir = '',
        [string]$IconsDir = '',
        [string]$InitialLang = '',
        [switch]$NoAutoDetect
    )

    $resolvedLang = if (-not [string]::IsNullOrWhiteSpace($InitialLang)) {
        $script:ActiveLanguage = Resolve-AppLanguage -Lang $InitialLang
        $script:ActiveLanguage
    }
    else {
        Get-AppLanguage -DataDir $DataDir
    }

    $fontRegular = New-Object System.Drawing.Font('Segoe UI', 9.25)
    $fontBold = New-Object System.Drawing.Font('Segoe UI', 9.25, [System.Drawing.FontStyle]::Bold)
    $fontSmall = New-Object System.Drawing.Font('Segoe UI', 8.25)
    $fontTitle = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold)
    $fontSub = New-Object System.Drawing.Font('Segoe UI', 8.75)

    $loadedImages = New-Object System.Collections.Generic.List[System.Drawing.Image]

    $form = New-Object System.Windows.Forms.Form
    $form.Name = 'frmMain'
    $form.Text = Get-AppString -Key 'AppTitle' -Lang $resolvedLang
    $form.ClientSize = New-Object System.Drawing.Size(700, 664)
    $form.AutoScaleDimensions = New-Object System.Drawing.SizeF(96, 96)
    $form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::Dpi
    $form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $form.MaximizeBox = $false
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
    $form.BackColor = [System.Drawing.Color]::FromArgb(245, 247, 250)
    $form.Font = $fontRegular

    $appIcoPath = Get-AppIconPath -FileName 'app.ico' -IconsDir $IconsDir
    if ($appIcoPath) {
        try {
            $form.Icon = New-Object System.Drawing.Icon($appIcoPath)
        }
        catch { }
    }

    $toolTip = New-Object System.Windows.Forms.ToolTip
    $toolTip.AutoPopDelay = 8000
    $toolTip.InitialDelay = 400
    $toolTip.ReshowDelay = 200
    $toolTip.ShowAlways = $true

    # Header Banner
    $header = New-Object System.Windows.Forms.Panel
    $header.Name = 'pnlHeader'
    $header.Location = New-Object System.Drawing.Point(0, 0)
    $header.Size = New-Object System.Drawing.Size(700, 72)
    $header.BackColor = [System.Drawing.Color]::FromArgb(27, 36, 48)
    $form.Controls.Add($header)

    $lblTitle = New-Object System.Windows.Forms.Label
    $lblTitle.Name = 'lblTitle'
    $lblTitle.Font = $fontTitle
    $lblTitle.ForeColor = [System.Drawing.Color]::White
    $lblTitle.Location = New-Object System.Drawing.Point(18, 10)
    $lblTitle.Size = New-Object System.Drawing.Size(564, 26)
    $lblTitle.AutoSize = $false
    $header.Controls.Add($lblTitle)

    $lblSubtitle = New-Object System.Windows.Forms.Label
    $lblSubtitle.Name = 'lblSubtitle'
    $lblSubtitle.Font = $fontSub
    $lblSubtitle.ForeColor = [System.Drawing.Color]::FromArgb(190, 202, 216)
    $lblSubtitle.Location = New-Object System.Drawing.Point(20, 38)
    $lblSubtitle.Size = New-Object System.Drawing.Size(568, 24)
    $lblSubtitle.AutoSize = $false
    $header.Controls.Add($lblSubtitle)

    $btnLangEn = New-Object System.Windows.Forms.Button
    $btnLangEn.Name = 'btnLangEn'
    $btnLangEn.Text = 'EN'
    $btnLangEn.AutoSize = $false
    $btnLangEn.Location = New-Object System.Drawing.Point(598, 20)
    $btnLangEn.Size = New-Object System.Drawing.Size(40, 28)
    $btnLangEn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnLangEn.FlatAppearance.BorderSize = 1
    $btnLangEn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $header.Controls.Add($btnLangEn)

    $btnLangEs = New-Object System.Windows.Forms.Button
    $btnLangEs.Name = 'btnLangEs'
    $btnLangEs.Text = 'ES'
    $btnLangEs.AutoSize = $false
    $btnLangEs.Location = New-Object System.Drawing.Point(644, 20)
    $btnLangEs.Size = New-Object System.Drawing.Size(40, 28)
    $btnLangEs.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnLangEs.FlatAppearance.BorderSize = 1
    $btnLangEs.Cursor = [System.Windows.Forms.Cursors]::Hand
    $header.Controls.Add($btnLangEs)

    # Group 1: Deadlock Installation
    $grpGame = New-Object System.Windows.Forms.GroupBox
    $grpGame.Name = 'grpGame'
    $grpGame.Font = $fontBold
    $grpGame.ForeColor = [System.Drawing.Color]::FromArgb(31, 35, 40)
    $grpGame.Location = New-Object System.Drawing.Point(16, 84)
    $grpGame.Size = New-Object System.Drawing.Size(668, 122)
    $form.Controls.Add($grpGame)

    $lblGamePath = New-Object System.Windows.Forms.Label
    $lblGamePath.Name = 'lblGamePath'
    $lblGamePath.Font = $fontRegular
    $lblGamePath.Location = New-Object System.Drawing.Point(14, 24)
    $lblGamePath.Size = New-Object System.Drawing.Size(640, 20)
    $lblGamePath.AutoSize = $false
    $grpGame.Controls.Add($lblGamePath)

    $txtDeadlockPath = New-Object System.Windows.Forms.TextBox
    $txtDeadlockPath.Name = 'txtDeadlockPath'
    $txtDeadlockPath.Font = $fontRegular
    $txtDeadlockPath.Location = New-Object System.Drawing.Point(14, 46)
    $txtDeadlockPath.Size = New-Object System.Drawing.Size(384, 24)
    $grpGame.Controls.Add($txtDeadlockPath)

    $btnAutoDetect = New-Object System.Windows.Forms.Button
    $btnAutoDetect.Name = 'btnAutoDetect'
    $btnAutoDetect.Font = $fontRegular
    $btnAutoDetect.Location = New-Object System.Drawing.Point(406, 44)
    $btnAutoDetect.Size = New-Object System.Drawing.Size(128, 28)
    $btnAutoDetect.FlatStyle = [System.Windows.Forms.FlatStyle]::Standard
    $btnAutoDetect.UseVisualStyleBackColor = $true
    Set-ActionButtonStyle -Button $btnAutoDetect -IconFileName 'autodetect.png' -IconSizePx 16 -IconsDir $IconsDir -ImageBag $loadedImages
    $grpGame.Controls.Add($btnAutoDetect)

    $btnBrowseGame = New-Object System.Windows.Forms.Button
    $btnBrowseGame.Name = 'btnBrowseGame'
    $btnBrowseGame.Font = $fontRegular
    $btnBrowseGame.Location = New-Object System.Drawing.Point(542, 44)
    $btnBrowseGame.Size = New-Object System.Drawing.Size(112, 28)
    $btnBrowseGame.FlatStyle = [System.Windows.Forms.FlatStyle]::Standard
    $btnBrowseGame.UseVisualStyleBackColor = $true
    Set-ActionButtonStyle -Button $btnBrowseGame -IconFileName 'browse.png' -IconSizePx 16 -IconsDir $IconsDir -ImageBag $loadedImages
    $grpGame.Controls.Add($btnBrowseGame)

    $lblGameStatus = New-Object System.Windows.Forms.Label
    $lblGameStatus.Name = 'lblGameStatus'
    $lblGameStatus.Font = $fontSmall
    $lblGameStatus.Location = New-Object System.Drawing.Point(14, 78)
    $lblGameStatus.Size = New-Object System.Drawing.Size(640, 36)
    $lblGameStatus.AutoSize = $false
    $grpGame.Controls.Add($lblGameStatus)

    # Group 2: Mods & Shortcut
    $grpMods = New-Object System.Windows.Forms.GroupBox
    $grpMods.Name = 'grpMods'
    $grpMods.Font = $fontBold
    $grpMods.ForeColor = [System.Drawing.Color]::FromArgb(31, 35, 40)
    $grpMods.Location = New-Object System.Drawing.Point(16, 216)
    $grpMods.Size = New-Object System.Drawing.Size(668, 236)
    $form.Controls.Add($grpMods)

    $lblModsFolder = New-Object System.Windows.Forms.Label
    $lblModsFolder.Name = 'lblModsFolder'
    $lblModsFolder.Font = $fontRegular
    $lblModsFolder.Location = New-Object System.Drawing.Point(14, 24)
    $lblModsFolder.Size = New-Object System.Drawing.Size(640, 20)
    $lblModsFolder.AutoSize = $false
    $grpMods.Controls.Add($lblModsFolder)

    $txtModsFolder = New-Object System.Windows.Forms.TextBox
    $txtModsFolder.Name = 'txtModsFolder'
    $txtModsFolder.Font = $fontRegular
    $txtModsFolder.Location = New-Object System.Drawing.Point(14, 46)
    $txtModsFolder.Size = New-Object System.Drawing.Size(520, 24)
    $grpMods.Controls.Add($txtModsFolder)

    $btnBrowseMods = New-Object System.Windows.Forms.Button
    $btnBrowseMods.Name = 'btnBrowseMods'
    $btnBrowseMods.Font = $fontRegular
    $btnBrowseMods.Location = New-Object System.Drawing.Point(542, 44)
    $btnBrowseMods.Size = New-Object System.Drawing.Size(112, 28)
    $btnBrowseMods.FlatStyle = [System.Windows.Forms.FlatStyle]::Standard
    $btnBrowseMods.UseVisualStyleBackColor = $true
    Set-ActionButtonStyle -Button $btnBrowseMods -IconFileName 'browse.png' -IconSizePx 16 -IconsDir $IconsDir -ImageBag $loadedImages
    $grpMods.Controls.Add($btnBrowseMods)

    $lblModsStatus = New-Object System.Windows.Forms.Label
    $lblModsStatus.Name = 'lblModsStatus'
    $lblModsStatus.Font = $fontSmall
    $lblModsStatus.ForeColor = [System.Drawing.Color]::FromArgb(87, 96, 106)
    $lblModsStatus.Location = New-Object System.Drawing.Point(14, 76)
    $lblModsStatus.Size = New-Object System.Drawing.Size(640, 20)
    $lblModsStatus.AutoSize = $false
    $grpMods.Controls.Add($lblModsStatus)

    $chkCreateShortcut = New-Object System.Windows.Forms.CheckBox
    $chkCreateShortcut.Name = 'chkCreateShortcut'
    $chkCreateShortcut.Font = $fontRegular
    $chkCreateShortcut.Checked = $true
    $chkCreateShortcut.Location = New-Object System.Drawing.Point(14, 102)
    $chkCreateShortcut.Size = New-Object System.Drawing.Size(640, 22)
    $chkCreateShortcut.AutoSize = $false
    $grpMods.Controls.Add($chkCreateShortcut)

    $txtShortcutFolder = New-Object System.Windows.Forms.TextBox
    $txtShortcutFolder.Name = 'txtShortcutFolder'
    $txtShortcutFolder.Font = $fontRegular
    $txtShortcutFolder.Location = New-Object System.Drawing.Point(14, 126)
    $txtShortcutFolder.Size = New-Object System.Drawing.Size(520, 24)
    $grpMods.Controls.Add($txtShortcutFolder)

    $btnBrowseShortcut = New-Object System.Windows.Forms.Button
    $btnBrowseShortcut.Name = 'btnBrowseShortcut'
    $btnBrowseShortcut.Font = $fontRegular
    $btnBrowseShortcut.Location = New-Object System.Drawing.Point(542, 124)
    $btnBrowseShortcut.Size = New-Object System.Drawing.Size(112, 28)
    $btnBrowseShortcut.FlatStyle = [System.Windows.Forms.FlatStyle]::Standard
    $btnBrowseShortcut.UseVisualStyleBackColor = $true
    Set-ActionButtonStyle -Button $btnBrowseShortcut -IconFileName 'browse.png' -IconSizePx 16 -IconsDir $IconsDir -ImageBag $loadedImages
    $grpMods.Controls.Add($btnBrowseShortcut)

    $lblShortcutName = New-Object System.Windows.Forms.Label
    $lblShortcutName.Name = 'lblShortcutName'
    $lblShortcutName.Font = $fontRegular
    $lblShortcutName.Location = New-Object System.Drawing.Point(14, 162)
    $lblShortcutName.Size = New-Object System.Drawing.Size(260, 20)
    $lblShortcutName.AutoSize = $false
    $grpMods.Controls.Add($lblShortcutName)

    $txtShortcutName = New-Object System.Windows.Forms.TextBox
    $txtShortcutName.Name = 'txtShortcutName'
    $txtShortcutName.Font = $fontRegular
    $txtShortcutName.Text = Get-AppString -Key 'DefaultShortcutName' -Lang $resolvedLang
    $txtShortcutName.Location = New-Object System.Drawing.Point(14, 184)
    $txtShortcutName.Size = New-Object System.Drawing.Size(260, 24)
    $grpMods.Controls.Add($txtShortcutName)

    $lblIconPath = New-Object System.Windows.Forms.Label
    $lblIconPath.Name = 'lblIconPath'
    $lblIconPath.Font = $fontRegular
    $lblIconPath.Location = New-Object System.Drawing.Point(288, 162)
    $lblIconPath.Size = New-Object System.Drawing.Size(246, 20)
    $lblIconPath.AutoSize = $false
    $grpMods.Controls.Add($lblIconPath)

    $txtIconPath = New-Object System.Windows.Forms.TextBox
    $txtIconPath.Name = 'txtIconPath'
    $txtIconPath.Font = $fontRegular
    $txtIconPath.Location = New-Object System.Drawing.Point(288, 184)
    $txtIconPath.Size = New-Object System.Drawing.Size(246, 24)
    $grpMods.Controls.Add($txtIconPath)

    $btnBrowseIcon = New-Object System.Windows.Forms.Button
    $btnBrowseIcon.Name = 'btnBrowseIcon'
    $btnBrowseIcon.Font = $fontRegular
    $btnBrowseIcon.Location = New-Object System.Drawing.Point(542, 182)
    $btnBrowseIcon.Size = New-Object System.Drawing.Size(112, 28)
    $btnBrowseIcon.FlatStyle = [System.Windows.Forms.FlatStyle]::Standard
    $btnBrowseIcon.UseVisualStyleBackColor = $true
    Set-ActionButtonStyle -Button $btnBrowseIcon -IconFileName 'browse.png' -IconSizePx 16 -IconsDir $IconsDir -ImageBag $loadedImages
    $grpMods.Controls.Add($btnBrowseIcon)

    # Group 3: Launch Options
    $grpLaunch = New-Object System.Windows.Forms.GroupBox
    $grpLaunch.Name = 'grpLaunch'
    $grpLaunch.Font = $fontBold
    $grpLaunch.ForeColor = [System.Drawing.Color]::FromArgb(31, 35, 40)
    $grpLaunch.Location = New-Object System.Drawing.Point(16, 462)
    $grpLaunch.Size = New-Object System.Drawing.Size(668, 114)
    $form.Controls.Add($grpLaunch)

    $lblMapName = New-Object System.Windows.Forms.Label
    $lblMapName.Name = 'lblMapName'
    $lblMapName.Font = $fontRegular
    $lblMapName.Location = New-Object System.Drawing.Point(14, 24)
    $lblMapName.Size = New-Object System.Drawing.Size(340, 20)
    $lblMapName.AutoSize = $false
    $grpLaunch.Controls.Add($lblMapName)

    $txtMapName = New-Object System.Windows.Forms.TextBox
    $txtMapName.Name = 'txtMapName'
    $txtMapName.Font = $fontRegular
    $txtMapName.Location = New-Object System.Drawing.Point(14, 46)
    $txtMapName.Size = New-Object System.Drawing.Size(260, 24)
    $grpLaunch.Controls.Add($txtMapName)

    $chkSvCheats = New-Object System.Windows.Forms.CheckBox
    $chkSvCheats.Name = 'chkSvCheats'
    $chkSvCheats.Font = $fontRegular
    $chkSvCheats.Location = New-Object System.Drawing.Point(288, 48)
    $chkSvCheats.Size = New-Object System.Drawing.Size(366, 22)
    $chkSvCheats.AutoSize = $false
    $grpLaunch.Controls.Add($chkSvCheats)

    $chkLoadTwice = New-Object System.Windows.Forms.CheckBox
    $chkLoadTwice.Name = 'chkLoadTwice'
    $chkLoadTwice.Font = $fontRegular
    $chkLoadTwice.Enabled = $false
    $chkLoadTwice.Location = New-Object System.Drawing.Point(14, 80)
    $chkLoadTwice.Size = New-Object System.Drawing.Size(640, 22)
    $chkLoadTwice.AutoSize = $false
    $grpLaunch.Controls.Add($chkLoadTwice)

    # Bottom Action Buttons
    $btnCreate = New-Object System.Windows.Forms.Button
    $btnCreate.Name = 'btnCreate'
    $btnCreate.Font = $fontBold
    $btnCreate.BackColor = [System.Drawing.Color]::FromArgb(31, 111, 235)
    $btnCreate.ForeColor = [System.Drawing.Color]::White
    $btnCreate.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnCreate.FlatAppearance.BorderSize = 0
    $btnCreate.Location = New-Object System.Drawing.Point(16, 588)
    $btnCreate.Size = New-Object System.Drawing.Size(326, 40)
    Set-ActionButtonStyle -Button $btnCreate -IconFileName 'create.png' -IconSizePx 20 -IconsDir $IconsDir -ImageBag $loadedImages
    $form.Controls.Add($btnCreate)

    $btnUninstall = New-Object System.Windows.Forms.Button
    $btnUninstall.Name = 'btnUninstall'
    $btnUninstall.Font = $fontBold
    $btnUninstall.BackColor = [System.Drawing.Color]::FromArgb(255, 241, 240)
    $btnUninstall.ForeColor = [System.Drawing.Color]::FromArgb(180, 35, 24)
    $btnUninstall.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnUninstall.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(240, 180, 175)
    $btnUninstall.FlatAppearance.BorderSize = 1
    $btnUninstall.Location = New-Object System.Drawing.Point(358, 588)
    $btnUninstall.Size = New-Object System.Drawing.Size(326, 40)
    Set-ActionButtonStyle -Button $btnUninstall -IconFileName 'repair.png' -IconSizePx 20 -IconsDir $IconsDir -ImageBag $loadedImages
    $form.Controls.Add($btnUninstall)

    $lblFooter = New-Object System.Windows.Forms.Label
    $lblFooter.Name = 'lblFooter'
    $lblFooter.Font = $fontSmall
    $lblFooter.ForeColor = [System.Drawing.Color]::FromArgb(87, 96, 106)
    $lblFooter.Location = New-Object System.Drawing.Point(16, 634)
    $lblFooter.Size = New-Object System.Drawing.Size(668, 20)
    $lblFooter.AutoSize = $false
    $form.Controls.Add($lblFooter)

    # Shared UI reference map captured by closures so event handlers work after function returns
    $ui = @{
        Form               = $form
        DataDir            = $DataDir
        IconsDir           = $IconsDir
        Lang               = $resolvedLang
        FontRegular        = $fontRegular
        FontBold           = $fontBold
        ToolTip            = $toolTip
        btnLangEn          = $btnLangEn
        btnLangEs          = $btnLangEs
        lblTitle           = $lblTitle
        lblSubtitle        = $lblSubtitle
        grpGame            = $grpGame
        lblGamePath        = $lblGamePath
        txtDeadlockPath    = $txtDeadlockPath
        btnAutoDetect      = $btnAutoDetect
        btnBrowseGame      = $btnBrowseGame
        lblGameStatus      = $lblGameStatus
        grpMods            = $grpMods
        lblModsFolder      = $lblModsFolder
        txtModsFolder      = $txtModsFolder
        btnBrowseMods      = $btnBrowseMods
        lblModsStatus      = $lblModsStatus
        chkCreateShortcut  = $chkCreateShortcut
        txtShortcutFolder  = $txtShortcutFolder
        btnBrowseShortcut  = $btnBrowseShortcut
        lblShortcutName    = $lblShortcutName
        txtShortcutName    = $txtShortcutName
        lblIconPath        = $lblIconPath
        txtIconPath        = $txtIconPath
        btnBrowseIcon      = $btnBrowseIcon
        grpLaunch          = $grpLaunch
        lblMapName         = $lblMapName
        txtMapName         = $txtMapName
        chkSvCheats        = $chkSvCheats
        chkLoadTwice       = $chkLoadTwice
        btnCreate          = $btnCreate
        btnUninstall       = $btnUninstall
        lblFooter          = $lblFooter
    }
    $form.Tag = $ui

    $updateGameStatus = {
        $l = $ui.Lang
        $resolved = Resolve-DeadlockCitadelPath -InputPath $ui.txtDeadlockPath.Text
        if (-not $resolved) {
            $ui.lblGameStatus.Text = Get-AppString -Key 'GameStatusNotFound' -Lang $l
            $ui.lblGameStatus.ForeColor = [System.Drawing.Color]::FromArgb(180, 35, 24)
            return
        }

        $giStatus = Test-GameInfoStatus -CitadelPath $resolved
        $foreign = @(Get-ForeignVpkFiles -CitadelPath $resolved -DataDir $ui.DataDir)
        $parts = New-Object System.Collections.Generic.List[string]
        [void]$parts.Add((Get-AppString -Key 'GameStatusValid' -Lang $l))

        if ($giStatus.IsPatchedByTool) {
            [void]$parts.Add((Get-AppString -Key 'GameStatusLeftoverPatch' -Lang $l))
        }
        elseif ($giStatus.HasUnmanagedAddons) {
            [void]$parts.Add((Get-AppString -Key 'GameStatusUnmanagedAddons' -Lang $l))
        }

        if ($foreign.Count -gt 0) {
            [void]$parts.Add((Get-AppString -Key 'GameStatusForeignVpks' -Lang $l -FormatArgs @($foreign.Count)))
        }

        $ui.lblGameStatus.Text = ($parts -join ' ')
        if ($giStatus.IsPatchedByTool -or $foreign.Count -gt 0) {
            $ui.lblGameStatus.ForeColor = [System.Drawing.Color]::FromArgb(154, 103, 0)
        }
        else {
            $ui.lblGameStatus.ForeColor = [System.Drawing.Color]::FromArgb(26, 127, 55)
        }
    }.GetNewClosure()

    $updateModsStatus = {
        $l = $ui.Lang
        $dir = $ui.txtModsFolder.Text.Trim().Trim('"')
        if ([string]::IsNullOrWhiteSpace($dir)) {
            $ui.lblModsStatus.Text = Get-AppString -Key 'ModsStatusHint' -Lang $l
            $ui.lblModsStatus.ForeColor = [System.Drawing.Color]::FromArgb(87, 96, 106)
            return
        }
        if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
            $ui.lblModsStatus.Text = Get-AppString -Key 'ModsStatusMissing' -Lang $l
            $ui.lblModsStatus.ForeColor = [System.Drawing.Color]::FromArgb(180, 35, 24)
            return
        }
        $pkgs = @(Get-SourceModPackages -SourceDir $dir)
        if ($pkgs.Count -eq 0) {
            $ui.lblModsStatus.Text = Get-AppString -Key 'ModsStatusZero' -Lang $l
            $ui.lblModsStatus.ForeColor = [System.Drawing.Color]::FromArgb(154, 103, 0)
        }
        else {
            $ui.lblModsStatus.Text = Get-AppString -Key 'ModsStatusReady' -Lang $l -FormatArgs @($pkgs.Count)
            $ui.lblModsStatus.ForeColor = [System.Drawing.Color]::FromArgb(26, 127, 55)
        }
    }.GetNewClosure()

    $updateLaunchOptionState = {
        $hasMap = -not [string]::IsNullOrWhiteSpace($ui.txtMapName.Text)
        $ui.chkLoadTwice.Enabled = $hasMap
        if (-not $hasMap) {
            $ui.chkLoadTwice.Checked = $false
        }
    }.GetNewClosure()

    $applyLanguage = {
        param(
            [string]$NewLang,
            [bool]$Persist = $true
        )

        $prevLang = $ui.Lang
        $l = Resolve-AppLanguage -Lang $NewLang
        $ui.Lang = $l
        $script:ActiveLanguage = $l
        if ($Persist) {
            [void](Set-AppLanguage -Language $l -DataDir $ui.DataDir)
        }

        $prevDefaultName = Get-AppString -Key 'DefaultShortcutName' -Lang $prevLang
        $newDefaultName = Get-AppString -Key 'DefaultShortcutName' -Lang $l
        if ([string]::IsNullOrWhiteSpace($ui.txtShortcutName.Text) -or $ui.txtShortcutName.Text -eq $prevDefaultName) {
            $ui.txtShortcutName.Text = $newDefaultName
        }

        $ui.Form.Text = Get-AppString -Key 'AppTitle' -Lang $l
        $ui.lblTitle.Text = Get-AppString -Key 'AppTitle' -Lang $l
        $ui.lblSubtitle.Text = Get-AppString -Key 'AppSubtitle' -Lang $l
        $ui.btnLangEn.Text = Get-AppString -Key 'LangEn' -Lang $l
        $ui.btnLangEs.Text = Get-AppString -Key 'LangEs' -Lang $l

        $activeBack = [System.Drawing.Color]::FromArgb(31, 111, 235)
        $activeFore = [System.Drawing.Color]::White
        $activeBorder = [System.Drawing.Color]::FromArgb(110, 168, 254)
        $inactiveBack = [System.Drawing.Color]::FromArgb(43, 55, 72)
        $inactiveFore = [System.Drawing.Color]::FromArgb(190, 202, 216)
        $inactiveBorder = [System.Drawing.Color]::FromArgb(72, 88, 110)

        if ($l -eq 'en') {
            $ui.btnLangEn.BackColor = $activeBack
            $ui.btnLangEn.ForeColor = $activeFore
            $ui.btnLangEn.Font = $ui.FontBold
            $ui.btnLangEn.FlatAppearance.BorderColor = $activeBorder

            $ui.btnLangEs.BackColor = $inactiveBack
            $ui.btnLangEs.ForeColor = $inactiveFore
            $ui.btnLangEs.Font = $ui.FontRegular
            $ui.btnLangEs.FlatAppearance.BorderColor = $inactiveBorder
        }
        else {
            $ui.btnLangEs.BackColor = $activeBack
            $ui.btnLangEs.ForeColor = $activeFore
            $ui.btnLangEs.Font = $ui.FontBold
            $ui.btnLangEs.FlatAppearance.BorderColor = $activeBorder

            $ui.btnLangEn.BackColor = $inactiveBack
            $ui.btnLangEn.ForeColor = $inactiveFore
            $ui.btnLangEn.Font = $ui.FontRegular
            $ui.btnLangEn.FlatAppearance.BorderColor = $inactiveBorder
        }

        $ui.grpGame.Text = Get-AppString -Key 'GrpGameTitle' -Lang $l
        $ui.lblGamePath.Text = Get-AppString -Key 'LblGamePath' -Lang $l
        $ui.btnAutoDetect.Text = Get-AppString -Key 'BtnAutoDetect' -Lang $l
        $ui.btnBrowseGame.Text = Get-AppString -Key 'BtnBrowse' -Lang $l

        $ui.grpMods.Text = Get-AppString -Key 'GrpModsTitle' -Lang $l
        $ui.lblModsFolder.Text = Get-AppString -Key 'LblModsFolder' -Lang $l
        $ui.btnBrowseMods.Text = Get-AppString -Key 'BtnBrowse' -Lang $l
        $ui.chkCreateShortcut.Text = Get-AppString -Key 'ChkCreateShortcut' -Lang $l
        $ui.btnBrowseShortcut.Text = Get-AppString -Key 'BtnBrowse' -Lang $l
        $ui.lblShortcutName.Text = Get-AppString -Key 'LblShortcutName' -Lang $l
        $ui.lblIconPath.Text = Get-AppString -Key 'LblIconPath' -Lang $l
        $ui.btnBrowseIcon.Text = Get-AppString -Key 'BtnBrowse' -Lang $l

        $ui.grpLaunch.Text = Get-AppString -Key 'GrpLaunchTitle' -Lang $l
        $ui.lblMapName.Text = Get-AppString -Key 'LblMapName' -Lang $l
        $ui.chkSvCheats.Text = Get-AppString -Key 'ChkSvCheats' -Lang $l
        $ui.chkLoadTwice.Text = Get-AppString -Key 'ChkLoadTwice' -Lang $l

        $ui.btnCreate.Text = Get-AppString -Key 'BtnCreate' -Lang $l
        $ui.btnUninstall.Text = Get-AppString -Key 'BtnUninstall' -Lang $l
        $ui.lblFooter.Text = Get-AppString -Key 'LblFooter' -Lang $l

        # Tooltips
        $ui.ToolTip.SetToolTip($ui.btnLangEn, (Get-AppString -Key 'TipLangEn' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.btnLangEs, (Get-AppString -Key 'TipLangEs' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.txtDeadlockPath, (Get-AppString -Key 'TipDeadlockPath' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.btnAutoDetect, (Get-AppString -Key 'TipAutoDetect' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.btnBrowseGame, (Get-AppString -Key 'TipBrowseGame' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.txtModsFolder, (Get-AppString -Key 'TipModsFolder' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.btnBrowseMods, (Get-AppString -Key 'TipBrowseMods' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.chkCreateShortcut, (Get-AppString -Key 'TipCreateShortcut' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.txtShortcutFolder, (Get-AppString -Key 'TipShortcutFolder' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.btnBrowseShortcut, (Get-AppString -Key 'TipBrowseShortcut' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.txtShortcutName, (Get-AppString -Key 'TipShortcutName' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.txtIconPath, (Get-AppString -Key 'TipIconPath' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.btnBrowseIcon, (Get-AppString -Key 'TipBrowseIcon' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.txtMapName, (Get-AppString -Key 'TipMapName' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.chkSvCheats, (Get-AppString -Key 'TipSvCheats' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.chkLoadTwice, (Get-AppString -Key 'TipLoadTwice' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.btnCreate, (Get-AppString -Key 'TipCreate' -Lang $l))
        $ui.ToolTip.SetToolTip($ui.btnUninstall, (Get-AppString -Key 'TipUninstall' -Lang $l))

        & $updateGameStatus
        & $updateModsStatus
    }.GetNewClosure()

    $ui.UpdateGameStatus = $updateGameStatus
    $ui.UpdateModsStatus = $updateModsStatus
    $ui.UpdateLaunchOptionState = $updateLaunchOptionState
    $ui.ApplyLanguage = $applyLanguage

    # Control Event Handlers
    $btnLangEn.Add_Click({
        & $ui.ApplyLanguage 'en' $true
    }.GetNewClosure())

    $btnLangEs.Add_Click({
        & $ui.ApplyLanguage 'es' $true
    }.GetNewClosure())

    $txtDeadlockPath.Add_TextChanged($updateGameStatus)
    $txtModsFolder.Add_TextChanged($updateModsStatus)
    $txtMapName.Add_TextChanged($updateLaunchOptionState)

    $chkCreateShortcut.Add_CheckedChanged({
        $enabled = $ui.chkCreateShortcut.Checked
        $ui.txtShortcutFolder.Enabled = $enabled
        $ui.btnBrowseShortcut.Enabled = $enabled
        $ui.txtShortcutName.Enabled = $enabled
        $ui.txtIconPath.Enabled = $enabled
        $ui.btnBrowseIcon.Enabled = $enabled
    }.GetNewClosure())

    $btnAutoDetect.Add_Click({
        $l = $ui.Lang
        $found = Find-DeadlockCitadelPath
        if ($found) {
            $ui.txtDeadlockPath.Text = $found
        }
        else {
            [void](Show-AppDialog `
                -Text (Get-AppString -Key 'MsgAutoDetectFailed' -Lang $l) `
                -Title (Get-AppString -Key 'AppTitle' -Lang $l) `
                -Buttons 'OK' `
                -Icon ([System.Windows.Forms.MessageBoxIcon]::Information) `
                -Lang $l `
                -Owner $ui.Form)
        }
        & $ui.UpdateGameStatus
    }.GetNewClosure())

    $btnBrowseGame.Add_Click({
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = Get-AppString -Key 'DlgBrowseGameDesc' -Lang $ui.Lang
        if ($ui.txtDeadlockPath.Text -and (Test-Path -LiteralPath $ui.txtDeadlockPath.Text)) {
            $dlg.SelectedPath = $ui.txtDeadlockPath.Text
        }
        if ($dlg.ShowDialog($ui.Form) -eq [System.Windows.Forms.DialogResult]::OK) {
            $resolved = Resolve-DeadlockCitadelPath -InputPath $dlg.SelectedPath
            $ui.txtDeadlockPath.Text = if ($resolved) { $resolved } else { $dlg.SelectedPath }
        }
        $dlg.Dispose()
    }.GetNewClosure())

    $btnBrowseMods.Add_Click({
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = Get-AppString -Key 'DlgBrowseModsDesc' -Lang $ui.Lang
        if ($ui.txtModsFolder.Text -and (Test-Path -LiteralPath $ui.txtModsFolder.Text)) {
            $dlg.SelectedPath = $ui.txtModsFolder.Text
        }
        if ($dlg.ShowDialog($ui.Form) -eq [System.Windows.Forms.DialogResult]::OK) {
            $ui.txtModsFolder.Text = $dlg.SelectedPath
        }
        $dlg.Dispose()
    }.GetNewClosure())

    $btnBrowseShortcut.Add_Click({
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = Get-AppString -Key 'DlgBrowseShortcutDesc' -Lang $ui.Lang
        $desktop = [Environment]::GetFolderPath('Desktop')
        $dlg.SelectedPath = if ($ui.txtShortcutFolder.Text -and (Test-Path -LiteralPath $ui.txtShortcutFolder.Text)) { $ui.txtShortcutFolder.Text } else { $desktop }
        if ($dlg.ShowDialog($ui.Form) -eq [System.Windows.Forms.DialogResult]::OK) {
            $ui.txtShortcutFolder.Text = $dlg.SelectedPath
        }
        $dlg.Dispose()
    }.GetNewClosure())

    $btnBrowseIcon.Add_Click({
        $dlg = New-Object System.Windows.Forms.OpenFileDialog
        $dlg.Title = Get-AppString -Key 'DlgBrowseIconTitle' -Lang $ui.Lang
        $dlg.Filter = Get-AppString -Key 'DlgBrowseIconFilter' -Lang $ui.Lang
        if ($dlg.ShowDialog($ui.Form) -eq [System.Windows.Forms.DialogResult]::OK) {
            $ui.txtIconPath.Text = $dlg.FileName
        }
        $dlg.Dispose()
    }.GetNewClosure())

    $btnCreate.Add_Click({
        $l = $ui.Lang
        $appTitle = Get-AppString -Key 'AppTitle' -Lang $l
        try {
            $resolvedCitadel = Resolve-DeadlockCitadelPath -InputPath $ui.txtDeadlockPath.Text
            if (-not $resolvedCitadel) {
                [void](Show-AppDialog `
                    -Text (Get-AppString -Key 'MsgInvalidGamePath' -Lang $l) `
                    -Title $appTitle `
                    -Buttons 'OK' `
                    -Icon ([System.Windows.Forms.MessageBoxIcon]::Warning) `
                    -Lang $l `
                    -Owner $ui.Form)
                return
            }

            $modsDir = $ui.txtModsFolder.Text.Trim().Trim('"')
            if ([string]::IsNullOrWhiteSpace($modsDir)) {
                $ans = Show-AppDialog `
                    -Text (Get-AppString -Key 'MsgConfirmZeroModsBlank' -Lang $l) `
                    -Title $appTitle `
                    -Buttons 'YesNo' `
                    -Icon ([System.Windows.Forms.MessageBoxIcon]::Question) `
                    -Lang $l `
                    -Owner $ui.Form
                if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }
            }
            else {
                if (-not (Test-Path -LiteralPath $modsDir -PathType Container)) {
                    [void](Show-AppDialog `
                        -Text (Get-AppString -Key 'MsgModsFolderMissing' -Lang $l -FormatArgs @($modsDir)) `
                        -Title $appTitle `
                        -Buttons 'OK' `
                        -Icon ([System.Windows.Forms.MessageBoxIcon]::Warning) `
                        -Lang $l `
                        -Owner $ui.Form)
                    return
                }
                $pkgs = @(Get-SourceModPackages -SourceDir $modsDir)
                if ($pkgs.Count -eq 0) {
                    $ans = Show-AppDialog `
                        -Text (Get-AppString -Key 'MsgConfirmZeroModsEmptyDir' -Lang $l -FormatArgs @($modsDir)) `
                        -Title $appTitle `
                        -Buttons 'YesNo' `
                        -Icon ([System.Windows.Forms.MessageBoxIcon]::Question) `
                        -Lang $l `
                        -Owner $ui.Form
                    if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }
                }
            }

            $foreign = @(Get-ForeignVpkFiles -CitadelPath $resolvedCitadel -DataDir $ui.DataDir)
            if ($foreign.Count -gt 0) {
                $preview = ($foreign | Select-Object -First 8) -join "`r`n  - "
                if ($foreign.Count -gt 8) {
                    $moreText = Get-AppString -Key 'MsgForeignVpksMore' -Lang $l -FormatArgs @($foreign.Count - 8)
                    $preview += "`r`n  $moreText"
                }
                $warnMsg = Get-AppString -Key 'MsgForeignVpksMenuConfirm' -Lang $l -FormatArgs @($preview)
                $ack = Show-AppDialog `
                    -Text $warnMsg `
                    -Title (Get-AppString -Key 'TitleExistingVpks' -Lang $l) `
                    -Buttons 'YesNo' `
                    -Icon ([System.Windows.Forms.MessageBoxIcon]::Warning) `
                    -Lang $l `
                    -Owner $ui.Form
                if ($ack -ne [System.Windows.Forms.DialogResult]::Yes) { return }
            }

            $res = Install-ModShortcut `
                -DeadlockInputPath $resolvedCitadel `
                -SourceModsDir $modsDir `
                -ShortcutFolder $ui.txtShortcutFolder.Text `
                -ShortcutName $ui.txtShortcutName.Text `
                -CustomIconPath $ui.txtIconPath.Text `
                -MapName $ui.txtMapName.Text `
                -LoadMapTwice $ui.chkLoadTwice.Checked `
                -SvCheats $ui.chkSvCheats.Checked `
                -CreateShortcut $ui.chkCreateShortcut.Checked `
                -AcknowledgedForeignVpks $foreign `
                -DataDir $ui.DataDir `
                -Lang $l

            & $ui.UpdateGameStatus
            & $ui.UpdateModsStatus

            $summary = Get-AppString -Key 'MsgInstallSuccessHeader' -Lang $l -FormatArgs @($res.SyncResult.PackageCount)
            if ($res.ShortcutPath) {
                $summary += Get-AppString -Key 'MsgInstallSuccessShortcut' -Lang $l -FormatArgs @($res.ShortcutPath)
            }
            $summary += Get-AppString -Key 'MsgInstallSuccessFooter' -Lang $l

            [void](Show-AppDialog `
                -Text $summary `
                -Title $appTitle `
                -Buttons 'OK' `
                -Icon ([System.Windows.Forms.MessageBoxIcon]::Information) `
                -Lang $l `
                -Owner $ui.Form)
        }
        catch {
            [void](Show-AppDialog `
                -Text $_.Exception.Message `
                -Title (Get-AppString -Key 'TitleError' -Lang $l) `
                -Buttons 'OK' `
                -Icon ([System.Windows.Forms.MessageBoxIcon]::Error) `
                -Lang $l `
                -Owner $ui.Form)
        }
    }.GetNewClosure())

    $btnUninstall.Add_Click({
        $l = $ui.Lang
        $confirm = Show-AppDialog `
            -Text (Get-AppString -Key 'MsgUninstallConfirm' -Lang $l) `
            -Title (Get-AppString -Key 'TitleUninstallConfirm' -Lang $l) `
            -Buttons 'YesNo' `
            -Icon ([System.Windows.Forms.MessageBoxIcon]::Warning) `
            -Lang $l `
            -Owner $ui.Form
        if ($confirm -ne [System.Windows.Forms.DialogResult]::Yes) { return }

        try {
            $res = Uninstall-AllManaged -CitadelPath $ui.txtDeadlockPath.Text -DataDir $ui.DataDir -Lang $l
            & $ui.UpdateGameStatus

            $msg = Get-AppString -Key 'MsgUninstallComplete' -Lang $l -FormatArgs @(
                $res.RepairedGameInfoCount,
                $res.RemovedVpkCount,
                $res.RemovedShortcutCount
            )
            if ($res.RemainingForeignVpks.Count -gt 0) {
                $msg += Get-AppString -Key 'MsgUninstallRemainingForeign' -Lang $l -FormatArgs @($res.RemainingForeignVpks.Count)
            }
            if ($res.UnmanagedAddonsWarnings.Count -gt 0) {
                $msg += Get-AppString -Key 'MsgUninstallUnmanagedAddons' -Lang $l
            }

            [void](Show-AppDialog `
                -Text $msg `
                -Title (Get-AppString -Key 'AppTitle' -Lang $l) `
                -Buttons 'OK' `
                -Icon ([System.Windows.Forms.MessageBoxIcon]::Information) `
                -Lang $l `
                -Owner $ui.Form)
        }
        catch {
            [void](Show-AppDialog `
                -Text $_.Exception.Message `
                -Title (Get-AppString -Key 'TitleCannotRepair' -Lang $l) `
                -Buttons 'OK' `
                -Icon ([System.Windows.Forms.MessageBoxIcon]::Error) `
                -Lang $l `
                -Owner $ui.Form)
        }
    }.GetNewClosure())

    $form.Add_FormClosed({
        foreach ($img in $loadedImages) {
            if ($null -ne $img) {
                $img.Dispose()
            }
        }
        $toolTip.Dispose()
    }.GetNewClosure())

    # Initial population
    if (-not $NoAutoDetect) {
        $saved = @(Get-SavedProfiles -DataDir $DataDir)
        if ($saved.Count -gt 0) {
            $last = $saved[0]
            $savedCitadel = Get-SafePropValue -Object $last -Name 'CitadelPath'
            $savedMods = Get-SafePropValue -Object $last -Name 'SourceModsPath'
            $savedShortcutPath = Get-SafePropValue -Object $last -Name 'ShortcutPath'
            $savedShortcutName = Get-SafePropValue -Object $last -Name 'ShortcutName'
            $savedIconPath = Get-SafePropValue -Object $last -Name 'CustomIconPath'
            $savedMapName = Get-SafePropValue -Object $last -Name 'MapName'
            if ($savedCitadel) { $txtDeadlockPath.Text = $savedCitadel }
            if ($savedMods) { $txtModsFolder.Text = $savedMods }
            if ($savedShortcutPath) { $txtShortcutFolder.Text = Split-Path -Parent $savedShortcutPath }
            if ($savedShortcutName) { $txtShortcutName.Text = $savedShortcutName }
            if ($savedIconPath) { $txtIconPath.Text = $savedIconPath }
            if ($savedMapName) { $txtMapName.Text = $savedMapName }
            $chkLoadTwice.Checked = [bool](Get-SafePropValue -Object $last -Name 'LoadMapTwice' -Default $false)
            $chkSvCheats.Checked = [bool](Get-SafePropValue -Object $last -Name 'SvCheats' -Default $false)
        }
        if ([string]::IsNullOrWhiteSpace($txtDeadlockPath.Text)) {
            $detected = Find-DeadlockCitadelPath
            if ($detected) {
                $txtDeadlockPath.Text = $detected
            }
        }
    }

    & $applyLanguage $resolvedLang $false
    & $updateLaunchOptionState
    $form.ActiveControl = $btnCreate

    return $form
}

# Only run Application::Run when executed directly (allows dot-sourcing for automated tests/screenshots)
if ($MyInvocation.InvocationName -ne '.') {
    try {
        $mainForm = New-DeadlockModShortcutForm -DataDir $DataDir -NoAutoDetect:$NoAutoDetect
        [void][System.Windows.Forms.Application]::Run($mainForm)
    }
    catch {
        $langOnErr = Get-AppLanguage -DataDir $DataDir
        [void](Show-AppDialog `
            -Text $_.Exception.Message `
            -Title (Get-AppString -Key 'TitleStartupError' -Lang $langOnErr) `
            -Buttons 'OK' `
            -Icon ([System.Windows.Forms.MessageBoxIcon]::Error) `
            -Lang $langOnErr)
    }
}
