{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.box;
  user = config.home.username;
  homeDir = config.home.homeDirectory;
  stateDir = "${homeDir}/.local/state/box";

  box = pkgs.writeShellApplication {
    name = "box";
    runtimeInputs = with pkgs; [
      bubblewrap
      coreutils
    ];
    inheritPath = false;
    text = ''
      BOX_USER=${lib.escapeShellArg user}
      BOX_HOME=${lib.escapeShellArg homeDir}
      BOX_STATE_DIR=${lib.escapeShellArg stateDir}
      BOX_SH=${lib.escapeShellArg "${pkgs.bash}/bin/sh"}
      BOX_ENV=${lib.escapeShellArg "${pkgs.coreutils}/bin/env"}
      BOX_CA_BUNDLE=${lib.escapeShellArg "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"}
    ''
    + builtins.readFile ./box.sh;
  };
in
{
  options.my.box = {
    enable = lib.mkEnableOption "Bubblewrap sandbox CLI (`box`)";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      box
    ];
  };
}
