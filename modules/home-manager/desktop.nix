{
  pkgs,
  ...
}:

{
  # PDF viewer for LaTeX / VimTeX
  programs.zathura = {
    enable = true;
    options = {
      selection-clipboard = "clipboard";
    };
  };

  # Media player
  programs.mpv.enable = true;

  home.packages = with pkgs; [
    qbittorrent
  ];
}
