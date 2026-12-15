{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.desktop.theming;
in {
  options.desktop.theming = {
    enable = lib.mkEnableOption "theming through pywal";
  };

  config = lib.mkIf cfg.enable {
    programs.pywal.enable = true;

    programs.bash.initExtra = ''
      (cat ~/.cache/wal/sequences &)
    '';

    programs.bash.enable = true; # Enable bash to have bashrc work

    # Add variable colors to hyprland lua config
    home.file.".config/wal/templates/colors-hyprland.lua".source = ./templates/colors-hyprland.lua;
    home.file.".config/wal/templates/colors-hyprland.conf".source = ./templates/colors-hyprland.conf;

    wayland.windowManager.hyprland = {
      extraLuaFiles = {
        # Add a lua file that requires the colors from the wal output.
        "import-colors" = ''
          require("~/.cache/wal/colors-hyprland.lua")
        '';
      };

      settings.config.general.col = {
        # Use the colors required from extraLuaFiles
        active_border = lib.generators.mkLuaInline ''{ colors = { color6, color7 }, angle = 45.0 }'';
        inactive_border = lib.generators.mkLuaInline ''background'';
      };
    };

    # Style hyprtoolkit applications (uses hyprlang)
    programs.hyprtoolkit = {
      enable = true;
      settings = {
        # source = "~/.cache/wal/colors-hyprland.conf";
        background = "$background";
      };
    };

    # Add source of colors hyprlang file to hyprtoolkit
    xdg.configFile."hypr/hyprtoolkit.conf".text = lib.mkBefore ''
      source = ~/.cache/wal/colors-hyprland.conf
    '';
  };
}
