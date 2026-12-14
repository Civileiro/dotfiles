# /modules/shell/git.nix

# git is installed by default already
# this module is for git utilities and configuration

{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.modules.shell.git;
  name = "Gabriel Prost";
  email = "gabrielprost@cvkb.dev";
in
{
  options.modules.shell.git = {
    enable = mkEnableOption "git";
    pubKey = mkOption {
      type = types.nullOr types.str;
      default = null;
    };
    config = mkOption {
      type = types.attrsOf types.anything;
      default = { };
    };
  };

  config = mkIf cfg.enable (mkMerge [

    {
      user.packages = with pkgs; [
        git
      ];

      modules.shell.git.config = {
        user = {
          inherit name email;
        };
        github = {
          user = "Civileiro";
        };
        push = {
          autoSetupRemote = true;
        };
        pull = {
          rebase = true;
        };
      };
      home.config.file = {
        "git/config".text = generators.toGitINI cfg.config;
        "git/ignore".text = ''
          # Caches
          __pycache__/

          # Compilation results
          *.class
          *.exe
          *.o
          *.pyc
        '';
      };

      programs.ssh.startAgent = true;

    }
    (
      mkIf (cfg.pubKey != null) {
        modules.shell.git.config = {
          user = {
            signingkey = "key::${cfg.pubKey}";
          };
          gpg = {
            format = "ssh";
            ssh.allowedSignersFile = "~/.config/git/allowed_signers";
          };
          commit.gpgsign = true;
          tag.gpgsign = true;
        };
        home.config.file = {
          "git/allowed_signers".text = ''
            ${email} namespaces="git" ${cfg.pubKey}
          '';
        };
      }
    )
  ]);
}
