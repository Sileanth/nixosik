{ lib, config, ... }:
let
  cfg = config.mc.amdGpu;
in
{
  options.mc.amdGpu.enable = lib.mkEnableOption "AMD GPU support";

  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
  };
}
