{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
with lib.capybara; let
  cfg = config.capybara.app.dev.ghidra;
in {
  options.capybara.app.dev.ghidra = {
    enable = mkBoolOpt false "Whether to enable Ghidra and the JDK it runs on";
  };

  # REA (rea-agents) needs Ghidra >= 12.2 and a full JDK >= 25 with javac.
  # It finds Ghidra through `ghidra` on PATH and the JDK through java/javac on PATH.
  config = mkIf cfg.enable {
    home.packages = [
      pkgs.unstable.ghidra
      pkgs.unstable.jdk25
    ];
  };
}
