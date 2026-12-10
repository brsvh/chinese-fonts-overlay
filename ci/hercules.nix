{
  inputs,
  lib,
  packageNixpkgs,
  projectRoot,
  self,
  ...
}:
let
  inherit (lib)
    attrByPath
    attrNames
    attrValues
    concatMap
    concatMapStringsSep
    concatStringsSep
    elemAt
    fileset
    filterAttrs
    groupBy
    hasAttr
    mapAttrs
    match
    optionalAttrs
    optionals
    toJSON
    ;

  system = "x86_64-linux";
  repository = "brsvh/chinese-fonts-overlay";

  baseFontPkgs = import packageNixpkgs {
    inherit
      system
      ;

    config = { };
    overlays = [ ];
  };

  fontPkgs = import packageNixpkgs {
    inherit
      system
      ;

    config = {
      allowUnfree = true;
    };

    overlays = [
      self.overlays.default
    ];
  };

  toolPkgs =
    inputs.nixpkgs.legacyPackages.${system};

  effects = inputs.hercules-ci-effects.lib.withPkgs toolPkgs;

  previewTools = baseFontPkgs.callPackage (
    projectRoot + /pages/src/package.nix
  ) { };

  previewRuntime = fileset.toSource {
    fileset = fileset.unions (
      map (file: projectRoot + "/${file}") (
        attrNames inventory.previewEnvironment.files
      )
      ++ [
        (
          projectRoot + /pages/module/chinese-fonts-overlay
        )
      ]
    );

    root = projectRoot;
  };

  inventory = import ./default.nix {
    basePkgs = baseFontPkgs;
    mode = "inventory";
    pkgs = fontPkgs;
    root = projectRoot;
  };

  packages = mapAttrs (
    _: info: attrByPath info.attrPath null fontPkgs
  ) inventory.packages;

  cacheCandidates = filterAttrs (
    name: _:
    inventory.packages.${name}.redistributable
    && !inventory.packages.${name}.windows
    && !inventory.packages.${name}.apple
  ) packages;

  previewCandidates = filterAttrs (
    name: _: inventory.packages.${name}.previewable
  ) packages;

  previewPackagesByVendor = groupBy (
    name: inventory.packages.${name}.vendor
  ) (attrNames previewCandidates);

  cache = {
    publicKey = "cache.brsvh.org-1:HqcG/vJ7jeSLU48jV4yg8Ot+rUPP2v0vIAAnDEqVSvk=";
    url = "https://cache.brsvh.org";
  };

  # Opaque derivation paths supply metadata, not dependencies on font outputs.
  derivations =
    toolPkgs.writeText
      "chinese-fonts-overlay-ci-derivations"
      (
        concatMapStringsSep "\n" (
          package:
          builtins.unsafeDiscardOutputDependency package.drvPath
        ) (attrValues packages)
      );

  packageRoots =
    names:
    toolPkgs.writeText
      "chinese-fonts-overlay-ci-roots"
      (
        concatStringsSep "\n" (
          concatMap (
            name:
            map (
              output: toString packages.${name}.${output}
            ) packages.${name}.outputs
          ) names
        )
      );

  makeEffect =
    {
      action,
      name ? null,
      rev,
      tag ? null,
      vendor ? null,
    }:
    let
      metadata =
        toolPkgs.writeText
          "chinese-fonts-overlay-ci-${action}.json"
          (
            toJSON (
              {
                inherit
                  action
                  cache
                  inventory
                  repository
                  rev
                  ;
              }
              // optionalAttrs (name != null) {
                inherit
                  name
                  ;
              }
              // optionalAttrs (tag != null) {
                inherit
                  tag
                  ;
              }
              // optionalAttrs (vendor != null) {
                inherit
                  vendor
                  ;
              }
            )
          );

      needsPreviewTools = action == "publishPreview";

      needsPreviewSecret =
        action == "publishPreview"
        || action == "gcPreviews";

      rootNames =
        if action == "publishFont" then
          [ name ]
        else if action == "publishPreview" then
          if vendor != null then
            previewPackagesByVendor.${vendor}
          else
            [ name ]
        else
          [ ];
    in
    effects.mkEffect (
      {
        DERIVATION_ROOTS = derivations;

        NIX_CONFIG = ''
          experimental-features = nix-command
          narinfo-cache-negative-ttl = 0
          narinfo-cache-positive-ttl = 0
          builders =
          post-build-hook =
        '';

        dontUnpack = true;

        effectScript = ''
          set -euo pipefail
          umask 077
          node ${./.}/publication.mjs ${metadata}
        '';

        inputs =
          (with toolPkgs; [
            nix
            nodejs
          ])
          ++ optionals needsPreviewSecret (
            with toolPkgs;
            [
              awscli2
            ]
          )
          ++ optionals needsPreviewTools (
            with toolPkgs;
            [
              guile
              guile-gcrypt
              guile-json
            ]
          );

        name = "chinese-fonts-overlay-ci-${action}";

        secretsMap = {
          git = {
            type = "GitToken";
          };
        }
        // optionalAttrs (action == "publishFont") {
          public-cache = "public-cache-upload";
        }
        // optionalAttrs needsPreviewSecret {
          previewImages = "chinese-fonts-overlay-pages-preview-upload";
        };
      }
      // optionalAttrs needsPreviewTools {
        FONT_PAGES_INSPECTOR = "${previewTools}/bin/font-info";
        FONT_PAGES_RENDERER = "${previewTools}/bin/render-font-samples";
        PAGES_ROOT = "${previewRuntime}";
      }
      // optionalAttrs (rootNames != [ ]) {
        # Realize the target package or vendor outputs for publishing.
        ROOTS = packageRoots rootNames;
      }
    );
in
{
  flake = {
    herculesCI =
      {
        branch ? null,
        primaryRepo ? { },
        ref ? null,
        rev ? null,
        tag ? null,
        ...
      }:
      let
        trusted =
          (primaryRepo.owner or null) == "brsvh"
          &&
            (primaryRepo.name or null)
            == "chinese-fonts-overlay";

        packageRequest =
          if tag == null then
            null
          else
            match "ci/(package|packagePreview)/([a-z0-9_.+-]+)/([0-9a-f]{40})/([0-9a-f-]{36})" tag;

        vendorRequest =
          if tag == null then
            null
          else
            match "ci/vendorPreview/([a-z0-9_-]+)/([0-9a-f]{40})/([0-9a-f-]{36})" tag;

        gcRequest =
          if tag == null then
            null
          else
            match "ci/gcPreviews/([0-9a-f]{40})/([0-9a-f-]{36})" tag;

        requestKind =
          if packageRequest != null then
            elemAt packageRequest 0
          else
            null;

        packageName =
          if packageRequest != null then
            elemAt packageRequest 1
          else
            null;

        vendorName =
          if vendorRequest != null then
            elemAt vendorRequest 0
          else
            null;
      in
      {
        ciSystems = [
          system
        ];

        onPush = optionalAttrs trusted (
          if
            branch == null
            && packageRequest != null
            && ref == "refs/tags/${tag}"
            && elemAt packageRequest 2 == rev
            && hasAttr packageName packages
            && (
              (
                requestKind == "package"
                && hasAttr packageName cacheCandidates
              )
              || hasAttr packageName previewCandidates
            )
          then
            {
              "buildFont/${packageName}" = {
                outputs = {
                  buildFont = packages.${packageName};
                };
              };
            }
            //
              optionalAttrs
                (
                  requestKind == "package"
                  && hasAttr packageName cacheCandidates
                )
                {
                  "publishFont/${packageName}" = {
                    outputs = {
                      effects = {
                        publishFont = makeEffect {
                          inherit
                            rev
                            tag
                            ;

                          action = "publishFont";
                          name = packageName;
                        };
                      };
                    };
                  };
                }
            //
              optionalAttrs
                (hasAttr packageName previewCandidates)
                {
                  "publishPreview/${packageName}" = {
                    outputs = {
                      effects = {
                        publishPreview = makeEffect {
                          inherit
                            rev
                            tag
                            ;

                          action = "publishPreview";
                          name = packageName;
                        };
                      };
                    };
                  };
                }
          else if
            branch == null
            && vendorRequest != null
            && ref == "refs/tags/${tag}"
            && elemAt vendorRequest 1 == rev
            && hasAttr vendorName previewPackagesByVendor
          then
            {
              "publishPreview/${vendorName}" = {
                outputs = {
                  effects = {
                    publishPreview = makeEffect {
                      inherit
                        rev
                        tag
                        ;

                      action = "publishPreview";
                      vendor = vendorName;
                    };
                  };
                };
              };
            }
          else if
            branch == null
            && gcRequest != null
            && ref == "refs/tags/${tag}"
            && elemAt gcRequest 0 == rev
          then
            {
              gcPreviews = {
                outputs = {
                  effects = {
                    gcPreviews = makeEffect {
                      inherit
                        rev
                        tag
                        ;

                      action = "gcPreviews";
                    };
                  };
                };
              };
            }
          else
            optionalAttrs
              (
                branch == "main"
                && ref == "refs/heads/main"
                && tag == null
                && rev != null
                && match "[0-9a-f]{40}" rev != null
              )
              {
                plan = {
                  outputs = {
                    effects = {
                      plan = makeEffect {
                        inherit
                          rev
                          ;

                        action = "plan";
                      };
                    };
                  };
                };
              }
        );
      };
  };
}
