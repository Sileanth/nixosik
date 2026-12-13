{
  lib,
  config,
  inputs,
  pkgs,
  ...
}:
let
  cfg = config.mc.umbriel;
in
{
  imports = [
    inputs.umbriel.nixosModules.default
  ];

  options = {
    mc.umbriel = {
      enable = lib.mkEnableOption "enable umbriel";
      extraSettings = lib.mkOption {
        type = lib.types.attrs;
        default = { };
        description = "Extra Umbriel TOML settings merged into ~/.config/umbriel/config.toml.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    programs.umbriel.enable = true;

    environment.sessionVariables.NIXOS_OZONE_WL = lib.mkDefault "1";

    environment.systemPackages = with pkgs; [
      wl-clipboard
      wl-clip-persist
      cliphist
      grim
      slurp
      brightnessctl
      playerctl
    ];

    home-manager.users.sileanth = {
      imports = [
        inputs.umbriel.homeModules.default
      ];

      programs.umbriel = {
        enable = true;
        settings = lib.recursiveUpdate {
          general = {
            autostart = [
              "wl-paste --type text --watch cliphist store"
              "wl-paste --type image --watch cliphist store"
            ]
            ++ lib.optional config.mc.noctalia.enable "noctalia";
          };

          input = {
            layout = "pl";
            variant = "";
            numlock_toggle = true;
            repeat_rate = 35;
            repeat_delay = 300;
          };

          layout = {
            mode = "scrolling";
            extent_presets = [
              0.333
              0.5
              0.667
            ];
            client_maximize = "column";
          };

          appearance = {
            prefer_no_csd = true;
            border_width = 2;
            corner_radius = 10;
            blur = {
              enabled = true;
              optimized = true;
              passes = 2;
              radius = 3;
            };
          };

          keybinds = {
            # Applications & Noctalia
            "Mod+Return" = {
              action = "spawn kitty";
              repeat = false;
            };
            "Mod+Q" = {
              action = "spawn kitty";
              repeat = false;
            };
            "Mod+E" = {
              action = "spawn dolphin";
              repeat = false;
            };
            "Mod+B" = {
              action = "spawn firefox";
              repeat = false;
            };
            "Mod+Space" = {
              action = "spawn noctalia msg panel-toggle launcher";
              repeat = false;
            };
            "Mod+N" = {
              action = "spawn noctalia msg panel-toggle control-center";
              repeat = false;
            };

            # Session & Window Management
            "Mod+C" = {
              action = "window-close";
              repeat = false;
            };
            "Mod+Shift+Q" = {
              action = "window-close";
              repeat = false;
            };
            "Mod+M" = {
              action = "session-quit";
              repeat = false;
            };
            "Mod+Escape" = {
              action = "session-quit";
              repeat = false;
            };
            "Mod+F" = {
              action = "window-toggle-floating";
              repeat = false;
            };
            "Mod+Shift+V" = {
              action = "window-focus-switch-floating";
              repeat = false;
            };
            "Mod+A" = {
              action = "window-toggle-fullscreen";
              repeat = false;
            };
            "Mod+Shift+F" = {
              action = "window-toggle-maximize";
              repeat = false;
            };
            "Mod+O" = {
              action = "overview-toggle";
              repeat = false;
            };
            "Mod+Tab" = {
              action = "window-focus-last";
              repeat = false;
            };

            # Focus Navigation (Arrows + Vim keys)
            "Mod+Left" = "window-focus-or-output-left";
            "Mod+Right" = "window-focus-or-output-right";
            "Mod+Up" = "window-focus-or-output-up";
            "Mod+Down" = "window-focus-or-output-down";
            "Mod+H" = "window-focus-or-output-left";
            "Mod+L" = "window-focus-or-output-right";
            "Mod+K" = "window-focus-or-output-up";
            "Mod+J" = "window-focus-or-output-down";

            # Column Movement & Sizing
            "Mod+Shift+Left" = "column-move-left";
            "Mod+Shift+Right" = "column-move-right";
            "Mod+Shift+H" = "column-move-left";
            "Mod+Shift+L" = "column-move-right";
            "Mod+Home" = "column-focus-first";
            "Mod+End" = "column-focus-last";
            "Mod+Shift+C" = "column-center";
            "Mod+R" = "window-cycle-primary-extent";
            "Mod+Shift+R" = "window-cycle-primary-extent-back";
            "Mod+Minus" = "window-modify-primary-extent -0.1";
            "Mod+Equal" = "window-modify-primary-extent +0.1";

            # Workspaces
            "Mod+1" = "workspace-switch --index 1";
            "Mod+2" = "workspace-switch --index 2";
            "Mod+3" = "workspace-switch --index 3";
            "Mod+4" = "workspace-switch --index 4";
            "Mod+5" = "workspace-switch --index 5";
            "Mod+6" = "workspace-switch --index 6";
            "Mod+7" = "workspace-switch --index 7";
            "Mod+8" = "workspace-switch --index 8";
            "Mod+9" = "workspace-switch --index 9";
            "Mod+Shift+1" = "window-move-to-workspace --index 1";
            "Mod+Shift+2" = "window-move-to-workspace --index 2";
            "Mod+Shift+3" = "window-move-to-workspace --index 3";
            "Mod+Shift+4" = "window-move-to-workspace --index 4";
            "Mod+Shift+5" = "window-move-to-workspace --index 5";
            "Mod+Shift+6" = "window-move-to-workspace --index 6";
            "Mod+Shift+7" = "window-move-to-workspace --index 7";
            "Mod+Shift+8" = "window-move-to-workspace --index 8";
            "Mod+Shift+9" = "window-move-to-workspace --index 9";
            "Mod+Page_Down" = "workspace-next";
            "Mod+Page_Up" = "workspace-previous";

            # Volume, Brightness & Media
            "XF86AudioRaiseVolume" = {
              action = "spawn wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
              allow_when_locked = true;
            };
            "XF86AudioLowerVolume" = {
              action = "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
              allow_when_locked = true;
            };
            "XF86AudioMute" = {
              action = "spawn wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
              allow_when_locked = true;
              repeat = false;
            };
            "XF86AudioMicMute" = {
              action = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
              allow_when_locked = true;
              repeat = false;
            };
            "XF86MonBrightnessUp" = {
              action = "spawn brightnessctl -e4 -n2 set 5%+";
              allow_when_locked = true;
            };
            "XF86MonBrightnessDown" = {
              action = "spawn brightnessctl -e4 -n2 set 5%-";
              allow_when_locked = true;
            };
            "XF86AudioPlay" = {
              action = "spawn playerctl play-pause";
              allow_when_locked = true;
              repeat = false;
            };
            "XF86AudioNext" = {
              action = "spawn playerctl next";
              allow_when_locked = true;
              repeat = false;
            };
            "XF86AudioPrev" = {
              action = "spawn playerctl previous";
              allow_when_locked = true;
              repeat = false;
            };
          };
        } cfg.extraSettings;
      };
    };
  };
}
