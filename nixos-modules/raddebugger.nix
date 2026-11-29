{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.mc.raddebugger;
  buildStdenv = if cfg.compiler == "clang" then pkgs.llvmPackages.stdenv else pkgs.stdenv;
  raddebugger = pkgs.callPackage ../packages/raddebugger.nix {
    stdenv = buildStdenv;
    inherit (cfg) compiler;
  };
in
{
  options.mc.raddebugger = {
    enable = lib.mkEnableOption "RAD Debugger";

    compiler = lib.mkOption {
      type = lib.types.enum [
        "gcc"
        "clang"
      ];
      default = "gcc";
      description = "Compiler toolchain used to build RAD Debugger.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      raddebugger
      pkgs.gcc
      pkgs.clang
    ];
  };
}
