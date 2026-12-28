{
  config,
  lib,
  ...
}:

let
  cfg = config.my.opencode;
in
{
  options.my.opencode = {
    enable = lib.mkEnableOption "OpenCode AI coding agent with Gruvbox Dark theme";
  };

  config = lib.mkIf cfg.enable {
    # OpenCode terminal AI coding agent (Gruvbox Dark; run `/connect` -> OpenRouter)
    programs.opencode = {
      enable = true;
      cli = {
        theme = {
          name = "gruvbox";
          mode = config.my.gruvbox.mode;
        };
      };
      validateFiles = {
        cli = true;
      };
    };
  };
}
