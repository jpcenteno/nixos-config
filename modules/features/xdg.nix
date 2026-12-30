{
  flake.modules.homeManager.xdg = { pkgs, ... }: {
    xdg = {
      enable = true;
      mime.enable = true;
      mimeApps.enable = true;
    };

    home.packages = [ pkgs.xdg-utils ];
  };
}
