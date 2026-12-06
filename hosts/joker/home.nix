{lib, ...}: {
  imports = [../../modules/home];

  home.stateVersion = "25.11";

  # Bluetooth stuff'
  # wayland.windowManager.hyprland.settings.on = {
  #   _args = [
  #     "hyprland.start"
  #     (lib.generators.mkLuaInline ''hl.exec_cmd("blueman-applet")'')
  #   ];
  # };

  desktop = {
    enable = true;
    wm.monitors = [
      {
        name = "eDP-1";
        resolution = "3840x2400";
        position = "0x500";
        scale = 2.0;
      }
      # {
      #   name = "";
      #   resolution = "1920x1080";
      #   position = "1920x0";
      # }
      # {
      #   name = "";
      #   resolution = "1920x1080";
      #   position = "3840x0";
      # }
    ];
  };

  suites.robotics.enable = true;
}
