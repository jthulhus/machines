{ config, pkgs, lib, ... }:
let
  inherit (pkgs) build-ff-addon;
  audio-only-for-youtube = build-ff-addon rec {
    pname = "audio-only-for-youtube";
    version = "0.2.0";
    addonId = "{04c0e786-13ad-428f-8106-697cf0dc9701}";
    url = "https://addons.mozilla.org/firefox/downloads/file/4495014/audio_only_for_youtube-${version}.xpi";
    sha256 = "sha256-2rQDilrmVnz7gyFzx8GjXr6JFkjqCjlYHVuNau3NEDk=";
    meta = with lib; {
      license = licenses.mpl20;
      mozPermissions = [
        "storage"
        "webRequest"
        "declarativeNetRequest"
        "*://*.youtube.com/*"
        "*://*.youtube.com/embed*"
      ];
    };
  };
  xkcd-explainer = build-ff-addon rec {
    pname = "xkcd-explainer";
    version = "1.1resigned1";
    addonId = "{eb72a218-9d4f-4ce0-8d6e-ad2204767c9b}";
    url = "https://addons.mozilla.org/firefox/downloads/file/4276373/xkcd_explainer-${version}.xpi";
    sha256 = "sha256-YtVKdxdyS64hbn/U+W4VSNAKjDcYfd3NcMQXvKPcMaA=";
    meta = with lib; {
      license = licenses.mit;
      mozPermissions = [
        "*://*.xkcd.com/*"
      ];
    };
  };
  core-addons = with pkgs.firefox-addons; [
    browserpass
    consent-o-matic
    decentraleyes
    privacy-badger
    ublock-origin
  ];
in {
  home.packages = [
    (pkgs.writeShellScriptBin "ff-mala" ''
      #!${pkgs.runtimeShell}
      export PASSWORD_STORE_DIR="$HOME/em/o/stefano.frabetti/passwords"
      exec firefox -P mala "$@"
    '')
  ];
  programs.firefox = {
    enable = true;
    nativeMessagingHosts = with pkgs; [
      browserpass
    ];
    configPath = "${config.xdg.configHome}/mozilla/firefox";
    languagePacks = [ "fr" "en-GB" "it" ];
    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      EnableTrackingProtection = {
        Value = true;
        Locked = true;
        Cryptomining = true;
        Fingerprinting = true;
      };
      DisablePocket = true;
      DontCheckDefaultBrowser = true;
      DisplayBookmarksToolbar = "always";
      Preferences =
        let
          lock = Value: {
            inherit Value;
            Status = "locked";
          };
        in {
          "extensions.pocket.enabled" = lock false;
          "browser.formfill.enable" = lock false;
          "browser.toolbars.bookmarks.visibility" = lock "always";
        };
    };
    profiles.jthulhu = {
      id = 0;
      isDefault = true;
      name = "jthulhu";
      settings = {
        "ui.systemUsesDarkTheme" = 1;
      };
      search = {
        force = true;
        privateDefault = "ddg";
      };
      path = "jthulhu";
      extensions.packages = with pkgs.firefox-addons; [
        audio-only-for-youtube
        unpaywall
        video-downloadhelper
        xkcd-explainer
        youtube-no-translation
      ] ++ core-addons;
    };
    profiles.mala = {
      id = 1;
      isDefault = false;
      name = "mala";
      settings = {
        "ui.systemUsesDarkTheme" = 1;
      };
      search = {
        force = true;
        privateDefault = "ddg";
      };
      path = "mala";
      extensions.packages = core-addons;
    };
  };
}
