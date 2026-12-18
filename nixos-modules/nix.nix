{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.mc.nix;
in
{

  imports = [
  ];

  options = {
    mc.nix = {
      enable = lib.mkEnableOption "enable nix";
    };

  };
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      nh
    ];
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];

    nixpkgs.config.allowUnfree = true;
    nixpkgs.overlays = [
    #   (final: prev: {
    #     codex = prev.codex.overrideAttrs (
    #       finalAttrs: _oldAttrs: {
    #         version = "0.144.0";
    #         src = prev.fetchFromGitHub {
    #           owner = "openai";
    #           repo = "codex";
    #           tag = "rust-v${finalAttrs.version}";
    #           hash = "sha256-GbLeECsju5jifeVah1xN4HFFHxOKtCj55gl/0ZULj+g=";
    #         };
    #         cargoDeps = final.rustPlatform.fetchCargoVendor {
    #           pname = finalAttrs.pname;
    #           version = finalAttrs.version;
    #           src = finalAttrs.src;
    #           sourceRoot = finalAttrs.sourceRoot;
    #           hash = "sha256-S4dsZXfmKvJItL2XYKyxfhqdCMATEG6oPjrtVRwkuYc=";
    #         };
    #         cargoHash = "";
    #         postPatch = ''
    # # webrtc-sys asks rustc to link libwebrtc statically by default,
    # # but nixpkgs provides libwebrtc as a shared library.
    # # use LK_CUSTOM_WEBRTC to point to the packaged library and adjust linking
    # # to use the shared library instead
    # substituteInPlace $cargoDepsCopy/*/webrtc-sys-*/build.rs \
    #   --replace-fail "cargo:rustc-link-lib=static=webrtc" "cargo:rustc-link-lib=dylib=webrtc"
    # # substituteInPlace Cargo.toml \
    #   # --replace-fail 'codegen-units = 4' ""
    #   # --replace-fail 'lto = "thin"' "" \
    #         '';
    #       }
    #     );
    #   })
    ];
    nix.settings.auto-optimise-store = true;
    nix.gc = {
      automatic = true;
      dates = "weekly";
    };

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        freetype
        fontconfig
        alsa-lib
        glib
        dbus
        expat
        libxkbcommon
        libGL
        cups
        libx11
        libxext
        libxrender
        libxtst
        libxi
      ];
    };
  };
}
