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
    programs.pywal = {
      enable = true;
      package = pkgs.pywal16.overrideAttrs (old: {
        makeWrapperArgs = [
          "--prefix"
          "PATH"
          ":"
          "${lib.makeBinPath [pkgs.imagemagick]}"
        ];
      });
    };

    programs.bash.initExtra = ''
      (cat ~/.cache/wal/sequences &)
    '';

    programs.bash.enable = true; # Enable bash to have bashrc work

    # Add variable colors to hyprland lua config
    home.file.".config/wal/templates/colors-hyprland.lua".source = ./templates/colors-hyprland.lua;

    wayland.windowManager.hyprland = {
      extraLuaFiles = {
        "theming" = ''
          require("~/.cache/wal/colors-hyprland.lua")
        '';
      };

      settings.config.general.col = {
        active_border = lib.generators.mkLuaInline ''{ colors = { color6, color7 }, angle = 45.0 }'';
        inactive_border = lib.generators.mkLuaInline ''background'';
      };
    };

    # Style hyprtoolkit applications
    # programs.hyprtoolkit = {
    #   enable = true;
    #   settings = {

    #   };
    # };
  };
}
