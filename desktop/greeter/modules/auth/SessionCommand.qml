pragma Singleton
import QtQuick

// Single fixed session (Hyprland); a session picker is out of scope.
// greetd.nix substitutes the absolute Hyprland path into argv at build time;
// never quote argv's literal in a comment, substituteInPlace would rewrite it too.
// zsh -l sources hm-session-vars.sh so home.sessionVariables reach the compositor;
// exec keeps a single PID for greetd/PAM. The inner quotes are required: greetd
// space-joins argv into `sh -c`, and unquoted zsh would run a bare `exec` and exit.
// AQ_DRM_DEVICES keeps the iGPU primary so eGPU hotplug can't change Hyprland's
// render card, and lists the eGPU second so its outputs are driven too. Aquamarine
// skips a listed path that doesn't exist (undocked login) and doesn't pick up a GPU
// that appears later, so docking mid-session needs a re-login for eGPU outputs.
// Paths must be colon-free since the variable is colon-separated.
QtObject {
    readonly property var argv: ["zsh", "-l", "-c", "'exec Hyprland'"]
    readonly property var environment: ["XDG_SESSION_TYPE=wayland", "XDG_CURRENT_DESKTOP=Hyprland", "XDG_SESSION_DESKTOP=Hyprland", "AQ_DRM_DEVICES=/dev/dri/igpu:/dev/dri/egpu"]
}
