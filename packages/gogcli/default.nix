{
  lib,
  pkgs,
  ...
}:
pkgs.buildGo126Module rec {
  pname = "gogcli";
  # renovate: datasource=github-releases depName=openclaw/gogcli extractVersion=^v(?<version>.+)$
  version = "0.49.0";

  src = pkgs.fetchFromGitHub {
    owner = "openclaw";
    repo = "gogcli";
    rev = "v${version}";
    hash = "sha256-nxEKqIr4bjzxsM7xMl6wdvgl5TONPkVy+KS2/zh8w+0=";
  };

  vendorHash = "sha256-lEBAVLdjfEqE9s/E2rVxtnFaptO7+wwiPHxhR8ltO+8=";

  subPackages = ["cmd/gog"];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/openclaw/gogcli/internal/cmd.version=v${version}"
  ];

  meta = {
    description = "Script-friendly CLI for Gmail, Calendar, Drive and other Google APIs";
    homepage = "https://github.com/openclaw/gogcli";
    license = lib.licenses.mit;
    mainProgram = "gog";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
