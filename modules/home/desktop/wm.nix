{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.desktop.wm;

  # Helper function for making environment variables
  mkEnv = key: value: {
    _args = [
      key
      value
    ];
  };

  # Helper function for calling dispatchers on binds
  mkBindFlags = keys: dispatch: flags: {
    _args = [
      keys
      (lib.generators.mkLuaInline dispatch)
      flags
    ];
  };

  mkBindExecFlags = keys: command: flags: mkBindFlags keys ''hl.dsp.exec_cmd("${command}")'' flags;

  # Default flag assignment
  mkBind = keys: dispatch: mkBindFlags keys dispatch {};
  mkBindExec = keys: command: mkBindExecFlags keys command {};
in {
  options.desktop.wm = {
    enable = lib.mkEnableOption "a window manager";
    monitors = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            name = lib.mkOption {type = lib.types.str;};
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
      # systemd.variables = ["--all"];
      configType = "lua";
      settings = {
        monitor =
          map (
            {
              name,
              resolution,
              position,
              scale,
            }: {
              inherit position scale;
              output = name;
              mode = resolution;
            }
          )
          cfg.monitors;

        env = [
          {
            _args = [
              "QT_SCREEN_SCALE_FACTORS"
              (lib.strings.concatStringsSep ";" (
                map ({
                  name,
                  scale,
                  ...
                }: "${name}=${toString scale}")
                cfg.monitors
              ))
            ];
          }
          # {
          #   _args = [
          #     "ELECTRON_OZONE_PLATFORM_HINT"
          #     "auto"
          #   ];
          # }
        ];

        config = {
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
            inactive_opacity = 0.95;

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
        };

        # Autostart event listener
        on = {
          _args = [
            "hyprland.start"
            (lib.generators.mkLuaInline ''
              function()
                hl.exec_cmd("waybar & hyprsunset & awww-daemon")
              end
            '')
          ];
        };

        bind =
          [
            # Shortcuts / Program Opening
            (mkBindExec "SUPER + RETURN" "alacritty")
            (mkBindExec "SUPER + SPACE" "killall wofi & wofi --show drun -GI")
            (mkBindExec "SUPER + B" "floorp")

            # Navigation
            (mkBind "SUPER + M" "hl.dsp.exit()")
            (mkBind "SUPER + F" "hl.dsp.window.float()")
            (mkBind "SUPER + SHIFT + F" "hl.dsp.window.fullscreen()")
            (mkBind "SUPER + J" ''hl.dsp.layout("togglesplit")'')
            (mkBind "SUPER + C" "hl.dsp.window.close()")

            # Mouse controls
            (mkBindFlags "SUPER + mouse:272" "hl.dsp.window.drag()" {mouse = true;})
            (mkBindFlags "SUPER + SHIFT + mouse:272" "hl.dsp.window.resize()" {mouse = true;})

            # Screen
            (mkBindExec "SUPER + SHIFT + S" "grimblast copy area")
            (mkBindExec "PRINT" "grimblast copy screen")

            (mkBindExecFlags "XF86MonBrightnessUp" "brightnessctl -e4 -n2 set 5%+" {repeating = true;})
            (mkBindExecFlags "XF86MonBrightnessDown" "brightnessctl -e4 -n2 set 5%-" {repeating = true;})

            # Blue light filter
            (mkBindExec "SUPER + N" "hyprctl hyprsunset temperature 1500")
            (mkBindExec "SUPER + D" "hyprctl hyprsunset identity")

            # Media controls
            (mkBindExec "XF86AudioPlay" "playerctl play-pause")
            (mkBindExecFlags "XF86AudioMute" "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" {repeating = true;})
            (mkBindExecFlags "XF86AudioMicMute" "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle" {repeating = true;})
            (mkBindExecFlags "XF86AudioRaiseVolume" "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+" {repeating = true;})
            (mkBindExecFlags "XF86AudioLowerVolume" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-" {repeating = true;})

            # Passthroughs
            # "CONTROL SHIFT, M, pass, class:vesktop"
            # "CONTROL SHIFT, D, pass, class:vesktop"
          ]
          ++ (
            lib.lists.flatten [
              # Workspaces
              # binds $mod + [shift +] {1..9} to [move to] workspace {1..9}
              (
                builtins.genList (
                  i: let
                    ws = i + 1;
                  in [
                    (mkBind "SUPER + code:1${toString i}" "hl.dsp.focus({ workspace = ${toString ws} })")
                    (mkBind "SUPER + SHIFT + code:1${toString i}" "hl.dsp.window.move({ workspace = ${toString ws} })")
                  ]
                )
                9
              )
              # Move focus with direction
              (
                map (direction: mkBind "SUPER + ${direction}" ''hl.dsp.focus({ direction = "${direction}" })'') ["left" "right" "up" "down"]
              )
            ]
          );
      };
    };

    services.hyprlauncher.enable = true;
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
