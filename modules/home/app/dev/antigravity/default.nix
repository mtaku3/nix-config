{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
with lib.capybara; let
  cfg = config.capybara.app.dev.antigravity;

  agyWrapper = pkgs.writeShellApplication {
    name = "agy";
    # No runtimeInputs: the wrapper deliberately calls the user's
    # installer-managed binary at ~/.local/bin/agy by absolute path, and only
    # uses bash builtins + `cat` for the missing-install message.
    #
    # The home directory is fixed at build time instead of read from $HOME:
    # T3 Code reads the usage limits by running `agy usage --json` with HOME
    # set to a temporary directory, where $HOME/.local/bin/agy does not exist.
    text = ''
      REAL=${escapeShellArg "${config.home.homeDirectory}/.local/bin/agy"}

      if [[ ! -x $REAL ]]; then
        cat >&2 <<'EOF'
      agy (Antigravity CLI) is not installed.

      Install into ~/.local/bin (self-updates in the background):
        curl -fsSL https://antigravity.google/cli/install.sh | bash

      Then run `agy` and sign in with your Google AI Pro / Ultra account.

      Docs: https://antigravity.google/docs/getting-started?tab=cli
      EOF
        exit 127
      fi

      exec "$REAL" "$@"
    '';
    meta = {
      description = "Wrapper around the installer-managed Antigravity CLI";
      mainProgram = "agy";
    };
  };
in {
  options.capybara.app.dev.antigravity = {
    enable = mkBoolOpt false "Whether to enable the Google Antigravity CLI (agy)";

    agentsFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Path to the user-level instructions installed as ~/.gemini/AGENTS.md.";
    };
  };

  config = mkIf cfg.enable {
    # agy is installed by hand into ~/.local/bin/agy (via
    # `curl -fsSL https://antigravity.google/cli/install.sh | bash`) rather
    # than taken from nixpkgs or llm-agents, so that it can replace itself with
    # its background self-update. The binary is dynamically linked and so
    # relies on nix-ld on NixOS. The wrapper puts it on PATH for shells and
    # services whose PATH lacks ~/.local/bin.
    #
    # T3 Code's Antigravity provider also finds agy on PATH through this
    # wrapper, both for sessions (`agy acp`) and for usage limits.
    home.packages = [agyWrapper];

    home.file = optionalAttrs (cfg.agentsFile != null) {
      ".gemini/AGENTS.md".source = cfg.agentsFile;
    };

    # ~/.gemini holds agy's settings, conversations, MCP servers, GEMINI.md and
    # user skills; T3 Code links ~/.gemini/config/skills and
    # ~/.gemini/antigravity-cli/skills into its own profile. The installer
    # stages downloads under ~/.cache/antigravity, which need not persist.
    capybara.impermanence.directories = [
      ".gemini"
      ".local/bin"
    ];
  };
}
