{
  config,
  lib,
  ...
}:

let
  cfg = config.my.starship;
  c = config.my.gruvbox.colors;
in
{
  options.my.starship = {
    enable = lib.mkEnableOption "Starship prompt (Pure preset styled with Gruvbox + Nix/box indicators)";
  };

  config = lib.mkIf cfg.enable {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        format = builtins.concatStringsSep "" [
          "$username"
          "$hostname"
          "$directory"
          "$git_branch"
          "$git_state"
          "$git_status"
          "$nix_shell"
          "\${env_var.BOX}"
          "$cmd_duration"
          "$line_break"
          "$python"
          "$character"
        ];

        directory = {
          style = c.brightBlue;
        };

        character = {
          success_symbol = "[❯](${c.brightPurple})";
          error_symbol = "[❯](${c.brightRed})";
          vimcmd_symbol = "[❮](${c.brightGreen})";
        };

        git_branch = {
          format = "[$branch]($style)";
          style = c.gray;
        };

        git_status = {
          format = "[[(*$conflicted$untracked$modified$staged$renamed$deleted)](${c.brightPurple}) ($ahead_behind$stashed)]($style)";
          style = c.brightAqua;
          conflicted = "​";
          untracked = "​";
          modified = "​";
          staged = "​";
          renamed = "​";
          deleted = "​";
          stashed = "≡";
        };

        git_state = {
          format = "\\([$state( $progress_current/$progress_total)]($style)\\) ";
          style = c.gray;
        };

        nix_shell = {
          format = "[$symbol]($style) ";
          symbol = "";
          style = c.brightAqua;
        };

        env_var.BOX = {
          format = "[\\[box\\]]($style) ";
          style = "${c.brightOrange} bold";
        };

        cmd_duration = {
          format = "[$duration]($style) ";
          style = c.brightYellow;
        };

        python = {
          format = "[$virtualenv]($style) ";
          style = c.gray;
          detect_extensions = [ ];
          detect_files = [ ];
        };
      };
    };
  };
}
