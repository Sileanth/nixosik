{
  lib,
  config,
  ...
}:
let
  cfg = config.mc.logitech;
in
{
  options.mc.logitech.enable = lib.mkEnableOption "access Logitech HID devices";

  config = lib.mkIf cfg.enable {
    # Logitech receivers (including Logi Bolt) expose configuration endpoints as
    # hidraw devices.  OpenLogi needs direct read/write access to those endpoints.
    services.udev.extraRules = ''
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", MODE="0660", TAG+="uaccess"
    '';
  };
}
