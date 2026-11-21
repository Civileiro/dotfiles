{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.modules.desktop.apps.proton;
in
{
  options.modules.desktop.apps.proton = {
    enable = mkEnableOption "Proton";
  };

  config = mkIf cfg.enable {
    user.packages = with pkgs; [
      protonmail-desktop
      proton-vpn
    ];
  };
}
