{
  lib,
  pkgs,
  ...
}:
pkgs.buildGo127Module rec {
  pname = "gildas-bitbucket-cli";
  # renovate: datasource=github-releases depName=gildas/bitbucket-cli extractVersion=^v(?<version>.+)$
  version = "0.19.0";

  src = pkgs.fetchFromGitHub {
    owner = "gildas";
    repo = "bitbucket-cli";
    rev = "v${version}";
    hash = "sha256-cZ1Ul8ud2ChzUzYJOK61ZZYZRVWRPhDG4fvAd8Fays0=";
  };

  vendorHash = "sha256-N/aG3j5919IQCgJnMVs5rV1HccusSsIxaeF81qbotDE=";

  # The cache tests write under $HOME.
  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  postInstall = ''
    mv "$out/bin/bitbucket-cli" "$out/bin/bb"
  '';

  meta = {
    description = "Command-line interface for Bitbucket";
    homepage = "https://github.com/gildas/bitbucket-cli";
    license = lib.licenses.mit;
    mainProgram = "bb";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
