# Localized UI, dialog, tooltip, and error strings for Deadlock Mod Shortcut (PowerShell 5.1)
# IMPORTANT: Keep this file saved as UTF-8 WITH BOM so Windows PowerShell 5.1 reads Spanish accents properly.

$script:AppStrings = @{
    en = @{
        AppTitle                     = 'Deadlock Mod Shortcut'
        AppSubtitle                  = 'Your Deadlock icon is left as is. Create others that launch the game with the mods you pick.'
        LangEn                       = 'EN'
        LangEs                       = 'ES'

        GrpGameTitle                 = '1. Deadlock Installation'
        LblGamePath                  = 'Deadlock folder (or game\citadel):'
        BtnAutoDetect                = 'Auto-Detect'
        BtnBrowse                    = 'Browse...'
        GameStatusChecking           = 'Checking Deadlock path...'
        GameStatusNotFound           = 'Not found: gameinfo.gi was not detected at this path.'
        GameStatusValid              = 'Detected valid gameinfo.gi.'
        GameStatusLeftoverPatch      = 'Warning: gameinfo.gi still has a leftover patch (click Remove All Mods to fix it).'
        GameStatusUnmanagedAddons    = 'Note: gameinfo.gi has an external citadel/addons entry not created by this tool.'
        GameStatusForeignVpks        = '{0} existing unmanaged .vpk file(s) in addons\ (will not be overwritten).'

        GrpModsTitle                 = '2. Mods && Shortcut'
        LblModsFolder                = 'Source mods folder (.vpk files for this shortcut):'
        ModsStatusHint               = 'Pick a folder with .vpk files (subfolders and duplicate names supported).'
        ModsStatusMissing            = 'Selected mods folder does not exist.'
        ModsStatusZero               = '0 .vpk mods found in this folder.'
        ModsStatusReady              = '{0} mod package(s) ready to assign as pakNN_dir.vpk.'
        LblShortcutFolder            = 'Shortcut folder (optional, leave blank for Desktop):'
        LblShortcutName              = 'Shortcut name (optional):'
        DefaultShortcutName          = 'Deadlock (Modded)'
        LblIconPath                  = 'Custom icon .ico/.exe/image (optional):'

        GrpLaunchTitle               = '3. Launch Options (Optional)'
        LblMapName                   = 'Direct map to load (optional, e.g. jump_school):'
        ChkSvCheats                  = 'Enable +sv_cheats 1'
        ChkLoadTwice                 = 'Load map twice via console F7 (needed by some custom maps like Jump School)'

        BtnCreate                    = 'Create / Update Mod Shortcut'
        BtnUninstall                 = 'Remove All Mods && Repair gameinfo.gi'
        LblFooter                    = 'Tip: Use a different shortcut name for each mods folder.'

        TipLangEn                    = 'Switch interface language to English.'
        TipLangEs                    = 'Switch interface language to Spanish.'
        TipDeadlockPath              = 'Path to your Deadlock folder or game\citadel.'
        TipAutoDetect                = 'Search Steam libraries automatically to find Deadlock.'
        TipBrowseGame                = 'Browse manually for your Deadlock installation folder.'
        TipModsFolder                = 'Folder with the .vpk mods you want to use with this shortcut.'
        TipBrowseMods                = 'Select the folder containing your .vpk mod files.'
        TipShortcutFolder            = 'Destination folder for the shortcut. Leave blank to place it on your Desktop.'
        TipBrowseShortcut            = 'Choose the folder where the shortcut will be created.'
        TipShortcutName              = 'Name for this shortcut. Use different names to keep multiple mod profiles.'
        TipIconPath                  = 'Optional .ico, .exe, or image (.png/.jpg/.bmp) for the shortcut. Defaults to Deadlock''s icon.'
        TipBrowseIcon                = 'Choose a custom .ico, .exe, or image icon file.'
        TipMapName                   = 'Optional map name to load directly on startup (+map).'
        TipSvCheats                  = 'Pass +sv_cheats 1 when launching from this shortcut (useful for practice maps).'
        TipLoadTwice                 = 'Waits for the first map load in console.log, opens F7 console, and reloads the map.'
        TipCreate                    = 'Save this profile and create or update the Windows shortcut.'
        TipUninstall                 = 'Restore gameinfo.gi and remove mods and shortcuts created by this tool.'

        BtnOk                        = 'OK'
        BtnYes                       = 'Yes'
        BtnNo                        = 'No'
        TitleError                   = 'Error'
        TitleStartupError            = 'Deadlock Mod Shortcut - Startup Error'
        TitleExistingVpks            = 'Existing VPKs Detected'
        TitleUninstallConfirm        = 'Remove All & Repair gameinfo.gi'
        TitleCannotRepair            = 'Cannot Repair'

        MsgAutoDetectFailed          = 'Could not auto-detect Deadlock from Steam libraries. Please select the Deadlock folder manually.'
        DlgBrowseGameDesc            = 'Select your Deadlock folder (e.g. ...\steamapps\common\Deadlock or game\citadel)'
        DlgBrowseModsDesc            = 'Select the source folder containing your .vpk mod files'
        DlgBrowseShortcutDesc        = 'Select where to save the modded Deadlock shortcut'
        DlgBrowseIconTitle           = 'Select a custom shortcut icon'
        DlgBrowseIconFilter          = 'Icons and Images (*.ico;*.exe;*.png;*.jpg;*.jpeg;*.bmp)|*.ico;*.exe;*.png;*.jpg;*.jpeg;*.bmp|Icons and Executables (*.ico;*.exe)|*.ico;*.exe|Images (*.png;*.jpg;*.jpeg;*.bmp)|*.png;*.jpg;*.jpeg;*.bmp|All Files (*.*)|*.*'
        MsgInvalidGamePath           = 'Please select a valid Deadlock installation folder (must contain game\citadel\gameinfo.gi).'
        MsgConfirmZeroModsBlank      = 'No source mods folder was selected. Create shortcut with launch options only (0 mods)?'
        MsgModsFolderMissing         = "Source mods folder does not exist:`r`n{0}"
        MsgConfirmZeroModsEmptyDir   = "No .vpk files were found inside:`r`n{0}`r`n`r`nCreate shortcut without mods anyway?"
        MsgForeignVpksMore           = '... ({0} more)'
        MsgForeignVpksMenuConfirm    = "Found existing unmanaged .vpk file(s) in game\citadel\addons:`r`n  - {0}`r`n`r`nThis tool will NEVER overwrite or delete your existing VPKs, and will assign free pakNN slots to your selected mods.`r`nHowever, while playing via the modded shortcut, Deadlock enables citadel/addons and will also load these existing VPKs (your normal Deadlock icon isn't touched and keeps opening unmodded if you didn't mod it yourself).`r`n`r`nContinue?"
        MsgInstallSuccessHeader      = "Modded shortcut setup complete!`r`n`r`nMod packages linked to this shortcut: {0}"
        MsgInstallSuccessShortcut    = "`r`nShortcut created at:`r`n{0}"
        MsgInstallSuccessFooter      = "`r`n`r`nYour regular Deadlock shortcut isn't touched and keeps opening unmodded (if you didn't mod it yourself)."
        MsgUninstallConfirm          = "This will:`r`n  1. Repair gameinfo.gi (remove patches added by this tool)`r`n  2. Remove mod .vpk files installed by this tool`r`n  3. Delete shortcuts created by this tool`r`n`r`nPre-existing VPKs that were already in addons\ will NOT be touched.`r`n`r`nContinue?"
        MsgUninstallComplete         = "Cleanup complete!`r`n`r`ngameinfo.gi repaired: {0}`r`nManaged VPK files removed: {1}`r`nShortcuts removed: {2}"
        MsgUninstallRemainingForeign = "`r`n`r`nPre-existing unmanaged VPK(s) left untouched: {0}"
        MsgUninstallUnmanagedAddons   = "`r`n`r`nNote: gameinfo.gi still has an external 'Game citadel/addons' line not added by this tool."

        ErrOverwriteVpk              = 'Refusing to overwrite existing unmanaged VPK file: {0}'
        ErrOverwriteChunk            = 'Refusing to overwrite existing unmanaged VPK chunk: {0}'
        ErrDeadlockRunningRestore    = 'Deadlock is currently running and locks gameinfo.gi. Close Deadlock first and try again.'
        ErrDeadlockRunningPatch      = 'Deadlock is currently running and locks gameinfo.gi. Close Deadlock first.'
        ErrGameInfoNotFound          = 'gameinfo.gi not found at: {0}'
        ErrGameInfoAnchorMissing     = 'Could not find the "Game citadel" SearchPaths entry in gameinfo.gi.'
        ErrInvalidDeadlockInstall    = 'Deadlock installation folder is invalid (game\citadel\gameinfo.gi not found).'
        ErrSourceModsNotExist        = 'Source mods folder does not exist: {0}'
        ErrInvalidMapName            = 'Map name may only contain letters, numbers, underscores, hyphens, and slashes.'
        ErrCustomIconNotFound        = 'Custom icon file not found: {0}'
        ErrCustomIconInvalid         = 'Could not read or convert the custom icon file: {0}'
        ErrCustomIconUnsupported     = 'Unsupported icon file format ({0}). Choose a .ico, .exe, .png, .jpg, .jpeg, or .bmp file.'
        ErrDeadlockRunningUninstall  = 'Deadlock is currently running and locks gameinfo.gi. Close Deadlock first, then try again.'
        ErrDeadlockRunningInstall    = 'Deadlock is currently running. Close Deadlock first before creating or updating a mod shortcut.'
        ErrInvalidMapArg             = 'Invalid map name: {0}'
        ShortcutDescDefault          = 'Launch Deadlock with selected mods'
        ShortcutDescNamed            = 'Launch Deadlock ({0})'

        ErrProfileNotFound           = "Launcher profile '{0}' was not found. Recreate the shortcut from Deadlock Mod Shortcut."
        ErrAlreadyRunningLaunch      = 'Deadlock is already running. Close Deadlock first and launch the shortcut again.'
        ErrDeadlockPathMissingLaunch = "Deadlock was not found at '{0}'. Open Deadlock Mod Shortcut and update the game path."
        ErrSteamExeNotFound          = 'Could not locate steam.exe from the Steam installation.'
        ErrModsFolderMissingLaunch   = 'Source mods folder was not found: {0}'
        MsgForeignVpksLaunchPrompt   = "Found existing unmanaged .vpk file(s) in game\citadel\addons:`r`n  - {0}`r`n`r`nEnabling mods via this shortcut will also load these existing .vpk files while playing (they will not be overwritten or deleted, and your normal Deadlock icon isn't touched and keeps opening unmodded if you didn't mod it yourself).`r`n`r`nContinue launching?"
        ErrSteamLaunchTimeout        = 'Steam did not launch Deadlock within 3 minutes. Check if Steam is updating or waiting for login.'
        MsgMapReloadFallback         = "If the map asks to reload: press F7, type 'map {0}', and press Enter."
        MsgRestoreFailedWarning      = 'Could not restore gameinfo.gi automatically: {0}'
        MsgVpkCleanupFailedWarning   = 'Could not remove managed mod VPK(s) automatically: {0}'
    }

    es = @{
        AppTitle                     = 'Deadlock Mod Shortcut'
        AppSubtitle                  = 'Tu icono de Deadlock no se toca. Creá otros que abran el juego con los mods que elijas.'
        LangEn                       = 'EN'
        LangEs                       = 'ES'

        GrpGameTitle                 = '1. Instalación de Deadlock'
        LblGamePath                  = 'Carpeta de Deadlock (o game\citadel):'
        BtnAutoDetect                = 'Autodetectar'
        BtnBrowse                    = 'Examinar...'
        GameStatusChecking           = 'Revisando la ruta de Deadlock...'
        GameStatusNotFound           = 'No se encontró gameinfo.gi en esta ruta.'
        GameStatusValid              = 'Se detectó un gameinfo.gi válido.'
        GameStatusLeftoverPatch      = 'Aviso: gameinfo.gi todavía tiene un parche viejo (usá Quitar mods y reparar para limpiarlo).'
        GameStatusUnmanagedAddons    = 'Nota: gameinfo.gi tiene una entrada externa de citadel/addons que no creó esta herramienta.'
        GameStatusForeignVpks        = 'Hay {0} .vpk previo(s) en addons\ (no se van a pisar).'

        GrpModsTitle                 = '2. Mods y acceso directo'
        LblModsFolder                = 'Carpeta con tus mods (.vpk para este acceso directo):'
        ModsStatusHint               = 'Elegí una carpeta con archivos .vpk (soporta subcarpetas y nombres repetidos).'
        ModsStatusMissing            = 'La carpeta de mods elegida no existe.'
        ModsStatusZero               = 'No se encontraron archivos .vpk en esta carpeta.'
        ModsStatusReady              = '{0} paquete(s) de mod listos para asignar como pakNN_dir.vpk.'
        LblShortcutFolder            = 'Carpeta del acceso directo (opcional; si queda vacío va al Escritorio):'
        LblShortcutName              = 'Nombre del acceso (opcional):'
        DefaultShortcutName          = 'Deadlock (con mods)'
        LblIconPath                  = 'Icono custom .ico/.exe/imagen (opcional):'

        GrpLaunchTitle               = '3. Opciones de inicio (opcional)'
        LblMapName                   = 'Mapa directo a abrir (opcional, ej. jump_school):'
        ChkSvCheats                  = 'Activar +sv_cheats 1'
        ChkLoadTwice                 = 'Cargar el mapa dos veces por consola F7 (necesario en mapas como Jump School)'

        BtnCreate                    = 'Crear / actualizar acceso directo'
        BtnUninstall                 = 'Quitar mods y reparar gameinfo.gi'
        LblFooter                    = 'Tip: Usá un nombre de acceso distinto para cada carpeta de mods.'

        TipLangEn                    = 'Cambiar el idioma de la interfaz a inglés.'
        TipLangEs                    = 'Cambiar el idioma de la interfaz a español.'
        TipDeadlockPath              = 'Ruta a tu carpeta de Deadlock o a game\citadel.'
        TipAutoDetect                = 'Busca Deadlock automáticamente en las bibliotecas de Steam.'
        TipBrowseGame                = 'Elegí manualmente la carpeta donde está instalado Deadlock.'
        TipModsFolder                = 'Carpeta con los mods .vpk que querés usar en este acceso directo.'
        TipBrowseMods                = 'Seleccioná la carpeta donde guardás los archivos .vpk de este acceso.'
        TipShortcutFolder            = 'Carpeta donde guardar el acceso directo. Si la dejás vacía se guarda en el Escritorio.'
        TipBrowseShortcut            = 'Elegí en qué carpeta querés guardar el acceso directo.'
        TipShortcutName              = 'Nombre del acceso directo. Usá nombres distintos para tener varios accesos con otros mods.'
        TipIconPath                  = 'Archivo .ico, .exe o imagen (.png/.jpg/.bmp) opcional para el acceso. Si queda vacío usa el de Deadlock.'
        TipBrowseIcon                = 'Elegí un archivo .ico, .exe o imagen para el icono del acceso directo.'
        TipMapName                   = 'Nombre opcional de un mapa para abrirlo directo al iniciar (+map).'
        TipSvCheats                  = 'Agrega +sv_cheats 1 al abrir desde este acceso (útil para mapas de práctica).'
        TipLoadTwice                 = 'Espera la primera carga en console.log, abre la consola con F7 y vuelve a cargar el mapa.'
        TipCreate                    = 'Guarda este perfil y crea o actualiza el acceso directo.'
        TipUninstall                 = 'Repara gameinfo.gi y borra los mods y accesos creados por esta herramienta.'

        BtnOk                        = 'Aceptar'
        BtnYes                       = 'Sí'
        BtnNo                        = 'No'
        TitleError                   = 'Error'
        TitleStartupError            = 'Deadlock Mod Shortcut - Error al iniciar'
        TitleExistingVpks            = 'Se detectaron VPK previos'
        TitleUninstallConfirm        = 'Quitar todo y reparar gameinfo.gi'
        TitleCannotRepair            = 'No se pudo reparar'

        MsgAutoDetectFailed          = 'No se pudo autodetectar Deadlock en las bibliotecas de Steam. Elegí la carpeta de Deadlock manualmente.'
        DlgBrowseGameDesc            = 'Elegí tu carpeta de Deadlock (ej. ...\steamapps\common\Deadlock o game\citadel)'
        DlgBrowseModsDesc            = 'Elegí la carpeta que tiene los archivos .vpk de tus mods'
        DlgBrowseShortcutDesc        = 'Elegí dónde querés guardar el acceso directo con mods'
        DlgBrowseIconTitle           = 'Elegí un icono para el acceso directo'
        DlgBrowseIconFilter          = 'Iconos e imágenes (*.ico;*.exe;*.png;*.jpg;*.jpeg;*.bmp)|*.ico;*.exe;*.png;*.jpg;*.jpeg;*.bmp|Iconos y ejecutables (*.ico;*.exe)|*.ico;*.exe|Imágenes (*.png;*.jpg;*.jpeg;*.bmp)|*.png;*.jpg;*.jpeg;*.bmp|Todos los archivos (*.*)|*.*'
        MsgInvalidGamePath           = 'Elegí una carpeta válida de Deadlock (tiene que contener game\citadel\gameinfo.gi).'
        MsgConfirmZeroModsBlank      = 'No elegiste ninguna carpeta de mods. ¿Querés crear el acceso directo solo con opciones de inicio (0 mods)?'
        MsgModsFolderMissing         = "La carpeta de mods no existe:`r`n{0}"
        MsgConfirmZeroModsEmptyDir   = "No se encontraron archivos .vpk adentro de:`r`n{0}`r`n`r`n¿Querés crear el acceso directo sin mods igual?"
        MsgForeignVpksMore           = '... ({0} más)'
        MsgForeignVpksMenuConfirm    = "Se encontraron archivo(s) .vpk previos en game\citadel\addons:`r`n  - {0}`r`n`r`nEsta herramienta NUNCA va a pisar ni borrar tus VPK previos, y les va a asignar slots pakNN libres a los mods que elegiste.`r`nIgual, mientras jugás desde el acceso con mods, Deadlock habilita citadel/addons y también va a cargar esos VPK previos (tu icono normal de Deadlock no se toca y sigue abriendo sin mods si no le pusiste mods vos).`r`n`r`n¿Querés seguir?"
        MsgInstallSuccessHeader      = "¡Listo! Quedó configurado el acceso directo con mods.`r`n`r`nPaquetes de mods vinculados a este acceso: {0}"
        MsgInstallSuccessShortcut    = "`r`nAcceso directo creado en:`r`n{0}"
        MsgInstallSuccessFooter      = "`r`n`r`nTu acceso normal de Deadlock no se toca y sigue abriendo sin mods (si no le pusiste mods vos)."
        MsgUninstallConfirm          = "Esto va a:`r`n  1. Reparar gameinfo.gi (quitar los parches que agregó esta herramienta)`r`n  2. Borrar los .vpk de mods instalados por esta herramienta`r`n  3. Borrar los accesos directos creados por esta herramienta`r`n`r`nLos VPK previos que ya estaban en addons\ NO se van a tocar.`r`n`r`n¿Querés seguir?"
        MsgUninstallComplete         = "¡Limpieza terminada!`r`n`r`ngameinfo.gi reparados: {0}`r`nArchivos VPK quitados: {1}`r`nAccesos directos borrados: {2}"
        MsgUninstallRemainingForeign = "`r`n`r`nVPK previos dejados intactos: {0}"
        MsgUninstallUnmanagedAddons   = "`r`n`r`nNota: gameinfo.gi todavía tiene una línea externa 'Game citadel/addons' que no agregó esta herramienta."

        ErrOverwriteVpk              = 'Se canceló para no pisar un archivo VPK ajeno que ya existía: {0}'
        ErrOverwriteChunk            = 'Se canceló para no pisar un chunk VPK ajeno que ya existía: {0}'
        ErrDeadlockRunningRestore    = 'Deadlock está abierto y bloquea gameinfo.gi. Cerrá Deadlock primero y volvé a intentar.'
        ErrDeadlockRunningPatch      = 'Deadlock está abierto y bloquea gameinfo.gi. Cerrá Deadlock primero.'
        ErrGameInfoNotFound          = 'No se encontró gameinfo.gi en: {0}'
        ErrGameInfoAnchorMissing     = 'No se encontró la entrada "Game citadel" en SearchPaths dentro de gameinfo.gi.'
        ErrInvalidDeadlockInstall    = 'La carpeta de instalación de Deadlock no es válida (no se encontró game\citadel\gameinfo.gi).'
        ErrSourceModsNotExist        = 'La carpeta de mods no existe: {0}'
        ErrInvalidMapName            = 'El nombre del mapa solo puede tener letras, números, guiones bajos, guiones y barras.'
        ErrCustomIconNotFound        = 'No se encontró el archivo de icono custom: {0}'
        ErrCustomIconInvalid         = 'No se pudo leer o convertir el archivo de icono custom: {0}'
        ErrCustomIconUnsupported     = 'Formato de icono no compatible ({0}). Elegí un archivo .ico, .exe, .png, .jpg, .jpeg o .bmp.'
        ErrDeadlockRunningUninstall  = 'Deadlock está abierto y bloquea gameinfo.gi. Cerrá Deadlock primero y volvé a intentar.'
        ErrDeadlockRunningInstall    = 'Deadlock está abierto. Cerralo primero antes de crear o actualizar un acceso directo con mods.'
        ErrInvalidMapArg             = 'Nombre de mapa inválido: {0}'
        ShortcutDescDefault          = 'Abrir Deadlock con los mods elegidos'
        ShortcutDescNamed            = 'Abrir Deadlock ({0})'

        ErrProfileNotFound           = "No se encontró el perfil '{0}'. Volvé a crear el acceso directo desde Deadlock Mod Shortcut."
        ErrAlreadyRunningLaunch      = 'Deadlock ya está abierto. Cerralo primero y volvé a abrir este acceso directo.'
        ErrDeadlockPathMissingLaunch = "No se encontró Deadlock en '{0}'. Abrí Deadlock Mod Shortcut y actualizá la ruta del juego."
        ErrSteamExeNotFound          = 'No se pudo encontrar steam.exe en la instalación de Steam.'
        ErrModsFolderMissingLaunch   = 'No se encontró la carpeta de mods: {0}'
        MsgForeignVpksLaunchPrompt   = "Se encontraron archivo(s) .vpk previos en game\citadel\addons:`r`n  - {0}`r`n`r`nAl abrir con este acceso directo también se van a cargar esos .vpk mientras jugás (no se van a pisar ni borrar, y tu icono normal de Deadlock no se toca y sigue abriendo sin mods si no le pusiste mods vos).`r`n`r`n¿Querés abrir el juego igual?"
        ErrSteamLaunchTimeout        = 'Steam no abrió Deadlock en 3 minutos. Fijate si Steam se está actualizando o esperando que inicies sesión.'
        MsgMapReloadFallback         = "Si el mapa pide recargarse: apretá F7, escribí 'map {0}' y apretá Enter."
        MsgRestoreFailedWarning      = 'No se pudo restaurar gameinfo.gi automáticamente: {0}'
        MsgVpkCleanupFailedWarning   = 'No se pudieron quitar automáticamente los VPK de mods: {0}'
    }
}

function Resolve-AppLanguage {
    param([string]$Lang = '')
    if ($Lang -and $script:AppStrings.ContainsKey($Lang.ToLowerInvariant())) {
        return $Lang.ToLowerInvariant()
    }
    return 'en'
}

function Get-AppString {
    param(
        [Parameter(Mandatory = $true)][string]$Key,
        [string]$Lang = 'en',
        [object[]]$FormatArgs = @()
    )

    $resolvedLang = Resolve-AppLanguage -Lang $Lang
    $table = $script:AppStrings[$resolvedLang]
    $text = $null
    if ($table -and $table.ContainsKey($Key)) {
        $text = $table[$Key]
    }
    elseif ($script:AppStrings['en'].ContainsKey($Key)) {
        $text = $script:AppStrings['en'][$Key]
    }
    else {
        $text = $Key
    }

    if ($FormatArgs -and $FormatArgs.Count -gt 0) {
        return ([string]::Format($text, $FormatArgs))
    }
    return $text
}
