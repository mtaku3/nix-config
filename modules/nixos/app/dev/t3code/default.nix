{
  lib,
  config,
  ...
}:
with lib;
with lib.capybara; let
  port = 3773;

  # T3 Code is configured per user in Home Manager, which cannot open the
  # system firewall itself.
  t3codeConfigs = map (user: user.capybara.app.dev.t3code) (attrValues (userConfigs config));
  exposed = filter (cfg: cfg.enable && cfg.openFirewall) t3codeConfigs;
  homeNetworks = unique (map (cfg: cfg.homeNetwork) exposed);
in {
  config = mkIf (exposed != []) {
    # NetBird accepts its own interface and filters peers by policy, so only the
    # home network needs a rule. allowedTCPPorts cannot match a source address.
    networking.firewall.extraCommands =
      concatMapStrings (network: ''
        iptables -A nixos-fw -p tcp -s ${network} --dport ${toString port} -j nixos-fw-accept
      '')
      homeNetworks;
  };
}
