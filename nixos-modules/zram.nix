{
  lib,
  config,
  ...
}:
let
  cfg = config.mc.zram;
in
{
  options = {
    mc.zram = {
      enable = lib.mkEnableOption "enable zram swap";
    };
  };

  config = lib.mkIf cfg.enable {
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 100;
      priority = 100;
    };

    boot.kernel.sysctl = {
      "vm.swappiness" = 100;
      "vm.page-cluster" = 0;
    };
  };
}
