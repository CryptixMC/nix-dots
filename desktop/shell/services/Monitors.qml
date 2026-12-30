pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Focused-screen lookup for the single-instance overlays, plus a guard that turns
// an output back on when an unplug leaves every connected one disabled (e.g. the
// laptop panel was switched off and the external monitor is then pulled).
Singleton {
    id: root

    readonly property var focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null

    // Preferred output to revive; any connected one is used if it's absent.
    readonly property string builtinOutput: "eDP-1"

    // Hyprland's placeholder outputs, never real screens.
    function isVirtual(name) {
        return name.startsWith("FALLBACK") || name.startsWith("HEADLESS");
    }

    function enable(name) {
        Quickshell.execDetached(["hyprctl", "eval", `hl.monitor({ output = "${name}", mode = "preferred", position = "auto", scale = 1 })`]);
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name.startsWith("monitorremoved") || event.name.startsWith("monitoradded"))
                checkTimer.restart();
        }
    }

    // Gives kanshi time to apply its profile for the new output set first.
    Timer {
        id: checkTimer
        interval: 2000
        onTriggered: {
            checkProc.running = false;
            checkProc.running = true;
        }
    }

    Process {
        id: checkProc
        command: ["hyprctl", "monitors", "all", "-j"]
        environment: ({
                "LD_LIBRARY_PATH": ""
            })
        stdout: StdioCollector {
            onStreamFinished: {
                let monitors;
                try {
                    monitors = JSON.parse(text);
                } catch (e) {
                    return;
                }
                const real = monitors.filter(m => !root.isVirtual(m.name));
                if (real.length === 0 || real.some(m => !m.disabled))
                    return;
                const target = real.find(m => m.name === root.builtinOutput) ?? real[0];
                console.warn(`Monitors: every output is disabled, turning ${target.name} back on`);
                root.enable(target.name);
            }
        }
    }
}
