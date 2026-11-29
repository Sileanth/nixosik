{
  lib,
  config,
  pkgs-unstable,
  ...
}:
let
  cfg = config.mc.ollama;
in
{

  imports = [
  ];

  options = {
    mc.ollama = {
      enable = lib.mkEnableOption "enable ollama";
    };

  };
  config = lib.mkIf cfg.enable {
    services.ollama = {
      enable = true;
      package = pkgs-unstable.ollama-rocm;
      loadModels = [
        "gemma4:12b-it-q4_K_M"
        "mimo-v2.6:9b-q4_K_M"
      ];
      environmentVariables = {
        OLLAMA_CONTEXT_LENGTH = "8192";
        OLLAMA_MODELS = "/home/sileanth/storage/ollama/models";
        OLLAMA_NUM_PARALLEL = "1";
        OLLAMA_KEEP_ALIVE = "10m";
      };
    };

    systemd.tmpfiles.rules = [
      "d /home/sileanth/storage/ollama 0750 ollama ollama -"
      "d /home/sileanth/storage/ollama/models 0750 ollama ollama -"
    ];
  };
}
