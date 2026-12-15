{ secrets, pkgs, config, ... }: {
  home.packages = with pkgs; [
    attic-client
  ];
  xdg.configFile."attic/config.toml".source = config.lib.file.mkOutOfStoreSymlink "${secrets.attic-config.path}";
}
