{
  pkgs,
  ...
}:

let
  username = "jakob";

  # Enable simultaneous English + Danish spellcheck in Signal Desktop while keeping English UI
  signalDesktop = pkgs.symlinkJoin {
    name = "signal-desktop";
    paths = [ pkgs.signal-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/signal-desktop" \
        --set LANGUAGE "en_US.UTF-8:da_DK.UTF-8"
    '';
  };
in
{
  my = {
    box.enable = true;
    chromium.enable = true;
    fonts.enable = true;
    foot.enable = true;
    git = {
      enable = true;
      userName = "Jakob Cetti Hansen";
      userEmail = "jkbch@coga.io";
    };
    imv.enable = true;
    kobo.enable = true;
    librewolf.enable = true;
    luciole.enable = true;
    mpv.enable = true;
    neovim.enable = true;
    opencode.enable = true;
    spotatui.enable = true;
    starship.enable = true;
    terminalTools.enable = true;
    theme.enable = true;
    tmux.enable = true;
    umbriel = {
      enable = true;
      xwaylandPrimaryOutput = "Microstep MAG322CQRV DA4A019261268";
      outputsFile = ./outputs.toml;
    };
    webapps = {
      enable = true;
      apps = {
        discord = "https://discord.com/app";
        messenger = "https://www.messenger.com";
        linkedin = {
          name = "LinkedIn";
          url = "https://www.linkedin.com";
        };
        facebook = "https://www.facebook.com";
        whatsapp = {
          name = "WhatsApp";
          url = "https://web.whatsapp.com";
        };
      };
    };
    xdgMime.enable = true;
    yazi = {
      enable = true;
      previewMaxWidth = 2880;
      previewMaxHeight = 1800;
    };
    zathura.enable = true;
    zsh.enable = true;
  };

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.11";

    packages = with pkgs; [
      antigravity-cli
      python3
      qbittorrent
      signalDesktop
      uv
      wl-clipboard
    ];
  };

  programs.home-manager.enable = true;
}
