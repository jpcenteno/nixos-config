{
  flake.modules.homeManager.mpd =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      home.packages = [ pkgs.inori ];

      xdg.configFile."inori/config.toml".text = ''
        qwerty_keybindings = true # Vim keys
      '';
    };
}
