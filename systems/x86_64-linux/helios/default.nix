{
  lib,
  pkgs,
  config,
  ...
}:
with lib;
with lib.capybara; {
  imports = [
    ./hardware-configuration.nix
  ];

  capybara = {
    suites.common = enabled;
    # NetBird pushes per-domain DNS to resolved; resolvconf mode fails under the hardened daemon.
    system.network.resolved = true;

    app.server = {
      ssh = enabled;
      fail2ban = enabled;
      netbird = enabled;
    };

    app.dev = {
      docker = {
        enable = true;
        mode = "rootful";
        users = ["mtaku3"];
      };
      nix-ld.enable = true;
    };

    agenix = {
      enable = true;
      hostPubkeys = [
        "age12qlevvrnac626xs3ztamhtfyr6r48g40v7u738hwnyf323t76ygs6mqhjx"
      ];
    };
    impermanence = {
      enable = true;
      name = "/persist";
      directories = [
        "/var/log"
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
      ];
    };
  };

  programs.nix-ld.libraries = with pkgs; [
    glib
    glibc
    openssl
    libffi
    bzip2
    xz
    ncurses
    readline
    sqlite
    expat
    libxml2
    libxslt
    libuuid
    libjpeg
    libpng
    libtiff
    libwebp
    freetype
    fontconfig
    cairo
    pango
    gdk-pixbuf
    gtk3
    dbus
    mesa
    libGL
    libglvnd
    xorg.libX11
    xorg.libXext
    xorg.libXrender
    xorg.libXi
    xorg.libXrandr
    xorg.libXcursor
    xorg.libXcomposite
    xorg.libXdamage
    xorg.libXfixes
    xorg.libXtst
    xorg.libxcb
    xorg.libSM
    xorg.libICE
    nss
    nspr
    alsa-lib
    cups
    krb5
    # The rest of what Chrome builds downloaded by npm need, e.g. the one
    # Playwright MCP runs through npx.
    at-spi2-core # libatk-1.0, libatk-bridge-2.0, libatspi
    libgbm
    libxkbcommon
  ];

  services.journald.storage = "persistent";

  users.users.mtaku3.linger = true;

  nix.settings.trusted-users = ["mtaku3"];

  home-manager.backupFileExtension = "bak";

  users.users.root.packages = with pkgs; [git vim curl wget];

  services.envfs = {
    enable = true;
    extraFallbackPathCommands = ''
      ln -s ${pkgs.bash}/bin/bash $out/bash
      ln -s ${pkgs.which}/bin/which $out/which
      ln -s ${pkgs.coreutils}/bin/true $out/true
    '';
  };

  system.stateVersion = "25.05";
}
