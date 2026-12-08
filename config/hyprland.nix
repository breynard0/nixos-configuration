{ lib, pkgs, ... }:
let
  lua = lib.generators.mkLuaInline;
  str = lib.generators.toLua { };

  exec = cmd: lua "hl.dsp.exec_cmd(${str cmd})";
  shell = cmd: exec "noctalia msg ${cmd}";

  bind = keys: action: {
    _args = [
      keys
      action
    ];
  };
  bindWith = opts: keys: action: {
    _args = [
      keys
      action
      opts
    ];
  };
  held = bindWith { repeating = true; };
  media = bindWith {
    locked = true;
    repeating = true;
  };

  directions = {
    H = "left";
    J = "down";
    K = "up";
    L = "right";
  };
  onDirections =
    mods: dispatcher: keys:
    lib.mapAttrsToList (
      key: direction: bind "${mods} + ${key}" (lua "${dispatcher}({ direction = ${str direction} })")
    ) keys;

  resize =
    x: y: lua "hl.dsp.window.resize({ x = ${toString x}, y = ${toString y}, relative = true })";
  resizeStep = 40;

  unmaximize = lua ''hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" })'';

  workspaces = lib.range 1 10;
  gap = 4;
  borderSize = 2;

  laptopPanel = {
    output = "eDP-1";
    mode = "1920x1200@60";
    position = "auto";
    scale = "1";
  };

  # From ~/.config/monitors.xml; matched on the EDID model name.
  displays = [
    {
      model = "LG ULTRAFINE";
      mode = "3840x2160@60";
      scale = "1.25";
      laptop_position = "3072x469";
      laptop_scale = "1.25";
    }
    {
      model = "XG27AQDMG";
      mode = "2560x1440@143.985";
      scale = "1";
      laptop_position = "2560x315";
      laptop_scale = "1.25";
    }
    {
      model = "FireTV";
      mirror = true;
    }
    {
      model = "DENON-AVR";
      mirror = true;
    }
  ];

  shellLayers = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";

  accent = "#3574f0";
  background = "#191a1c";
  foreground = "#bcbec4";
in
{
  programs.hyprland.enable = true;

  home-manager.users.breynard = {
    home.packages = [ pkgs.hyprpicker ];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      # The NixOS module installs Hyprland and its portal; a second portal set
      # in the user profile would hide GNOME's.
      package = null;
      portalPackage = null;

      settings = {
        monitor = [
          {
            output = "";
            mode = "preferred";
            position = "auto";
            scale = "auto";
          }
          laptopPanel
        ];

        config = {
          general = {
            layout = "dwindle";
            gaps_in = gap / 2;
            gaps_out = gap;
            border_size = borderSize;
            resize_on_border = true;
            col = {
              active_border = "rgba(3574f0ee)";
              inactive_border = "rgba(393b40aa)";
            };
          };

          dwindle = {
            preserve_split = true;
            smart_split = true;
          };

          decoration = {
            rounding = 10;
            rounding_power = 2;
            shadow = {
              enabled = true;
              range = 12;
              render_power = 3;
              color = "rgba(00000066)";
            };
            blur = {
              enabled = true;
              size = 3;
              passes = 2;
              vibrancy = 0.17;
            };
          };

          animations.enabled = true;

          gestures.workspace_swipe_invert = false;

          input = {
            kb_layout = "us";
            follow_mouse = 1;
            accel_profile = "flat";
            repeat_rate = 33;
            repeat_delay = 500;
            touchpad.natural_scroll = false;
          };

          binds.movefocus_cycles_groupfirst = true;

          misc = {
            disable_hyprland_logo = true;
            disable_splash_rendering = true;
            force_default_wallpaper = 0;
          };

          xwayland.force_zero_scaling = true;
        };

        # GNOME's flat profile is for mice only.
        device =
          map
            (name: {
              inherit name;
              accel_profile = "adaptive";
            })
            [
              "elan0676:00-04f3:3195-touchpad"
              "apple-inc.-magic-trackpad"
            ];

        curve = {
          _args = [
            "snappy"
            {
              type = "bezier";
              points = [
                [
                  0.23
                  1
                ]
                [
                  0.32
                  1
                ]
              ];
            }
          ];
        };

        animation = {
          leaf = "global";
          enabled = true;
          speed = 2;
          bezier = "snappy";
        };

        gesture = {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        };

        workspace_rule = map (n: {
          workspace = toString n;
          monitor = laptopPanel.output;
          persistent = true;
        }) workspaces;

        layer_rule = [
          {
            name = "noctalia-no-anim";
            match.namespace = shellLayers;
            no_anim = true;
          }
          {
            name = "noctalia-blur";
            match.namespace = shellLayers;
            ignore_alpha = 0.5;
            blur = true;
            blur_popups = true;
          }
        ];

        window_rule = [
          {
            name = "suppress-maximize-events";
            match.class = ".*";
            suppress_event = "maximize";
          }
          {
            name = "noctalia-settings";
            match.class = "dev.noctalia.Noctalia";
            float = true;
            size = "monitor_w*0.5625 monitor_h*0.85";
          }
        ];

        on = {
          _args = [
            "hyprland.start"
            (lua "function()\n  hl.exec_cmd(\"noctalia\")\nend")
          ];
        };

        bind = [
          (bind "SUPER + SHIFT + Q" (lua "hl.dsp.window.close()"))
          (bind "ALT + F4" (lua "hl.dsp.window.close()"))
          (bind "SUPER + Up" (lua ''hl.dsp.window.fullscreen({ mode = "maximized", action = "set" })''))
          (bind "SUPER + Down" unmaximize)
          (bind "ALT + F5" unmaximize)
          (bind "SUPER + Left" (lua ''hl.dsp.window.move({ direction = "left" })''))
          (bind "SUPER + Right" (lua ''hl.dsp.window.move({ direction = "right" })''))
          (bind "CTRL + ALT + Up" (lua ''hl.dsp.focus({ workspace = "r-1" })''))
          (bind "CTRL + ALT + Down" (lua ''hl.dsp.focus({ workspace = "r+1" })''))

          (bind "SUPER + Return" (exec "alacritty"))
          (bind "SUPER + F" (exec "helium"))
          (bind "SUPER + M" (exec "spotify"))
          (bind "SUPER + S" (exec "taut"))
          (bind "SUPER + C" (exec "equibop"))
          (bind "SUPER + SHIFT + R" (exec "systemctl --user kill -s SIGUSR1 replay-buffer.service"))

          (bind "SUPER + G" (lua ''hl.dsp.layout("togglesplit")''))
          (bind "SUPER + Z" (lua ''hl.dsp.layout("preselect r")''))
          (bind "SUPER + W" (lua ''hl.dsp.window.float({ action = "toggle" })''))
          (bind "SUPER + SHIFT + T" (lua "hl.dsp.group.toggle()"))
          (bind "SUPER + O" (
            lua ''hl.dsp.workspace.swap_monitors({ monitor1 = "current", monitor2 = "+1" })''
          ))

          (bind "SUPER + L" (shell "session lock"))
          (bindWith { release = true; } "SUPER + Super_L" (shell "panel-toggle launcher"))
          (bind "ALT + Tab" (shell "window-switcher hold"))
          (bind "ALT + SHIFT + Tab" (shell "window-switcher hold reverse"))
          (bind "SUPER + Tab" (shell "window-switcher hold"))
          (bind "SUPER + SHIFT + Tab" (shell "window-switcher hold reverse"))

          (bind "Print" (shell "screenshot-region"))
          (bind "SHIFT + Print" (shell "screenshot-fullscreen"))
          (bind "ALT + Print" (shell "screenshot-window"))
          (bind "SUPER + SHIFT + C" (exec "hyprpicker -a"))

          (held "CTRL + SUPER + O" (resize resizeStep 0))
          (held "CTRL + SUPER + Y" (resize resizeStep 0))
          (held "CTRL + SUPER + SHIFT + Y" (resize (-resizeStep) 0))
          (held "CTRL + SUPER + SHIFT + O" (resize (-resizeStep) 0))
          (held "CTRL + SUPER + I" (resize 0 resizeStep))
          (held "CTRL + SUPER + U" (resize 0 resizeStep))
          (held "CTRL + SUPER + SHIFT + U" (resize 0 (-resizeStep)))
          (held "CTRL + SUPER + SHIFT + I" (resize 0 (-resizeStep)))

          (media "XF86AudioRaiseVolume" (shell "volume-up"))
          (media "XF86AudioLowerVolume" (shell "volume-down"))
          (media "XF86AudioMute" (shell "volume-mute"))
          (media "XF86AudioMicMute" (shell "mic-mute"))
          (media "XF86MonBrightnessUp" (shell "brightness-up"))
          (media "XF86MonBrightnessDown" (shell "brightness-down"))
          (media "XF86AudioPlay" (shell "media toggle"))
          (media "XF86AudioPause" (shell "media toggle"))
          (media "XF86AudioNext" (shell "media next"))
          (media "XF86AudioPrev" (shell "media previous"))

          (bindWith { mouse = true; } "SUPER + mouse:272" (lua "hl.dsp.window.drag()"))
          (bindWith { mouse = true; } "SUPER + mouse:273" (lua "hl.dsp.window.resize()"))
        ]
        # Super+L locks, as in GNOME, so focus has no right-hand key.
        ++ onDirections "SUPER" "hl.dsp.focus" (removeAttrs directions [ "L" ])
        ++ onDirections "SUPER + SHIFT" "hl.dsp.window.move" directions
        ++ onDirections "CTRL + SUPER" "hl.dsp.window.swap" directions
        ++ lib.concatMap (
          n:
          let
            key = toString (lib.mod n 10);
          in
          [
            (bind "SUPER + ${key}" (
              lua "hl.dsp.focus({ workspace = ${toString n}, on_current_monitor = true })"
            ))
            (bind "SUPER + SHIFT + ${key}" (lua "hl.dsp.window.move({ workspace = ${toString n} })"))
          ]
        ) workspaces;
      };

      extraConfig = ''
        local displays = ${str displays}
        local laptop_panel = ${str laptopPanel}
        local gap = ${toString gap}
        local bordered = true

        -- Mirrors GNOME's per-dock layouts: the known external monitor becomes
        -- primary; workspace 2 starts on the laptop panel.
        local function arrange_monitors(removed)
          local primary = laptop_panel.output
          local panel = { output = laptop_panel.output, position = laptop_panel.position, scale = laptop_panel.scale }
          for _, monitor in ipairs(hl.get_monitors()) do
            local present = not (removed and monitor.name == removed.name)
            for _, display in ipairs(displays) do
              if present and monitor.description:find(display.model, 1, true) then
                if display.mirror then
                  hl.monitor({ output = monitor.name, mirror = laptop_panel.output })
                else
                  hl.monitor({ output = monitor.name, mode = display.mode, position = "0x0", scale = display.scale, mirror = "" })
                  primary = monitor.name
                  panel.position = display.laptop_position
                  panel.scale = display.laptop_scale
                end
              end
            end
          end
          hl.monitor(panel)
          for workspace = 1, ${toString (lib.last workspaces)} do
            local monitor = workspace == 2 and laptop_panel.output or primary
            hl.workspace_rule({ workspace = tostring(workspace), monitor = monitor, persistent = true })
          end
        end

        hl.on("hyprland.start", function() arrange_monitors() end)
        hl.on("config.reloaded", function() arrange_monitors() end)
        hl.on("monitor.added", function() arrange_monitors() end)
        hl.on("monitor.removed", arrange_monitors)

        local function change_gap(delta)
          gap = math.max(0, gap + delta)
          hl.config({ general = { gaps_in = math.floor(gap / 2), gaps_out = gap } })
        end

        hl.bind("CTRL + SUPER + minus", function() change_gap(-2) end, { repeating = true })
        hl.bind("CTRL + SUPER + equal", function() change_gap(2) end, { repeating = true })

        hl.bind("SUPER + X", function()
          bordered = not bordered
          hl.config({ general = { border_size = bordered and ${toString borderSize} or 0 } })
        end)

        hl.bind("SUPER + SHIFT + W", function()
          local workspace = hl.get_active_workspace()
          if not workspace then
            return
          end
          for _, window in ipairs(hl.get_workspace_windows(workspace)) do
            hl.dispatch(hl.dsp.window.float({ action = "toggle", window = window }))
          end
        end)
      '';
    };

    programs.noctalia = {
      enable = true;

      settings = {
        shell = {
          font_family = "Adwaita Sans";
          polkit_agent = true;
          setup_wizard_enabled = false;
          telemetry_enabled = false;
          panel.transparency_mode = "glass";
          animation.speed = 2;
        };

        theme = {
          mode = "dark";
          source = "custom";
          custom_palette = "IslandsDark";
        };

        wallpaper = {
          enabled = true;
          fill_mode = "crop";
          default.path = "${../resources/train_wallpaper.jpg}";
        };

        idle = {
          behavior_order = [
            "lock"
            "screen-off"
            "suspend"
          ];
          behavior = {
            lock = {
              timeout = 300;
              action = "lock";
            };
            screen-off = {
              timeout = 300;
              action = "screen_off";
            };
            # GNOME only suspends on battery.
            suspend = {
              timeout = 900;
              action = "command";
              command = "systemd-ac-power || noctalia msg session lock-and-suspend";
            };
          };
        };

        bar = {
          order = [ "main" ];
          main = {
            position = "top";
            thickness = 28;
            background_opacity = 0.6;
            compositor_blur = true;
            radius = 0;
            margin_ends = 0;
            margin_edge = 0;
            padding = 10;
            widget_spacing = 8;
            shadow = false;
            capsule = false;
            start = [ "workspaces" ];
            center = [ "clock" ];
            end = [
              "tray"
              "cpu"
              "ram"
              "temp"
              "notifications"
              "caffeine"
              "network"
              "bluetooth"
              "volume"
              "battery"
              "session"
            ];
          };
        };

        widget = {
          workspaces = {
            style = "regular";
            focused_color = "primary";
            occupied_color = "on_surface_variant";
            empty_color = "surface_container";
          };
          clock = {
            format = "{:%a %b %-d  %H:%M}";
            tooltip_format = "{:%A, %B %-d, %Y}";
          };
          cpu = {
            type = "sysmon";
            stat = "cpu_usage";
            visualization = "none";
          };
          ram = {
            type = "sysmon";
            stat = "ram_pct";
            visualization = "none";
          };
          temp = {
            type = "sysmon";
            stat = "cpu_temp";
            visualization = "none";
          };
        };
      };

      customPalettes.IslandsDark = {
        version = 2;
        dark = {
          primary = accent;
          on_primary = "#ffffff";
          secondary = "#548af7";
          on_secondary = "#ffffff";
          tertiary = "#c092fa";
          on_tertiary = background;
          error = "#f27481";
          on_error = background;
          surface = background;
          on_surface = foreground;
          surface_container = "#2b2d30";
          on_surface_variant = "#868a91";
          outline_variant = "#393b40";
          shadow = "#000000";
          hover = "#2e436e";
          on_hover = "#dfe1e5";
          terminal = {
            inherit background foreground;
            cursor = foreground;
            cursor_text = background;
            selection_bg = "#214283";
            selection_fg = foreground;
            normal = {
              black = "#000000";
              red = "#f27481";
              green = "#6bcc62";
              yellow = "#e0ce70";
              blue = "#5594fa";
              magenta = "#c092fa";
              cyan = "#47ccbd";
              white = "#ced0d6";
            };
            bright = {
              black = "#4e5157";
              red = "#ff6b7a";
              green = "#67ff59";
              yellow = "#ffec1a";
              blue = "#3399ff";
              magenta = "#d970ff";
              cyan = "#40ffe9";
              white = "#ffffff";
            };
          };
        };
      };
    };
  };
}
