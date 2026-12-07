{
  self,
  config,
  lib,
  ...
}:
with lib;
{
  imports = [
    # user -> users.users.${config.username}
    (mkAliasOptionModule [ "user" ] [ "users" "users" config.username ])

    # home.file         ->  home-manager.users.${config.username}.home.file
    (mkAliasOptionModule [ "home" "file" ] [ "home-manager" "users" config.username "home" "file" ])

    # home.config.file  ->  home-manager.users.${config.username}.xdg.configFile
    (mkAliasOptionModule
      [ "home" "config" "file" ]
      [ "home-manager" "users" config.username "xdg" "configFile" ]
    )

    # home.data.file    ->  home-manager.users.${config.username}.xdg.dataFile
    (mkAliasOptionModule
      [ "home" "data" "file" ]
      [ "home-manager" "users" config.username "xdg" "dataFile" ]
    )

    # env    ->  environment.sessionVariables
    (mkAliasOptionModule [ "env" ] [ "environment" "sessionVariables" ])
  ];
  options = with types; {
    username = my.mkOpt str "civi";

    # Aliases for dotfiles directories
    dotfiles = {
      dir = my.mkOpt path self.root;
      binDir = my.mkOpt path "${config.dotfiles.dir}/bin";
      configDir = my.mkOpt path "${config.dotfiles.dir}/config";
      modulesDir = my.mkOpt path "${config.dotfiles.dir}/modules";
      themesDir = my.mkOpt path "${config.dotfiles.modulesDir}/themes";
    };

    # Aliases for common directories
    home = {
      path = my.mkConst str config.user.home;
      config = {
        path = my.mkConst str config.home-manager.users.${config.username}.xdg.configHome;
      };
      data = {
        path = my.mkConst str config.home-manager.users.${config.username}.xdg.dataHome;
      };
      cache = {
        path = my.mkConst str config.home-manager.users.${config.username}.xdg.cacheHome;
      };
    };

    # Modules to be imported by home-manager
    hmModules = my.mkOpt (listOf anything) [ ];
  };

  config = {
    assertions = [
      {
        assertion =
          !elem config.username [
            ""
            "root"
          ];
        message = "user cannot be empty or root";
      }
    ];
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

    nix.settings =
      let
        users = [
          "root"
          config.username
        ];
      in
      {
        trusted-users = users;
        allowed-users = users;
      };

    # must already begin with pre-existing PATH. Also, can't use binDir here,
    # because it contains a nix store path.
    env.PATH = [
      "$DOTFILES_BIN"
      "$XDG_BIN_HOME"
      "$PATH"
    ];
  };
}
