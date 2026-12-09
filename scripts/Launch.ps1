# Background launcher invoked by the created modded shortcut.
# Syncs this shortcut's VPKs and patches gameinfo.gi before launch, waits while Deadlock runs,
# then restores gameinfo.gi and removes managed VPKs on exit.

param(
    [string]$ProfileId = '',
    [string]$DataDir = ''
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

. (Join-Path $PSScriptRoot 'Core.ps1')
. (Join-Path $PSScriptRoot 'ReloadMap.ps1')

function Wait-DeadlockProcessExit {
    Get-Process -Name 'deadlock' -ErrorAction SilentlyContinue | Wait-Process
    Start-Sleep -Seconds 2
}

function Invoke-ModShortcutLaunch {
    param(
        [Parameter(Mandatory = $true)][string]$ProfileId,
        [string]$DataDir = ''
    )

    $lang = Get-AppLanguage -DataDir $DataDir
    $title = Get-AppString -Key 'AppTitle' -Lang $lang

    try {
        $profile = Get-ProfileById -ProfileId $ProfileId -DataDir $DataDir
        if (-not $profile) {
            throw (Get-AppString -Key 'ErrProfileNotFound' -Lang $lang -FormatArgs @($ProfileId))
        }

        $shortcutNameVal = Get-SafePropValue -Object $profile -Name 'ShortcutName' -Default ''
        $title = if ($shortcutNameVal) { $shortcutNameVal } else { Get-AppString -Key 'AppTitle' -Lang $lang }

        if (Test-DeadlockRunning) {
            throw (Get-AppString -Key 'ErrAlreadyRunningLaunch' -Lang $lang)
        }

        $citadelProp = Get-SafePropValue -Object $profile -Name 'CitadelPath' -Default ''
        $citadelPath = Resolve-DeadlockCitadelPath -InputPath $citadelProp
        if (-not $citadelPath) {
            throw (Get-AppString -Key 'ErrDeadlockPathMissingLaunch' -Lang $lang -FormatArgs @($citadelProp))
        }

        $steamPath = Get-SteamInstallPath
        if (-not $steamPath -or -not (Test-Path -LiteralPath (Join-Path $steamPath 'steam.exe') -PathType Leaf)) {
            throw (Get-AppString -Key 'ErrSteamExeNotFound' -Lang $lang)
        }

        $sourceModsVal = Get-SafePropValue -Object $profile -Name 'SourceModsPath' -Default ''
        $sourceMods = if ($sourceModsVal) { $sourceModsVal } else { '' }
        if (-not [string]::IsNullOrWhiteSpace($sourceMods) -and -not (Test-Path -LiteralPath $sourceMods -PathType Container)) {
            throw (Get-AppString -Key 'ErrModsFolderMissingLaunch' -Lang $lang -FormatArgs @($sourceMods))
        }

        # Clean up any leftover managed VPKs or gameinfo patch from an abrupt prior shutdown
        [void](Remove-ManagedVpksFromAddons -CitadelPath $citadelPath -DataDir $DataDir -SkipProcessCheck -Lang $lang)
        [void](Restore-GameInfo -CitadelPath $citadelPath -SkipProcessCheck -Lang $lang)

        # Never silently activate unexpected third-party/user VPKs already in addons\
        $foreignVpks = @(Get-ForeignVpkFiles -CitadelPath $citadelPath -DataDir $DataDir)
        if ($foreignVpks.Count -gt 0) {
            $ackSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
            $ackProp = Get-SafePropValue -Object $profile -Name 'AcknowledgedForeignVpks'
            if ($ackProp) {
                foreach ($a in $ackProp) { [void]$ackSet.Add($a) }
            }
            $unacknowledged = @($foreignVpks | Where-Object { -not $ackSet.Contains($_) })
            if ($unacknowledged.Count -gt 0) {
                $preview = ($unacknowledged | Select-Object -First 8) -join "`r`n  - "
                if ($unacknowledged.Count -gt 8) {
                    $moreText = Get-AppString -Key 'MsgForeignVpksMore' -Lang $lang -FormatArgs @($unacknowledged.Count - 8)
                    $preview += "`r`n  $moreText"
                }
                $prompt = Get-AppString -Key 'MsgForeignVpksLaunchPrompt' -Lang $lang -FormatArgs @($preview)
                $choice = Show-AppDialog -Text $prompt -Title $title -Buttons 'YesNo' -Icon ([System.Windows.Forms.MessageBoxIcon]::Warning) -Lang $lang
                if ($choice -ne [System.Windows.Forms.DialogResult]::Yes) {
                    return
                }
                if ($null -eq $profile.PSObject.Properties['AcknowledgedForeignVpks']) {
                    $profile | Add-Member -NotePropertyName 'AcknowledgedForeignVpks' -NotePropertyValue @($foreignVpks)
                }
                else {
                    $profile.AcknowledgedForeignVpks = @($foreignVpks)
                }
                Save-Profile -Profile $profile -DataDir $DataDir
            }
        }

        $mapVal = Get-SafePropValue -Object $profile -Name 'MapName' -Default ''
        $mapName = if ($mapVal) { $mapVal } else { '' }
        $loadTwiceVal = [bool](Get-SafePropValue -Object $profile -Name 'LoadMapTwice' -Default $false)
        $loadTwice = [bool]($loadTwiceVal -and -not [string]::IsNullOrWhiteSpace($mapName))
        $svCheats = [bool](Get-SafePropValue -Object $profile -Name 'SvCheats' -Default $false)
        $launchArgs = Build-SteamLaunchArgs -MapName $mapName -LoadMapTwice $loadTwice -SvCheats $svCheats -Lang $lang

        try {
            [void](Sync-ModPackagesToAddons -CitadelPath $citadelPath -SourceModsDir $sourceMods -DataDir $DataDir -Lang $lang)
            [void](Invoke-PatchGameInfo -CitadelPath $citadelPath -Lang $lang)

            $logPath = Join-Path $citadelPath 'console.log'
            if ($loadTwice -and (Test-Path -LiteralPath $logPath -PathType Leaf)) {
                Remove-Item -LiteralPath $logPath -Force
            }

            $steamExe = Join-Path $steamPath 'steam.exe'
            Start-Process -FilePath $steamExe -ArgumentList $launchArgs

            $startLimit = (Get-Date).AddMinutes(3)
            while (-not (Test-DeadlockRunning)) {
                if ((Get-Date) -gt $startLimit) {
                    throw (Get-AppString -Key 'ErrSteamLaunchTimeout' -Lang $lang)
                }
                Start-Sleep -Seconds 2
            }

            if ($loadTwice) {
                $loadLimit = (Get-Date).AddMinutes(3)
                while ($true) {
                    if ((Get-Date) -gt $loadLimit -or -not (Test-DeadlockRunning)) {
                        return
                    }
                    if ((Test-Path -LiteralPath $logPath -PathType Leaf) -and
                        (Select-String -LiteralPath $logPath -Pattern 'SIGNONSTATE_SPAWN -> SIGNONSTATE_FULL' -Quiet)) {
                        break
                    }
                    Start-Sleep -Seconds 2
                }

                Start-Sleep -Seconds 5
                if ((Test-DeadlockRunning) -and -not (Send-DeadlockMapReload -MapName $mapName)) {
                    [void](Show-AppDialog -Text (Get-AppString -Key 'MsgMapReloadFallback' -Lang $lang -FormatArgs @($mapName)) -Title $title -Buttons 'OK' -Icon ([System.Windows.Forms.MessageBoxIcon]::Information) -Lang $lang)
                }
            }
        }
        finally {
            # Deadlock locks gameinfo.gi and active VPKs while open; clean up only after the process exits
            Wait-DeadlockProcessExit
            try {
                [void](Restore-GameInfo -CitadelPath $citadelPath -SkipProcessCheck -Lang $lang)
            }
            catch {
                [void](Show-AppDialog -Text (Get-AppString -Key 'MsgRestoreFailedWarning' -Lang $lang -FormatArgs @($_.Exception.Message)) -Title $title -Buttons 'OK' -Icon ([System.Windows.Forms.MessageBoxIcon]::Warning) -Lang $lang)
            }
            try {
                [void](Remove-ManagedVpksFromAddons -CitadelPath $citadelPath -DataDir $DataDir -SkipProcessCheck -Lang $lang)
            }
            catch {
                [void](Show-AppDialog -Text (Get-AppString -Key 'MsgVpkCleanupFailedWarning' -Lang $lang -FormatArgs @($_.Exception.Message)) -Title $title -Buttons 'OK' -Icon ([System.Windows.Forms.MessageBoxIcon]::Warning) -Lang $lang)
            }
        }
    }
    catch {
        [void](Show-AppDialog -Text $_.Exception.Message -Title $title -Buttons 'OK' -Icon ([System.Windows.Forms.MessageBoxIcon]::Error) -Lang $lang)
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    if ([string]::IsNullOrWhiteSpace($ProfileId)) {
        $langOnErr = Get-AppLanguage -DataDir $DataDir
        [void](Show-AppDialog -Text (Get-AppString -Key 'ErrProfileNotFound' -Lang $langOnErr -FormatArgs @('')) -Title (Get-AppString -Key 'AppTitle' -Lang $langOnErr) -Buttons 'OK' -Icon ([System.Windows.Forms.MessageBoxIcon]::Error) -Lang $langOnErr)
    }
    else {
        Invoke-ModShortcutLaunch -ProfileId $ProfileId -DataDir $DataDir
    }
}
