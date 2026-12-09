# Sends the second map load command via Deadlock's in-game console (F7).
# Typing via console avoids writing persistent keybinds into the player's config.

if (-not ([System.Management.Automation.PSTypeName]'DeadlockModKeySender').Type) {
    Add-Type @'
using System;
using System.Runtime.InteropServices;

public static class DeadlockModKeySender {
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    [DllImport("user32.dll")] static extern uint MapVirtualKey(uint code, uint mapType);
    [DllImport("user32.dll")] static extern short VkKeyScan(char c);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();

    static void SendKeyEvent(byte vk, bool keyUp) {
        keybd_event(vk, (byte)MapVirtualKey(vk, 0), keyUp ? 2u : 0u, UIntPtr.Zero);
    }

    public static void PressKey(byte vk) {
        SendKeyEvent(vk, false);
        System.Threading.Thread.Sleep(30);
        SendKeyEvent(vk, true);
        System.Threading.Thread.Sleep(30);
    }

    // VkKeyScan respects the active keyboard layout (for example, underscore on non-US layouts)
    public static void TypeText(string text) {
        foreach (char c in text) {
            short key = VkKeyScan(c);
            if (key == -1) {
                continue;
            }
            bool shift = (key & 0x100) != 0;
            if (shift) SendKeyEvent(0x10, false);
            PressKey((byte)(key & 0xFF));
            if (shift) SendKeyEvent(0x10, true);
        }
    }
}
'@
}

function Send-DeadlockMapReload {
    param(
        [Parameter(Mandatory = $true)][string]$MapName
    )

    $cleanMap = $MapName.Trim()
    if ($cleanMap -notmatch '^[a-zA-Z0-9_\-\/]+$') {
        return $false
    }

    $game = Get-Process -Name 'deadlock' -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $game) {
        return $false
    }

    $hwnd = $game.MainWindowHandle
    if ($hwnd -eq [IntPtr]::Zero) {
        return $false
    }

    if ([DeadlockModKeySender]::GetForegroundWindow() -ne $hwnd) {
        [DeadlockModKeySender]::PressKey(0x12) # Alt unlocks foreground switching on Windows
        [void][DeadlockModKeySender]::SetForegroundWindow($hwnd)
        Start-Sleep -Milliseconds 800
    }

    if ([DeadlockModKeySender]::GetForegroundWindow() -ne $hwnd) {
        return $false
    }

    [DeadlockModKeySender]::PressKey(0x76) # F7 opens console
    Start-Sleep -Milliseconds 800
    [DeadlockModKeySender]::TypeText("map $cleanMap")
    [DeadlockModKeySender]::PressKey(0x0D) # Enter
    Start-Sleep -Milliseconds 300
    [DeadlockModKeySender]::PressKey(0x76) # F7 closes console
    return $true
}
