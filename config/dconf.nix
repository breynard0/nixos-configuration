{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  custom = import ../pkgs { inherit pkgs inputs; };
in
{
  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/interface".color-scheme = "prefer-dark";
      "org/gnome/shell" = {
        enabled-extensions = [
          pkgs.gnomeExtensions.blur-my-shell.extensionUuid
          pkgs.gnomeExtensions.appindicator.extensionUuid
          pkgs.gnomeExtensions.pop-shell.extensionUuid
          pkgs.gnomeExtensions.all-in-one-clipboard.extensionUuid
          pkgs.gnomeExtensions.color-picker.extensionUuid
          pkgs.gnomeExtensions.battery-time-percentage-compact.extensionUuid
          pkgs.gnomeExtensions.vitals.extensionUuid
          pkgs.gnomeExtensions.spotify-controls.extensionUuid
          pkgs.gnomeExtensions.user-themes.extensionUuid
          pkgs.gnomeExtensions.brightness-control-using-ddcutil.extensionUuid
          pkgs.gnomeExtensions.caffeine.extensionUuid
          pkgs.gnomeExtensions.quick-settings-audio-devices-hider.extensionUuid
          pkgs.gnomeExtensions.audio-switch-shortcuts.extensionUuid
          pkgs.gnomeExtensions.activate-window-by-title.extensionUuid
          pkgs.gnomeExtensions.window-calls.extensionUuid
          custom.dinosaur-lockscreen.extensionUuid
        ];
      };
      "org/gnome/shell" = {
        disable-extension-version-validation = true;
      };
      "org/gnome/shell/keybindings" = {
        open-new-window-application-1 = [ ];
        open-new-window-application-2 = [ ];
        open-new-window-application-3 = [ ];
        open-new-window-application-4 = [ ];
        open-new-window-application-5 = [ ];
        open-new-window-application-6 = [ ];
        open-new-window-application-7 = [ ];
        open-new-window-application-8 = [ ];
        open-new-window-application-9 = [ ];
        switch-to-application-1 = [ ];
        switch-to-application-2 = [ ];
        switch-to-application-3 = [ ];
        switch-to-application-4 = [ ];
        switch-to-application-5 = [ ];
        switch-to-application-6 = [ ];
        switch-to-application-7 = [ ];
        switch-to-application-8 = [ ];
        switch-to-application-9 = [ ];
        toggle-message-tray = [ "<Super>v" ];
        # <Super>s launches taut.
        toggle-quick-settings = [ ];
      };
      # <Super>period belongs to all-in-one-clipboard's emoji tab.
      "desktop/ibus/panel/emoji".hotkey = lib.hm.gvariant.mkEmptyArray lib.hm.gvariant.type.string;
      "org/gnome/shell/extensions/all-in-one-clipboard".shortcut-open-clipboard = [ "<Super><Shift>v" ];
      "org/gnome/shell/extensions/vitals".position-in-panel = 0;
      "org/gnome/shell/extensions/audio-switch-shortcuts".cycle-output-hotkey = [ "<Super><Shift>a" ];
      "org/gnome/shell/extensions/quicksettings-audio-devices-hider".excluded-output-names = [
        "HDMI / DisplayPort 1 Output – Core Ultra 200V Series Processors HD Audio"
        "HDMI / DisplayPort 2 Output – Core Ultra 200V Series Processors HD Audio"
        "HDMI / DisplayPort 3 Output – Core Ultra 200V Series Processors HD Audio"
      ];
      "org/gnome/desktop/search-providers".disabled = [
        "org.gnome.Boxes.desktop"
        "org.gnome.Epiphany.desktop"
        "org.gnome.Characters.desktop"
      ];
      "org/gnome/desktop/interface".enable-hot-corners = false;
      "org/gnome/desktop/peripherals/mouse".accel-profile = "flat";
      "org/gnome/mutter/keybindings" = {
        switch-monitor = [ "XF86Display" ];
      };
      # Let Pop Shell place large new windows instead of Mutter maximizing them.
      "org/gnome/mutter" = {
        auto-maximize = false;
        experimental-features = [ ];
        dynamic-workspaces = false;
        edge-tiling = false;
        workspaces-only-on-primary = false;
      };
      "org/gnome/desktop/wm/keybindings" = {
        close = [ "<Super><Shift>q" ];
        # <Super>h is Pop Shell's focus-left.
        minimize = [ ];
        move-to-workspace-1 = [ "<Super><Shift>1" ];
        move-to-workspace-2 = [ "<Super><Shift>2" ];
        move-to-workspace-3 = [ "<Super><Shift>3" ];
        move-to-workspace-4 = [ "<Super><Shift>4" ];
        move-to-workspace-5 = [ "<Super><Shift>5" ];
        move-to-workspace-6 = [ "<Super><Shift>6" ];
        move-to-workspace-7 = [ "<Super><Shift>7" ];
        move-to-workspace-8 = [ "<Super><Shift>8" ];
        move-to-workspace-9 = [ "<Super><Shift>9" ];
        move-to-workspace-10 = [ "<Super><Shift>0" ];
        switch-to-workspace-1 = [ "<Super>1" ];
        switch-to-workspace-2 = [ "<Super>2" ];
        switch-to-workspace-3 = [ "<Super>3" ];
        switch-to-workspace-4 = [ "<Super>4" ];
        switch-to-workspace-5 = [ "<Super>5" ];
        switch-to-workspace-6 = [ "<Super>6" ];
        switch-to-workspace-7 = [ "<Super>7" ];
        switch-to-workspace-8 = [ "<Super>8" ];
        switch-to-workspace-9 = [ "<Super>9" ];
        switch-to-workspace-10 = [ "<Super>0" ];
      };
      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom3/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom4/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom5/"
        ];
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom5" = {
        name = "save replay";
        command = "systemctl --user kill -s SIGUSR1 replay-buffer.service";
        binding = "<Super><Shift>r";
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        name = "alacritty";
        command = "alacritty";
        binding = "<Super>Return";
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
        name = "helium";
        command = "helium";
        binding = "<Super>f";
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2" = {
        name = "spotify";
        command = "spotify";
        binding = "<Super>m";
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom3" = {
        name = "taut";
        command = "taut";
        binding = "<Super>s";
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom4" = {
        name = "equibop";
        command = "equibop";
        binding = "<Super>c";
      };
      "org/gnome/desktop/wm/preferences" = {
        num-workspaces = 10;
        focus-mode = "sloppy";
      };
      "org/gnome/shell/extensions/blur-my-shell/applications" = {
        blur = true;
      };
      # Blur my Shell 78 switched the default from transparent to automatic.
      "org/gnome/shell/extensions/blur-my-shell/panel".style-panel = 0;
      "org/gnome/shell" = {
        always-show-log-out = true;
      };
      "org/gnome/shell/extensions/pop-shell" = {
        tile-by-default = true;
        stacking-with-mouse = false;
        active-hint = true;
        hint-color-rgba = "rgba(53, 132, 228, 1)";
        gap-inner = lib.hm.gvariant.mkUint32 4;
        gap-outer = lib.hm.gvariant.mkUint32 4;

        focus-left = [ "<Super>h" ];
        focus-down = [ "<Super>j" ];
        focus-up = [ "<Super>k" ];
        # <Super>l locks the screen.
        focus-right = [ ];
        tile-move-left-global = [ "<Shift><Super>h" ];
        tile-move-down-global = [ "<Shift><Super>j" ];
        tile-move-up-global = [ "<Shift><Super>k" ];
        tile-move-right-global = [ "<Shift><Super>l" ];
        tile-orientation = [ "<Super>g" ];
        toggle-tiling = [ "<Super>w" ];
        toggle-floating = [ "<Shift><Super>c" ];
        # <Super>Return launches alacritty.
        tile-enter = [ "<Super>r" ];
        toggle-stacking-global = [ ];
        # Needs pop-launcher, which is not installed.
        activate-launcher = [ ];
        # GNOME's own <Super><Shift>arrow bindings keep these.
        pop-monitor-left = [ ];
        pop-monitor-right = [ ];
        pop-monitor-up = [ ];
        pop-monitor-down = [ ];
        pop-workspace-up = [ ];
        pop-workspace-down = [ ];
      };
      "org/gnome/desktop/background" = {
        picture-uri = "file://${../resources/train_wallpaper.jpg}";
        picture-uri-dark = "file://${../resources/train_wallpaper.jpg}";
        picture-options = "zoom";
      };
      "org/gnome/desktop/screensaver" = {
        picture-uri = "file://${../resources/train_wallpaper.jpg}";
        picture-options = "zoom";
      };
    };
  };

  # Shrink and clear titlebars
  home.file.".config/gtk-3.0/gtk.css".text = ''
    window.ssd headerbar.titlebar {
      padding-top: 4px;
      padding-bottom: 4px;
      min-height: 0;
    }
    window.ssd headerbar.titlebar button.titlebutton {
        padding: 0px;
        min-height: 0;
        min-width: 0;
    }
  '';
  dconf.settings."org/gnome/desktop/wm/preferences" = {
    button-layout = "appmenu:";
  };
}
