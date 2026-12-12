{
  programs.beets = {
    enable = true;
    # package = pkgs.beets.override {
    #   pluginOverrides = {
    #     chroma.enable = true;
    #     lyrics.enable = true;
    #   };
    # };
    settings = {
      directory = "~/music";
      plugins = [ "chroma" "lyrics" "musicbrainz" ];
      asciify_paths = true;
      max_filename_length = 134;
      "import" = {
        write = true;
        move = true;
      };
      paths = {
        default = "%lower{$albumartist}/%lower{$album}%aunique{}/$track.%lower{$title}";
      };
      lyrics = {
        auto = true;
        sources = [ "lrclib" "musixmatch" "tekstowo" ];
        synced = true;
      };
    };
  };
}
