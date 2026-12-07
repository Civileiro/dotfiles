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

    legacyBoot = my.mkOpt' bool false "Use Legacy Boot (BIOS) instead of UEFI";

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
          !lib.elem config.username [
            ""
            "root"
          ];
        message = "user cannot be empty or root";
      }
    ];
  };
}
