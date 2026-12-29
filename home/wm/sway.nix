{ pkgs, config, lib, ... }:
let
  inherit (builtins) filter listToAttrs mapAttrs;
  inherit (lib) filterAttrs;
  inherit (lib.attrsets) hasAttrByPath;
  cfg = config.wm;
  mk-key = { key, windows, shift }:
    let
      w = if windows then "Mod4+" else "";
      s = if shift then "Shift+" else "";
    in "${w}${s}${key}";
  generate-bindings = { bindings, ... }: listToAttrs (map ({ key, kind, description, command, ... }: { 
    name = mk-key key; 
    value = if kind == "raw" then
      command
    else if kind == "mode" then
      ''mode "${description}"''
    else if command != null then
      ''exec "${command}", mode "default"''
    else
      throw "for key ${mk-key key} (${description}), command must not be null";
  }) (filter ({ enable-exec, ... }: enable-exec) bindings));
in {
  config = lib.mkIf (config.xserver == "wayland") {    
    wm.modes = {
      default = {
        help-only = true;
        col-size = 4;
        bindings = [
          {
            key = {
              windows = true;
              shift = true;
              key = "q";
            };
            description = "close window";
            command = "kill";
          }
          {
            key = {
              windows = true;
              key = "x";
            };
            description = "execute notification";
            command = "exec dunstctl context";
          }
          {
            key = {
              windows = true;
              key = "Return";
            };
            kind = "open";
            description = "Terminal";
            command = "alacritty";
          }
          {
            key = {
              windows = true;
              key = "space";
            };
            kind = "mode";
            description = "launch";
          }
          {
            key = {
              windows = true;
              key = "tab";
            };
            description = "switch to other workspace";
            command = "workspace back_and_forth";
          }
          {
            key = {
              windows = true;
              key = "<i>n</i>";
            };
            enable-exec = false;
            description = "switch to workspace <i>n</i>";
          }
          {
            key = {
              windows = true;
              key = "m";
            };
            kind = "mode";
            description = "move";
          }
          {
            key = {
              windows = true;
              key = "p";
            };
            kind = "mode";
            description = "power";
          }
          {
            key = {
              windows = true;
              shift = true;
              key = "n";
            };
            kind = "mode";
            description = "notification";
          }
          {
            key = {
              windows = true;
              key = "c";
            };
            kind = "mode";
            description = "connection";
          }
          {
            key = {
              windows = true;
              key = "w";
            };
            description = "switch to window";
            kind = "open";
            command = "rofi -show window";
          }
          {
            key = {
              windows = true;
              key = "n";
            };
            description = "close notification";
            command = "exec dunstctl close";
          }
        ];
      };
      browser = {
        bindings = [
          {
            key.key = "j";
            description = "jthulhu profile";
            kind = "open";
            command = "firefox";
          }
          {
            key.key = "m";
            description = "mala profile";
            kind = "open";
            command = "ff-mala";
          }
        ];
      };
      screenshot = {
        col-size = 2;
        bindings = [
          {
            key.key = "a";
            description = "choose area";
            kind = "open";
            command = "grimshot save area - | swappy -f -";
          }
          {
            key.key = "c";
            description = "select active window";
            kind = "open";
            command = "grimshot save active - | swappy -f -";
          }
          {
            key.key = "w";
            description = "choose window";
            kind = "open";
            command = "grimshot save window - | swappy -f -";
          }
          {
            key.key = "o";
            description = "select current monitor";
            kind = "open";
            command = "grimshot save output - | swappy -f -";
          }
        ];
      };
      launch = {
        col-size = 3;
        bindings = [
          {
            key.key = "t";
            kind = "open";
            description = "Torrent Browser";
            command = "trgui-ng";
          }
          {
            key.key = "b";
            kind = "open";
            description = "File Browser";
            command = "nautilus";
          }
          {
            key.key = "c";
            kind = "open";
            description = "Clementine";
            command = "clementine";
          }
          {
            key.key = "e";
            kind = "open";
            description = "Editor";
            command = "emacsclient -c";
          }
          {
            key.key = "f";
            kind = "mode";
            description = "browser";
          }
          {
            key = {
              shift = true;
              key = "f";
            };
            kind = "open";
            description = "Captive Browser";
            command = "captive-browser";
          }
          {
            key.key = "g";
            kind = "mode";
            description = "games";
          }
          {
            key.key = "k";
            kind = "open";
            description = "Anki";
            command = "anki";
          }
          {
            key = {
              shift = true;
              key = "k";
            };
            kind = "open";
            description = "Kodi";
            command = "kodi";
          }
          {
            key.key = "m";
            kind = "mode";
            description = "messaging";
          }
          {
            key.key = "s";
            kind = "open";
            description = "Sound Settings";
            command = "pavucontrol";
          }
          {
            key.key = "u";
            kind = "open";
            description = "Unison";
            command = "unison";
          }
          {
            key.key = "z";
            kind = "open";
            description = "PDF Viewer";
            command = "zathura";
          }
          {
            key.key = "Return";
            kind = "open";
            description = "Launcher";
            command = "rofi -show run";
          }
        ];
      };
      messaging = {
        col-size = 3;
        bindings = [
          {
            key.key = "d";
            kind = "open";
            description = "Discord";
            command = "vesktop";
          }
          {
            key.key = "e";
            kind = "mode";
            description = "element";
          }
          {
            key.key = "m";
            kind = "open";
            description = "Mattermost";
            command = "mattermost-desktop";
          }
          {
            key.key = "s";
            kind = "open";
            description = "Signal";
            command = "signal-desktop";
          }
          {
            key.key = "t";
            kind = "open";
            description = "Mail Client";
            command = "thunderbird";
          }
          {
            key.key = "u";
            kind = "open";
            description = "Mail Client";
            command = "tutanota-dekstop";
          }
          {
            key.key = "w";
            kind = "open";
            description = "Whatsapp";
            command = "karere";
          }
        ];
      };
      element = {
        col-size = 1;
        bindings = [
          {
            key.key = "e";
            description = "2monad";
            kind = "open";
            command = "element-desktop --profile 2monad --password-store=gnome-libsecret";
          }
          {
            key.key = "m";
            description = "matrix";
            kind = "open";
            command = "element-desktop --profile matrix --password-store=gnome-libsecret";
          }
        ];
      };
      games = {
        col-size = 2;
        bindings = [
          {
            key.key = "d";
            kind = "open";
            description = "Dwarf Fortress";
            command = "dfhack";
          }
          {
            key.key = "w";
            kind = "open";
            description = "Wesnoth";
            command = "wesnoth";
          }
          {
            key.key = "m";
            kind = "open";
            description = "Minecraft";
            command = "prismlauncher";
          }
          {
            key.key = "k";
            kind = "open";
            description = "Super Tux Kart";
            command = "supertuxkart";
          }
          {
            key.key = "s";
            kind = "open";
            description = "Steam";
            command = "steam";
          }
        ];
      };
      power = {
        col-size = 2;
        bindings = [
          {
            key.key = "e";
            description = "exit";
            command = "exit";
          }
          {
            key.key = "o";
            description = "poweroff";
            command = "exec poweroff";
          }
          {
            key.key = "r";
            description = "reboot";
            command = "exec reboot";
          }
          {
            key.key = "l";
            description = "lock screen";
            command = "mode default, exec loginctl lock-session";
          }
        ];
      };
      notification = {
        help-only = true;
        bindings = [
          {
            key.key = "d";
            description = "close first";
            command = "exec dunstctl close";
          }
          {
            key.key = "a";
            description = "close all";
            kind = "open";
            command = "dunstctl close-all";
          }
          {
            key.key = "i";
            description = "execute first";
            command = "exec dunstctl action 0, dunstctl close";
          }
        ];
      };
      connection = {
        bindings = [
          {
            key.key = "f";
            description = "turn wifi off";
            kind = "open";
            command = "wifi off";
          }
          {
            key.key = "n";
            description = "turn wifi on";
            kind = "open";
            command = "wifi on";
          }
          {
            key.key = "t";
            description = "toggle wifi";
            kind = "open";
            command = "wifi toggle";
          }
        ];
      };
      move = {
        help-only = true;
        bindings = [];
      };
    };

    wayland.windowManager.sway = {
      enable = true;
      wrapperFeatures.gtk = true;
      checkConfig = false;      # It fails to check the config due to custom layouts.
      config = {
        modifier = "Mod4";
        keybindings = 
          if hasAttrByPath [ "modes" "default" ] cfg then
            generate-bindings cfg.modes.default 
          else 
            { };
        modes = mapAttrs 
          (mode: mode-bindings: 
            generate-bindings mode-bindings // { escape = "mode \"default\""; })
          (filterAttrs (mode: _: mode != "default") cfg.modes);
        bars = [ ];
      };
      systemd.enable = true;
      extraConfig = let
        inherit (builtins) readFile replaceStrings concatStringsSep;
        baseConfig = readFile ./config;
        extraConfig = config.wm.extraConfig;
        f = replaceStrings ["@input-event@"] [config.wm.input-event];
      in concatStringsSep "\n" (map f [ baseConfig extraConfig ]);
    };
    
    home.packages = with pkgs; [
      wl-clipboard
      pango
    ];
  };
}
