{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.home-modules.llm;
in {
  options.home-modules.llm = {
    enable = lib.mkEnableOption "Coding Agents";
  };
  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [pi-coding-agent];
  };
}
