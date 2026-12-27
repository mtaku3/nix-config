{
  lib,
  config,
  ...
}:
with lib;
with lib.capybara; let
  netbird = config.capybara.app.server.netbird;
  port = 3773;

  # T3 Code is configured per user in Home Manager, which cannot open the
  # system firewall itself.
  t3codeConfigs = map (user: user.capybara.app.dev.t3code) (attrValues (userConfigs config));
  exposed = filter (cfg: cfg.enable && cfg.openFirewall) t3codeConfigs;
  homeNetworks = unique (map (cfg: cfg.homeNetwork) exposed);
in {
  config = mkIf (exposed != []) {
    networking.firewall = {
      interfaces = mkIf netbird.enable {
        ${config.services.netbird.clients.wt0.interface}.allowedTCPPorts = [port];
      };
      extraCommands =
        concatMapStrings (network: ''
          iptables -A nixos-fw -p tcp -s ${network} --dport ${toString port} -j nixos-fw-accept
        '')
        homeNetworks;
    };
  };
}
