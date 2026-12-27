let
  palette = import ./palette.nix;
  c = palette.colors;
  hex = palette.stripHash;
in
{
  # Foot (native Wayland terminal with sixel support for Yazi previews)
  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "${palette.fonts.mono}:size=11";
        pad = "6x6";
      };
      scrollback = {
        lines = 10000;
      };
      colors-dark = {
        background = hex c.bg0;
        foreground = hex c.fg1;
        selection-foreground = hex c.fg1;
        selection-background = hex c.bg2;
        regular0 = hex c.bg0;
        regular1 = hex c.red;
        regular2 = hex c.green;
        regular3 = hex c.yellow;
        regular4 = hex c.blue;
        regular5 = hex c.purple;
        regular6 = hex c.aqua;
        regular7 = hex c.fg4;
        bright0 = hex c.gray;
        bright1 = hex c.brightRed;
        bright2 = hex c.brightGreen;
        bright3 = hex c.brightYellow;
        bright4 = hex c.brightBlue;
        bright5 = hex c.brightPurple;
        bright6 = hex c.brightAqua;
        bright7 = hex c.fg1;
      };
      key-bindings = {
        # Also allow zoom on zi's physical '-' (%) and '=' (@) keys
        font-increase = "Control+plus Control+equal Control+at Control+KP_Add";
        font-decrease = "Control+minus Control+percent Control+KP_Subtract";
      };
    };
  };

  # Tmux terminal multiplexer (Gruvbox Dark, Vi keys, Foot truecolor + Yazi Sixel passthrough)
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 50000;
    mouse = true;
    keyMode = "vi";
    customPaneNavigationAndResize = true;
    clock24 = true;
    focusEvents = true;
    extraConfig = ''
      # Truecolor support for Foot & image passthrough for Yazi Sixel
      set -as terminal-features ",foot*:RGB"
      set -g allow-passthrough on
      set -ga update-environment TERM
      set -ga update-environment TERM_PROGRAM

      # Keep window numbering tidy & open splits/windows in current directory
      set -g renumber-windows on
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # Vi copy-mode selection + Wayland clipboard
      bind -T copy-mode-vi v send-keys -X begin-selection
      bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "wl-copy"

      # Gruvbox Dark status bar & pane borders
      set -g status-style "bg=${c.bg0},fg=${c.fg1}"
      set -g status-left-length 30
      set -g status-left "#[bg=${c.yellow},fg=${c.bg0},bold] #S #[bg=${c.bg0}] "
      set -g status-right "#[fg=${c.gray}]%H:%M "
      set -g window-status-format "#[fg=${c.gray}] #I:#W "
      set -g window-status-current-format "#[bg=${c.bg1},fg=${c.brightYellow},bold] #I:#W "
      set -g pane-border-style "fg=${c.bg2}"
      set -g pane-active-border-style "fg=${c.yellow}"
      set -g message-style "bg=${c.bg1},fg=${c.fg1}"
    '';
  };
}
