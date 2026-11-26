{
  flake.modules.homeManager.mpd =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    lib.mkMerge [
      {
        services.mpd = {
          enable = true;

          # Linux only. (Depends on Systemd)
          network.startWhenNeeded = pkgs.stdenv.hostPlatform.isLinux;

          extraConfig = ''
            auto_update "yes"
          '';
        };
      }

      # Disable networking.
      # Use these commands to verify that networking is disabled:
      #
      # ```
      # # Get MPD's PID
      # $ systemctl show --user --property MainPID --value mpd.service
      # <PID>
      #
      # # List network connections and sockets (Should be empty)
      # $ lsof -i -P -n -a -p <PID>
      #
      # # List unix domain sockets
      # $ lsof -U -a -p <PID>
      # ```
      {
        services.mpd = {

          # No, i'm not exposing MPD to the outside world here.
          #
          # When set to `all`, Home Manager (v26.05 at least) will skip writing
          # the line:
          #
          # ```mpd.conf
          # bind_to_address "all"
          # ```
          #
          # to the `mpd.conf`, because that is the default behavior. This
          # means that MPD will listen for both internet and Unix domain socket
          # connections.
          network.listenAddress = "all";

          # Then, to disable network protocol communications, we need to explicitly
          # bind the socket path:
          extraConfig = ''
            # Will disable networking provided this is the only
            # `bind_to_address` line.
            bind_to_address "$XDG_RUNTIME_DIR/mpd/socket"
          '';

        };

        # We also need to patch the `mpd.socket` file Home Manager creates to
        # prevent it from waking up the sevice on requests to port `6600`.
        #
        # The `mkIf` is in place to prevent creating an incomplete `.socket` file.
        systemd.user.sockets.mpd = lib.mkIf config.services.mpd.network.startWhenNeeded {
          Socket.ListenStream = lib.mkForce [ "%t/mpd/socket" ];
        };
      }
    ];
}
