{
  lib,
  pkgs,
  config,
  ...
}:
with lib;
with lib.capybara; {
  capybara = {
    app = {
      dev = {
        antigravity = {
          enable = true;
          agentsFile = ./agents/AGENTS.md;
        };
        claude-code = {
          enable = true;
          agentsFile = ./agents/AGENTS.md;
          preStart = ''
            ESA_ACCESS_TOKEN=$(cat ${config.age.secrets."cc-secrets/esa-access-token".path})
            export ESA_ACCESS_TOKEN
            MEM0_API_KEY=$(cat ${config.age.secrets."cc-secrets/mem0-api-key".path})
            export MEM0_API_KEY
          '';
          gateway = {
            baseUrl = "https://api.cliproxy.mtaku3.com";
            apiKeyFile = config.age.secrets."cc-secrets/cliproxy-api-key".path;
          };
        };
        codex = {
          enable = true;
          agentsFile = ./agents/AGENTS.md;
          agmsgMonitor = true;
          preStart = ''
            ESA_ACCESS_TOKEN=$(cat ${config.age.secrets."cc-secrets/esa-access-token".path})
            export ESA_ACCESS_TOKEN
            MEM0_API_KEY=$(cat ${config.age.secrets."cc-secrets/mem0-api-key".path})
            export MEM0_API_KEY
          '';
        };
        grok = enabled;
        openchamber = disabled;
        t3code = {
          enable = true;
          channel = "nightly";
          openFirewall = true;
        };
        zsh = {
          enable = true;
        };
        neovim = enabled;
        git = {
          enable = true;
          username = "mtaku3";
          email = "me@mtaku3.com";
          signingKey = "C29192ED1ABAAF1073F3B4DB6EBE5C8A537E7406";
          signByDefault = true;
          includes = [
            {
              condition = "gitdir:~/Workspaces/miubiq/";
              contents.user = {
                email = "matsushita@miubiq.cs.titech.ac.jp";
                name = "Takumi Matsushita";
              };
              contents.commit.gpgSign = false;
            }
          ];
        };
        gh = enabled;
        bitbucket-cli = enabled;
        gogcli = {
          enable = true;
          keyringPasswordFile = config.age.secrets."gogcli/keyring-password".path;
          credentialsSecret = "gogcli/credentials.json";
        };
        ghidra = enabled;
        glow = enabled;
        herdr = enabled;
        hunk = enabled;
        tmux = enabled;
        gpg = {
          enable = true;
          importSubkeys = true;
          keyId = "C29192ED1ABAAF1073F3B4DB6EBE5C8A537E7406";
        };
        devbox = enabled;
        termius = enabled;
        kube-cli = {
          enable = true;
          # helios no longer reaches k8s-cp1 directly; it is in the NetBird
          # group k8s-admins, which is cluster-admin through the ClusterProxy.
          clusterProxy = "homelab.netbird-kubeapi-proxy.peers.mtaku3.com";
        };
      };
    };

    agenix = {
      enable = true;
      userPubkeys = [
        "age1fje5j6rwhvd6kzd0ttedtaaslppx499glwqrty0wj0ryysrqzghs4mc503"
      ];
    };
  };

  home.packages = with pkgs; [
    mscp
  ];

  home.stateVersion = "25.05";
}
