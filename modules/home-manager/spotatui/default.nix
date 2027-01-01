{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.spotatui;

  # Wayback Machine returns HTTP 429 to Nixpkgs' default curl User-Agent
  soloist = pkgs.soloist.overrideAttrs (old: {
    src = old.src.overrideAttrs (prev: {
      curlOptsList = (prev.curlOptsList or [ ]) ++ [
        "--user-agent"
        "Mozilla/5.0"
      ];
    });
  });

  spotatuiWithSoloist = pkgs.spotatui.overrideAttrs (old: {
    cargoBuildFeatures = (old.cargoBuildFeatures or [ ]) ++ [ "soloist" ];
    cargoCheckFeatures = (old.cargoCheckFeatures or [ ]) ++ [ "soloist" ];
  });

  spotatuiSeed = pkgs.writeText "spotatui-config.yml" ''
    behavior:
      enable_streaming: true
      playback_engine: soloist
      soloist_path: "/etc/profiles/per-user/${config.home.username}/bin/soloist"
      soloist_audio_quality: lossless
  '';
in
{
  options.my.spotatui = {
    enable = lib.mkEnableOption "Spotatui terminal Spotify client with Soloist engine";
  };

  config = lib.mkIf cfg.enable {
    programs.zsh.shellAliases = {
      sp = "spotatui";
    };

    # Seed a writable spotatui config pointed at our Nix-installed Soloist binary
    home.activation.seedSpotatuiConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -f "$HOME/.config/spotatui/config.yml" ]; then
        run install -Dm644 ${spotatuiSeed} "$HOME/.config/spotatui/config.yml"
      fi
    '';

    home.packages = [
      soloist
      spotatuiWithSoloist
    ];
  };
}
