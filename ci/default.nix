{
  basePkgs ? null,
  flakeUrl ? root,
  includePreview ? true,
  mode ? "runtime",
  pkgs ? null,
  root ? null,
  selection ? [ ],
  system ? "x86_64-linux",
}:
let
  flake = builtins.getFlake flakeUrl;

  projectRoot =
    if isPath root then
      root
    else if pkgs == null then
      /. + discard flake.outPath
    else if isString root && hasPrefix "/" root then
      /. + root
    else
      throw "Expected absolute root path";

  baseFontPkgs =
    if basePkgs != null then
      basePkgs
    else
      import flake.inputs.nixpkgs {
        inherit
          system
          ;

        config = { };
        overlays = [ ];
      };

  fontPkgs =
    if pkgs != null then
      pkgs
    else
      import flake.inputs.nixpkgs {
        inherit
          system
          ;

        config = {
          allowUnfree = true;
        };

        overlays = [
          flake.overlays.default
        ];
      };

  inherit (fontPkgs.lib)
    attrNames
    concatMap
    elem
    elemAt
    filterAttrs
    hasPrefix
    isDerivation
    isPath
    isString
    length
    listToAttrs
    mapAttrsToList
    nameValuePair
    optional
    optionalAttrs
    pipe
    readDir
    splitString
    ;

  discard = builtins.unsafeDiscardStringContext;

  previewTools = baseFontPkgs.callPackage (
    projectRoot + /pages/src/package.nix
  ) { };

  catalog =
    import (projectRoot + /packages/font-catalog.nix)
      {
        inherit
          projectRoot
          ;

        pkgs = fontPkgs;
      };

  catalogById = listToAttrs (
    map (
      entry: nameValuePair entry.id entry
    ) catalog.packages
  );

  vendors = pipe (projectRoot + /packages) [
    readDir
    (filterAttrs (_: kind: kind == "directory"))
    attrNames
  ];

  sourceInfo = source: {
    drvPath =
      if isDerivation source then
        discard source.drvPath
      else
        null;

    path = discard (toString source);
  };

  packageEntry =
    vendor: name: package:
    let
      id = "${vendor}.${name}";
      catalogEntry = catalogById.${id} or null;
    in
    nameValuePair id {
      inherit
        vendor
        ;

      inherit (package)
        pname
        ;

      apple = vendor == "apple";

      attrPath = [
        "${vendor}Packages"
        name
      ];

      drvPath = discard package.drvPath;

      languages =
        if catalogEntry != null then
          catalogEntry.languages
        else
          [ ];

      outputs = listToAttrs (
        map (
          output:
          nameValuePair output (
            discard (toString package.${output})
          )
        ) package.outputs
      );

      previewable = catalogEntry != null;

      redistributable =
        (package.meta.redistributable or false) == true;

      sources = map sourceInfo (
        optional (package ? src) package.src
        ++ (package.srcs or [ ])
      );

      version = package.version or "";
      windows = vendor == "microsoft";
    };

  vendorEntries =
    vendor:
    pipe fontPkgs."${vendor}Packages" [
      (filterAttrs (_: isDerivation))
      (mapAttrsToList (packageEntry vendor))
    ];

  previewEnvironment = {
    files = {
      "pages/build-aux/render-package.scm" =
        builtins.hashFile "sha256"
          (
            projectRoot + /pages/build-aux/render-package.scm
          );

      "pages/etc/language-samples.json" =
        builtins.hashFile "sha256"
          (projectRoot + /pages/etc/language-samples.json);

      "pages/module/pages/preview/images.scm" =
        builtins.hashFile "sha256"
          (
            projectRoot
            + /pages/module/pages/preview/images.scm
          );

      "pages/module/pages/preview/inspect.scm" =
        builtins.hashFile "sha256"
          (
            projectRoot
            + /pages/module/pages/preview/inspect.scm
          );

      "pages/module/pages/preview/samples.scm" =
        builtins.hashFile "sha256"
          (
            projectRoot
            + /pages/module/pages/preview/samples.scm
          );

      "pages/module/pages/util.scm" =
        builtins.hashFile "sha256"
          (projectRoot + /pages/module/pages/util.scm);
    };

    schema = 1;
    toolsDrv = discard previewTools.drvPath;
  };

  inventory = {
    packages = listToAttrs (
      concatMap vendorEntries vendors
    );

    previewEnvironment =
      if includePreview then
        previewEnvironment
      else
        null;

    schema = 1;
    system = fontPkgs.stdenv.hostPlatform.system;
  };
in
if mode == "inventory" then
  inventory
else if mode == "languages" then
  {
    packages = listToAttrs (
      map (
        entry:
        let
          package = inventory.packages.${entry.id};
        in
        nameValuePair entry.attribute (
          {
            inherit (entry)
              languages
              ;

            inherit (package)
              drvPath
              windows
              ;
          }
          // optionalAttrs package.apple {
            inherit (package)
              apple
              ;
          }
        )
      ) catalog.packages
    );

    scanner =
      discard
        flake.apps.${system}.update-font-languages.program;
  }
else if mode == "outputs" then
  concatMap (
    name:
    let
      parts = splitString "." name;

      package =
        if
          length parts == 2 && elem (elemAt parts 0) vendors
        then
          fontPkgs."${elemAt parts 0}Packages".${elemAt parts 1}
          or null
        else
          null;
    in
    if isDerivation package then
      map (output: package.${output}) package.outputs
    else
      throw "Unknown font package ${name}"
  ) selection
else if mode == "runtime" then
  pkgs.writeShellApplication {
    name = "chinese-fonts-overlay-ci";

    runtimeInputs = with pkgs; [
      git
      nix
      nodejs
    ];

    text = ''
      exec node ${./.}/cli.mjs "$@"
    '';
  }
else
  throw "Unknown CI mode ${mode}"
