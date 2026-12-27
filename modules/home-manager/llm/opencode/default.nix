{
  config,
  lib,
  ...
}:

let
  cfg = config.cetti.llm.opencode;
in
{
  options.cetti.llm.opencode = {
    enable = lib.mkEnableOption "OpenCode AI coding agent with Gruvbox Dark theme";
  };

  config = lib.mkIf cfg.enable {
    # OpenCode terminal AI coding agent (Gruvbox Dark; run `/connect` -> OpenRouter)
    programs.opencode = {
      enable = true;
      cli = {
        theme = {
          name = "gruvbox";
          mode = "dark";
        };
      };
      validateFiles = {
        cli = true;
      };
    };
  };
}
