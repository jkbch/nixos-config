{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.yazi;
  c = config.my.gruvbox.colors;

  # Load (or unload) the current directory's allowed direnv devShell before opening $EDITOR,
  # falling back cleanly when .envrc is absent or not yet approved.
  editWithDirenv = pkgs.writeShellApplication {
    name = "yazi-edit";
    runtimeInputs = [ pkgs.direnv ];
    text = ''
      if env_sh="$(direnv export bash 2>/dev/null)"; then
        eval "$env_sh"
      fi
      exec "''${EDITOR:-nvim}" "$@"
    '';
  };
in
{
  options.my.yazi = {
    enable = lib.mkEnableOption "Yazi terminal file manager with Gruvbox theme and preview plugins";

    previewMaxWidth = lib.mkOption {
      type = lib.types.int;
      default = 1920;
      description = "Maximum image preview width in pixels.";
    };

    previewMaxHeight = lib.mkOption {
      type = lib.types.int;
      default = 1080;
      description = "Maximum image preview height in pixels.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Yazi terminal file manager (cd-on-quit via `y`, Gruvbox Dark + plugins)
    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";
      initLua = ''
        require("git"):setup()
        require("full-border"):setup()
        require("session"):setup {
          sync_yanked = true,
        }
      '';
      plugins = {
        chmod = pkgs.yaziPlugins.chmod;
        full-border = pkgs.yaziPlugins.full-border;
        git = pkgs.yaziPlugins.git;
        smart-filter = pkgs.yaziPlugins.smart-filter;
        toggle-pane = pkgs.yaziPlugins.toggle-pane;
      };
      settings = {
        opener.edit = [
          {
            run = "${editWithDirenv}/bin/yazi-edit %s";
            desc = "$EDITOR (with direnv)";
            block = true;
            for = "unix";
          }
        ];
        preview = {
          max_width = cfg.previewMaxWidth;
          max_height = cfg.previewMaxHeight;
        };
        plugin.prepend_fetchers = [
          {
            group = "git";
            url = "*";
            run = "git";
          }
          {
            group = "git";
            url = "*/";
            run = "git";
          }
        ];
      };
      keymap.mgr.prepend_keymap = [
        {
          on = "e";
          run = "shell --block -- ${editWithDirenv}/bin/yazi-edit %s";
          desc = "Open selected files in Neovim (with direnv)";
        }
        {
          on = [
            "a"
            "d"
          ];
          run = "shell -- dragon-drop -x -i -T %h";
          desc = "Drag and drop file(s)";
        }
        {
          on = "'";
          run = "plugin smart-filter";
          desc = "Smart filter";
        }
        {
          on = [
            "c"
            "m"
          ];
          run = "plugin chmod";
          desc = "Chmod selected files";
        }
        {
          on = "t";
          run = "plugin toggle-pane min-preview";
          desc = "Toggle preview pane";
        }
        {
          on = "T";
          run = "plugin toggle-pane max-preview";
          desc = "Maximize/restore preview pane";
        }
      ];
      theme = {
        mgr = {
          cwd = {
            fg = c.brightAqua;
          };
          hovered = {
            reversed = true;
          };
          preview_hovered = {
            underline = true;
          };
          find_keyword = {
            fg = c.brightYellow;
            bold = true;
            italic = true;
            underline = true;
          };
          find_position = {
            fg = c.brightOrange;
            bg = "reset";
            bold = true;
            italic = true;
          };
          marker_copied = {
            fg = c.brightGreen;
            bg = c.brightGreen;
          };
          marker_cut = {
            fg = c.brightRed;
            bg = c.brightRed;
          };
          marker_marked = {
            fg = c.brightBlue;
            bg = c.brightBlue;
          };
          marker_selected = {
            fg = c.brightYellow;
            bg = c.brightYellow;
          };
          count_copied = {
            fg = c.bg0;
            bg = c.brightGreen;
          };
          count_cut = {
            fg = c.bg0;
            bg = c.brightRed;
          };
          count_selected = {
            fg = c.bg0;
            bg = c.brightYellow;
          };
          border_symbol = "│";
          border_style = {
            fg = c.bg3;
          };
        };
        tabs = {
          active = {
            fg = c.bg0;
            bg = c.yellow;
            bold = true;
          };
          inactive = {
            fg = c.fg4;
            bg = c.bg1;
          };
        };
        mode = {
          normal_main = {
            fg = c.bg0;
            bg = c.fg4;
            bold = true;
          };
          normal_alt = {
            fg = c.fg1;
            bg = c.bg2;
          };
          select_main = {
            fg = c.bg0;
            bg = c.brightOrange;
            bold = true;
          };
          select_alt = {
            fg = c.fg1;
            bg = c.bg2;
          };
          unset_main = {
            fg = c.bg0;
            bg = c.brightGreen;
            bold = true;
          };
          unset_alt = {
            fg = c.fg1;
            bg = c.bg2;
          };
        };
        status = {
          overall = {
            fg = c.fg1;
            bg = c.bg1;
          };
          perm_type = {
            fg = c.brightBlue;
          };
          perm_read = {
            fg = c.brightYellow;
          };
          perm_write = {
            fg = c.brightRed;
          };
          perm_exec = {
            fg = c.brightGreen;
          };
          perm_sep = {
            fg = c.bg3;
          };
        };
        input = {
          border = {
            fg = c.yellow;
          };
          title = {
            fg = c.fg1;
          };
          value = {
            fg = c.fg1;
          };
          selected = {
            reversed = true;
          };
        };
      };
    };

    home.packages = with pkgs; [
      # Yazi preview dependencies & drag-and-drop
      _7zz-rar
      dragon-drop
      exiftool
      ffmpegthumbnailer
      imagemagick
      jq
      poppler-utils
    ];
  };
}
