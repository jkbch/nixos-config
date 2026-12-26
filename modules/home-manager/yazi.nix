{
  pkgs,
  ...
}:

{
  # Yazi terminal file manager (cd-on-quit via `y`, Gruvbox Dark + plugins)
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y";
    initLua = ''
      require("git"):setup()
      require("full-border"):setup()
    '';
    plugins = {
      chmod = pkgs.yaziPlugins.chmod;
      full-border = pkgs.yaziPlugins.full-border;
      git = pkgs.yaziPlugins.git;
      smart-filter = pkgs.yaziPlugins.smart-filter;
      toggle-pane = pkgs.yaziPlugins.toggle-pane;
    };
    settings = {
      preview = {
        max_width = 2880;
        max_height = 1800;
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
        run = "shell --block -- $EDITOR %s";
        desc = "Open selected files in Neovim";
      }
      {
        on = [ "a" "d" ];
        run = "shell -- dragon-drop -x -i -T %h";
        desc = "Drag and drop file(s)";
      }
      {
        on = "'";
        run = "plugin smart-filter";
        desc = "Smart filter";
      }
      {
        on = [ "c" "m" ];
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
        cwd = { fg = "#8ec07c"; };
        hovered = { reversed = true; };
        preview_hovered = { underline = true; };
        find_keyword = { fg = "#fabd2f"; bold = true; italic = true; underline = true; };
        find_position = { fg = "#fe8019"; bg = "reset"; bold = true; italic = true; };
        marker_copied = { fg = "#b8bb26"; bg = "#b8bb26"; };
        marker_cut = { fg = "#fb4934"; bg = "#fb4934"; };
        marker_marked = { fg = "#83a598"; bg = "#83a598"; };
        marker_selected = { fg = "#fabd2f"; bg = "#fabd2f"; };
        count_copied = { fg = "#282828"; bg = "#b8bb26"; };
        count_cut = { fg = "#282828"; bg = "#fb4934"; };
        count_selected = { fg = "#282828"; bg = "#fabd2f"; };
        border_symbol = "│";
        border_style = { fg = "#665c54"; };
      };
      tabs = {
        active = { fg = "#282828"; bg = "#d79921"; bold = true; };
        inactive = { fg = "#a89984"; bg = "#3c3836"; };
      };
      mode = {
        normal_main = { fg = "#282828"; bg = "#a89984"; bold = true; };
        normal_alt = { fg = "#ebdbb2"; bg = "#504945"; };
        select_main = { fg = "#282828"; bg = "#fe8019"; bold = true; };
        select_alt = { fg = "#ebdbb2"; bg = "#504945"; };
        unset_main = { fg = "#282828"; bg = "#b8bb26"; bold = true; };
        unset_alt = { fg = "#ebdbb2"; bg = "#504945"; };
      };
      status = {
        overall = { fg = "#ebdbb2"; bg = "#3c3836"; };
        perm_type = { fg = "#83a598"; };
        perm_read = { fg = "#fabd2f"; };
        perm_write = { fg = "#fb4934"; };
        perm_exec = { fg = "#b8bb26"; };
        perm_sep = { fg = "#665c54"; };
      };
      input = {
        border = { fg = "#d79921"; };
        title = { fg = "#ebdbb2"; };
        value = { fg = "#ebdbb2"; };
        selected = { reversed = true; };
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
}
