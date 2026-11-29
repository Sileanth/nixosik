{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.mc.waydroid.enable = lib.mkEnableOption "Waydroid Android apps";

  config = lib.mkIf config.mc.waydroid.enable {
    virtualisation.waydroid = {
      enable = true;
      # Use nftables for compatibility with newer kernels.
      package = pkgs.waydroid-nftables;
    };

    environment.systemPackages = [ pkgs.wl-clipboard ];
  };
}
