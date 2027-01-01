{
  config,
  lib,
  ...
}:

let
  cfg = config.my.tmux;
  c = config.my.gruvbox.colors;
in
{
  options.my.tmux = {
    enable = lib.mkEnableOption "Tmux terminal multiplexer with Gruvbox Dark theme and Sixel passthrough";
  };

  config = lib.mkIf cfg.enable {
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
        # Truecolor & OSC-52 clipboard support for Foot + image passthrough for Yazi Sixel
        set -as terminal-features ",foot*:RGB,foot*:clipboard"
        set -g allow-passthrough on
        set -ga update-environment TERM
        set -ga update-environment TERM_PROGRAM

        # Keep window/pane numbering tidy & open splits/windows in current directory
        setw -g pane-base-index 1
        set -g renumber-windows on
        bind | split-window -h -c "#{pane_current_path}"
        bind - split-window -v -c "#{pane_current_path}"
        bind c new-window -c "#{pane_current_path}"

        # Vi copy-mode selection synced to Foot/Wayland clipboard via OSC-52 (also works inside `box` & SSH)
        set -s set-clipboard on
        bind -T copy-mode-vi v send-keys -X begin-selection
        bind -T copy-mode-vi y send-keys -X copy-selection-and-cancel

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
  };
}
