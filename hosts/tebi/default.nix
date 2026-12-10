{ config, lib, ... }:
let
  sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKP6KRagxMZYUx5UYFC6PblZ/BnChd9DYzZvhIMwEOWD badidea";
  neutralideaPort = 1729;
in
{
  imports = [
    (import ./hardware-configuration.nix)
  ];

  console.keyMap = "br-abnt2";

  legacyBoot = true;
  username = "badidea";

  system.stateVersion = "26.11";

  modules = {
    shell = {
      zsh.enable = true;
      git.enable = true;
    };
    services = {
      ssh.enable = true;
    };
  };

  # users.users.root.openssh.authorizedKeys.keys = [ sshkey ];
  # users.users.root.hashedPassword = "$y$j9T$ubOIVm05RT1A8ngKF2CGy1$.RBzS8aXk8XstIjjQwFPEyL.CjzmLXqeE79LM65gRx3";

  user.openssh.authorizedKeys.keys = [
    sshKey
  ];

  age.secrets.badidea-env.file = ./badidea.env.age;

  security = {
    sudo.wheelNeedsPassword = false;
    acme = {
      defaults.email = "gabrielprost@cvkb.dev";
    };
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  services = {
    neutralidea = {
      enable = true;
      normalUsers = true;
      inherit neutralideaPort;
      badideaEnvFile = config.age.secrets.badidea-env.path;
      neutralideaEnvFile = config.age.secrets.badidea-env.path;
    };
    nginx = {
      enable = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;
      recommendedGzipSettings = true;

      virtualHosts = {
        "_" = {
          default = true;
          rejectSSL = true;
          locations."/".return = "444";
        };
        "neutralidea.cvkb.dev" = {
          enableACME = true;
          forceSSL = true;

          locations."/" = {
            proxyPass = "http://127.0.0.1:${lib.toString neutralideaPort}";
            proxyWebsockets = true;
          };
        };
      };

    };
  };
}
