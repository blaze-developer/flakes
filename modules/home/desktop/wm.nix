{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.desktop.wm;
in
{
  options.desktop.wm = {
    enable = lib.mkEnableOption "a window manager";
    monitors = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            name = lib.mkOption { type = lib.types.str; };
            resolution = lib.mkOption {
              type = lib.types.str;
              default = "preferred";
            };
            position = lib.mkOption {
              type = lib.types.str;
              default = "auto";
            };
            scale = lib.mkOption {
              type = lib.types.number;
              default = 1.0;
            };
          };
        }
      );
    };
    scaling = lib.mkOption {
      type = lib.types.float;
      default = 1.0;
      description = ''
        The scaling factor for the window manager.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;
      systemd.variables = [ "--all" ];
      configType = "hyprlang";
      settings = {

        monitor = map (
          {
            name,
            resolution,
            position,
            scale,
          }:
          "${name}, ${resolution}, ${position}, ${toString scale}"
        ) cfg.monitors;

        env = [
          "QT_SCREEN_SCALE_FACTORS,${
            lib.strings.concatStringsSep ";" (map ({ name, scale, ... }: "${name}=${toString scale}") cfg.monitors)
          }"
          "ELECTRON_OZONE_PLATFORM_HINT,auto"
        ];

        general = {
          gaps_in = 5;
          gaps_out = 20;
          border_size = 2;
          resize_on_border = true;
          allow_tearing = false;
          layout = "dwindle";
        };

        dwindle = {
          preserve_split = true;
        };

        decoration = {
          rounding = 10;
          rounding_power = 2;
          active_opacity = 1.0;
          inactive_opacity = 1.0;

          shadow = {
            enabled = true;
            range = 4;
            render_power = 3;
            color = "rgba(1a1a1aee)";
          };

          blur = {
            enabled = true;
            size = 3;
            passes = 1;
            vibrancy = 0.1696;
          };
        };

        misc = {
          disable_hyprland_logo = true;
        };

        xwayland = {
          force_zero_scaling = true;
        };

        windowrule = [
          # XWayland window warning!
          # (
          #   let
          #     red = "rgb(240, 60, 40)";
          #     yellow = "rgb(248, 218, 68)";
          #     n = 3; # number of stripes
          #     stripe = builtins.concatStringsSep " " (
          #       builtins.genList (i: if lib.mod i 2 == 0 then red else yellow) (n)
          #     );
          #   in
          #     "border_color ${red}, match:xwayland true"
          # )
        ];

        exec-once = [
          "waybar"
          "hyprsunset"
          "awww-daemon"
        ];

        # Repeatable Bindings on Hold
        bindel = [
          ", XF86MonBrightnessUp, exec, brightnessctl -e4 -n2 set 5%+"
          ", XF86MonBrightnessDown, exec, brightnessctl -e4 -n2 set 5%-"

          ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
          ", XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
          ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
          ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ];

        # Bindings always available
        bindl = [
          ", XF86AudioPlay, exec, playerctl play-pause"
        ];

        # Mouse bindings
        bindm = [
          "SUPER, mouse:272, movewindow"
          "SUPER, mouse:273, resizewindow"
          "SUPER SHIFT, mouse:272, resizewindow"
        ];

        # Bindings only available when unlocked
        bind = [
          # Navigation
          "SUPER, RETURN, exec, alacritty"
          "SUPER, SPACE, exec, killall &  wofi --show drun -GI"
          "SUPER, C, killactive,"
          "SUPER, M, exit,"
          "SUPER, B, exec, floorp"
          # "SUPER, P, psuedo,"
          "SUPER, F, togglefloating"
          "SUPER SHIFT, F, fullscreen"
          "SUPER, J, layoutmsg, togglesplit"

          "SUPER, left, movefocus, l"
          "SUPER, right, movefocus, r"
          "SUPER, up, movefocus, u"
          "SUPER, down, movefocus, d"

          # Scrolling
          "SUPER, mouse_down, workspace, e+1"
          "SUPER, mouse_up, workspace, e-1"

          # FKeys
          "SUPER SHIFT, S, exec, grimblast copy area"
          ", Print, exec, grimblast copy screen"

          # Blue light filter
          "SUPER, N, exec, hyprctl hyprsunset temperature 1500" # night
          "SUPER, D, exec, hyprctl hyprsunset identity" # day

          # Passthroughs
          "CONTROL SHIFT, M, pass, class:vesktop"
          "CONTROL SHIFT, D, pass, class:vesktop"
        ]
        ++ (
          # workspaces
          # binds $mod + [shift +] {1..9} to [move to] workspace {1..9}
          builtins.concatLists (
            builtins.genList (
              i:
              let
                ws = i + 1;
              in
              [
                "SUPER, code:1${toString i}, workspace, ${toString ws}"
                "SUPER SHIFT, code:1${toString i}, movetoworkspace, ${toString ws}"
              ]
            ) 9
          )
        );
      };
    };

    programs.wofi.enable = true;

    home.packages = with pkgs; [
      awww
      nerd-fonts.fira-code
      brightnessctl
      playerctl
      wl-clipboard
      grimblast
      wev
      hyprsunset
      pywalfox-native
    ];

    services.hyprpolkitagent.enable = true;
  };
}
