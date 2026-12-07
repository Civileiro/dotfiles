{
  inputs,
  self,
  config,
  lib,
  pkgs,
  ...
}:
let
  base = "/etc/nixpkgs/channels";
  nixpkgsPath = "${base}/nixpkgs";
in
{
  user = {
    description = "default user";
    isNormalUser = true;
    home = "/home/${config.username}";
    extraGroups = [ "wheel" ];
    uid = 1000;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    users.${config.username} = {
      home = {
        username = config.username;
        homeDirectory = config.home.path;
        # Necessary for home-manager to work with flakes, otherwise it will
        # look for a nixpkgs channel.
        stateVersion = config.system.stateVersion;
      };
      imports = config.hmModules;
    };
  };

  environment = {
    systemPackages =
      with pkgs;
      lib.flatten [
        (lib.optional (!config.modules.editors.nvim.enable) neovim)
        wget
        git
        unzip
        file
      ];
  };

  env = {
    DOTFILES = config.dotfiles.dir;
    DOTFILES_BIN = config.dotfiles.binDir;
    # must already begin with pre-existing PATH. Also, can't use binDir here,
    # because it contains a nix store path.
    PATH = [
      "$DOTFILES_BIN"
      "$XDG_BIN_HOME"
      "$PATH"
    ];
  };

  boot = {
    kernelPackages = pkgs.linuxPackages;
    loader = {
      ${if config.legacyBoot then "grub" else "systemd-boot"} = {
        enable = true;
        configurationLimit = 5;
      };
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
      timeout = 1;
    };
  };

  # Set your time zone.
  time.timeZone = lib.mkDefault "America/Sao_Paulo";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "pt_BR.UTF-8";
      LC_IDENTIFICATION = "pt_BR.UTF-8";
      LC_MEASUREMENT = "pt_BR.UTF-8";
      LC_MONETARY = "pt_BR.UTF-8";
      LC_NAME = "pt_BR.UTF-8";
      LC_NUMERIC = "pt_BR.UTF-8";
      LC_PAPER = "pt_BR.UTF-8";
      LC_TELEPHONE = "pt_BR.UTF-8";
      LC_TIME = "pt_BR.UTF-8";
    };
  };

  nixpkgs.config.allowUnfree = true;

  zramSwap.enable = true;

  nix = {
    package = pkgs.nixVersions.stable;

    registry.nixpkgs.flake = inputs.nixpkgs;

    settings =
      let
        users = [
          "root"
          config.username
        ];
      in
      {
        trusted-users = users;
        allowed-users = users;

        nix-path = [
          "nixpkgs=${nixpkgsPath}"
          "/nix/var/nix/profiles/per-user/root/channels"
        ];
        auto-optimise-store = true;
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        download-buffer-size = 524288000; # 500MB
      };
  };

  systemd.coredump.settings.Coredump = {
    Storage = "none";
    ProcessSizeMax = 0;
  };

  systemd.tmpfiles.rules = [ "L+ ${nixpkgsPath}     - - - - ${inputs.nixpkgs}" ];

  # make a file with the name of all installed packages
  environment.etc."current-packages".text =
    with builtins;
    let
      packages = config.environment.systemPackages ++ config.user.packages;
      packageNames = map (p: "${p.name}") packages;
      sortedUnique = sort lessThan (lib.unique packageNames);
      formatted = concatStringsSep "\n" sortedUnique;
    in
    formatted;

  # Let 'nixos-version --json' know about the Git revision of this flake
  system.configurationRevision = lib.mkIf (self ? rev) self.rev;
}
