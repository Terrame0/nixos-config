{
  lib,
  pkgs-unstable,
  ...
}: {
  # -- ui
  "editor.smoothScrolling" = true;
  "workbench.startupEditor" = "none";
  "workbench.welcome.enabled" = false;
  "workbench.tips.enabled" = false;
  "workbench.enableExperiments" = false;

  # -- behavior
  "explorer.confirmDelete" = false;
  "explorer.confirmDragAndDrop" = false;
  "keyboard.dispatch" = "keyCode";

  # -- system
  "terminal.external.linuxExec" = "foot";
  "terminal.integrated.profiles.linux" = {
    Nushell.path = lib.getExe pkgs-unstable.nushell;
  };
  "terminal.integrated.defaultProfile.linux" = "Nushell";
  "terminal.integrated.automationProfile.linux" = {
    path = "/bin/sh";
  };
  "security.workspace.trust.untrustedFiles" = "open";

  # -- updates
  "update.mode" = "none";
  "update.showReleaseNotes" = false;
  "extensions.autoUpdate" = "off";
  "extensions.autoCheckUpdates" = false;

  # -- misc
  "telemetry.telemetryLevel" = "off";
  "chat.disableAIFeatures" = true;
  "extensions.ignoreRecommendations" = true;
  "editor.unicodeHighlight.ambiguousCharacters" = false;
}
