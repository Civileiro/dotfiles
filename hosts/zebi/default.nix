{ config, ... }:
{
  imports = [ (import ./hardware-configuration.nix) ];

  # Configure console keymap
  console.keyMap = "br-abnt2";

  system.stateVersion = "25.11";

  modules = {
    theme = {
      active = "catppuccin";
      catppuccin.flavour = "mocha";
    };
    shell = {
      zsh.enable = true;
      git = {
        enable = true;
        pubKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMMdaJFz+nREtfyKudk86bZ5u5PvYiv76fSmdRMPLz90 Civileiro@zebi";
      };
    };
    editors = {
      default = "nvim";
      nvim.enable = true;
    };
    dev = {
      xdg.enable = true;
      lsp.enable = true;

      rust.enable = true;
      python.enable = true;
      cc.enable = true;
      nix.enable = true;
      haskell.enable = true;
      js.enable = true;
      wgsl.enable = true;
    };
    services = {
      docker.enable = true;
      transmission = {
        enable = true;
        folder = "${config.user.home}/mass/torrents";
      };
      networkmanager.enable = true;
    };
    desktop = {
      plasma.enable = true;
      apps = {
        discord.enable = true;
        piper.enable = true;
        obs.enable = true;
        mangohud.enable = true;
        proton.enable = true;
      };
      browsers = {
        default = "firefox";
        firefox.enable = true;
      };
      gaming = {
        steam.enable = true;
      };
      media = {
        krita.enable = true;
        nomacs.enable = true;
        mpv.enable = true;
        libreoffice.enable = true;
        kate.enable = true;
        kdenlive.enable = true;
      };
      terminal = {
        default = "kitty";
        kitty = {
          enable = true;
          fontsize = 14;
        };
      };
    };
  };

}
