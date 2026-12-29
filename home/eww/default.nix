{ lib, pkgs, config, ... }:
let
  inherit (builtins) filter genList length readFile;
  inherit (lib.attrsets) mapAttrsToList;
  inherit (lib.lists) sublist;
  inherit (lib.strings) toSentenceCase concatMapStringsSep;
  inherit (config.wayland.windowManager.sway.config) modifier;
  inherit (pkgs) writeShellScriptBin;
  eww = config.programs.eww.package;
  sway = config.wayland.windowManager.sway.package;
  chunks = n: l: genList (i: sublist (i * n) n l) ((length l + n - 1) / n);
  repr-key = { key, windows, shift }:
    let
      repr-windows = if windows then "⌘-" else "";
      repr-shift = if shift then "S-" else "";
      repr-key = 
        if key == "Return" then
          "⏎"
        else if key == "tab" then
          "⇥"
        else if key == "left" then
          "←"
        else if key == "right" then
          "→"
        else if key == "up" then
          "↑"
        else if key == "down" then
          "↓"
        else if key == "space" then
          "␣"
        else 
          key;
    in "${repr-windows}${repr-shift}${repr-key}";
  mk-binding = { key, kind, description, ... }:
    if kind == "raw" then
      ''{"key": "${repr-key key}", "description": [{"text": "${description}"}]}''
    else if kind == "mode" then
      ''{"key": "${repr-key key}", "description": [{"text": "+", "class": "which-mode-pre"},{"text":"${description}", "class": "which-mode"}]}''
    else
      ''{"key": "${repr-key key}", "description": [{"text": "open", "class": "which-app-pre"}, {"text": " "}, {"text": "${description}", "class": "which-app"}]}'';
  mk-case = { help-only, mode, bindings, col-size }:
    let
      bdgs = chunks col-size (filter ({ enable-which, ...}: enable-which) bindings);
      handle-chunk = chunk: ''[${concatMapStringsSep ", " mk-binding chunk}]'';
      open-command = ''
        open "${toSentenceCase mode}" "$(${pkgs.uutils-coreutils-noprefix}/bin/cat <<EOF
        [${concatMapStringsSep ", " handle-chunk bdgs}]
        EOF
        )"
      '';
    in if help-only then ''
        "${mode}")
            if [ "$(${eww}/bin/eww get which--show-help)" = true ]; then
                ${open-command}
            else
                close
            fi
            ;;
    '' else ''
        "${mode}")
            ${open-command}
            ;;
    '';
  toggle-help = writeShellScriptBin "toggle-help" ''
    if [ "$(${eww}/bin/eww get which--show-help)" = true ]; then
      ${eww}/bin/eww update which--show-help=false
    else
      ${eww}/bin/eww update which--show-help=true
    fi
    # Notify the which-key service that it might need to refresh the pop-up.
    ${pkgs.systemd}/bin/systemctl --user kill --signal=SIGUSR1 which-key
  '';
  which-key-script =
    writeShellScriptBin "which-key" ''
      STATE=""
      function close() {
          # Doing `eww close which-popup` has the same effect, but if we try to close a
          # window which is not open, then `eww` complains in the logs, resulting in
          # noisy clubbering.
          if ${eww}/bin/eww active-windows | ${pkgs.ripgrep}/bin/rg --quiet which-popup; then
              # eww spuriously outputs blank lines, clubbering the logs.
              ${eww}/bin/eww close which-popup >/dev/null
          fi
      }

      function screen() {
          ${sway}/bin/swaymsg -t get_workspaces | ${pkgs.jq}/bin/jq -r '.[] | select(.focused == true) | .output'
      }

      function open() {
          ${eww}/bin/eww open which-popup \
              --arg title="$1" \
              --arg contents="$2" \
              --screen "$(screen)"
      }
 
      function show_popup() {
          case "$1" in
              ${concatMapStringsSep "\n" mk-case (mapAttrsToList (mode: args: args // { inherit mode; }) config.wm.modes)}
              * )
                  close
                  ;;
          esac
      }

      function maybe_refresh() {
          local binding_mode="$(get_binding_mode)"
          local show_help="$(${eww}/bin/eww get which--show-help)"
          local screen="$(screen)"
          local new_state="$show_help:$binding_mode:$screen"
          if [ "$new_state" != "$STATE" ]; then
              STATE="$new_state"
              show_popup "$binding_mode"
          fi
      }

      function get_binding_mode() {
           ${sway}/bin/swaymsg -t get_binding_state --raw | \
              ${pkgs.jq}/bin/jq -r '.name'
      }

      function usr1_hook() {
          maybe_refresh
      }

      trap usr1_hook USR1

      while true; do
          maybe_refresh
          ${sway}/bin/swaymsg -t subscribe '["binding"]' >/dev/null 2>&1
      done
   '';
in {
  programs.eww = {
    enable = true;
    yuckConfig = readFile ./eww.d/which.yuck;
    scssConfig = readFile ./eww.d/eww.scss;
  };

  systemd.user.services = {
    eww = {
      Unit = {
        Description = "Widget service.";
        Documentation = "https://elkowar.github.io/eww";
        PartOf = "sway-session.target";
      };
      Service = {
        Type = "exec";
        ExecStart = "${config.programs.eww.package}/bin/eww daemon --no-daemonize";
        ExecReload = "${config.programs.eww.package}/bin/eww reload";
        Restart = "on-failure";
      };
      Install = {
        WantedBy = [ "sway-session.target" ];
      };
    };
    which-key = {
      Unit = {
        After = "eww.service";
        PartOf = "sway-session.target";
      };
      Service = {
        Type = "exec";
        ExecStart = "${which-key-script}/bin/which-key";
        Restart = "on-failure";
      };
      Install = {
        WantedBy = [ "sway-session.target" ];
      };
    };
  };

  wayland.windowManager.sway.config = {
    keybindings = {
      "${modifier}+Shift+h" = "exec ${toggle-help}/bin/toggle-help, mode default";
    };
  };

  services.playerctld.enable = true;
  home.packages = with pkgs; [
    playerctl
    inotify-tools
  ];
}
