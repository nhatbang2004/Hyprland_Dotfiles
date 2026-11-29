//@ pragma Env QS_NO_RELOAD_POPUP=1
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.services
import Quickshell.Hyprland
import "./modules/bar/"
import "./modules/launcher/"
import "./modules/notifications/"
import "./modules/wallpaper"
import "./components/"

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    // Toast notifications on the focused screen (suppressed by DND)
    NotificationOverlay {}
     WallpaperPicker {}
    
    KeepAliveLoader {
        shown: LauncherService.visible
        exitDuration: WindowManagerService.closeDuration
        sourceComponent: Launcher {}
    }

    
    GlobalShortcut {
        name: "app_launcher"
        description: "App Launcher" 
        onPressed: WindowManagerService.openAfterClose("Launcher", () => LauncherService.toggle(), 0)
    }

    
    GlobalShortcut {
        name: "clipboard_history"
        description: "Clipboard history" 
        onPressed: WindowManagerService.openAfterClose("Launcher", () => LauncherService.toggleMode("clipboard"), 0)
    }
}
