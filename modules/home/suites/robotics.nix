{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.suites.robotics;

  vscode-wpilib = pkgs.vscode-extensions.wpilibsuite.vscode-wpilib;
in {
  options.suites.robotics = {
    enable = lib.mkEnableOption "Robotics home manager configurations.";
  };

  config = lib.mkIf cfg.enable {
    programs.vscodium.profiles.default.extensions = [
      vscode-wpilib
    ];
  };
}
