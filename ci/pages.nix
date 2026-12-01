{
  inputs,
  rev,
  root,
}:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;

  inherit (pkgs.lib)
    escapeShellArg
    toJSON
    ;

  effects = inputs.hercules-ci-effects.lib.withPkgs pkgs;
in
effects.mkEffect {
  name = "chinese-fonts-overlay-ci-buildPages";
  dontUnpack = true;

  NIX_CONFIG = ''
    experimental-features = nix-command flakes ca-derivations
    accept-flake-config = false
    allow-import-from-derivation = false
    builders =
    post-build-hook =
  '';

  __hci_effect_mounts = toJSON {
    "/pages-state" = "chinese-fonts-overlay-pages";
  };

  # Nix progress output on the effect terminal has stalled nix-daemon;
  # give the build a pipe so Nix writes plain log lines instead.
  effectScript = ''
    set -euo pipefail
    umask 077
    flock /pages-state/build.lock \
      node ${root}/ci/pages.mjs buildPages ${escapeShellArg rev} 2>&1 \
      | cat
  '';

  inputs = with pkgs; [
    awscli2
    git
    gnutar
    guile
    guile-gcrypt
    guile-json
    gzip
    nix
    nodejs
    util-linux
  ];

  requiredSystemFeatures = [
    "chinese-fonts-overlay-pages"
  ];

  secretsMap = {
    pagesArtifacts = "chinese-fonts-overlay-pages-artifact-upload";
    pagesDispatch = "chinese-fonts-overlay-pages-dispatch";
    previewImages = "chinese-fonts-overlay-pages-preview-upload";
    webfonts = "chinese-fonts-overlay-pages-webfont-input-read";
  };
}
