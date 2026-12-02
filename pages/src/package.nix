{
  cairo,
  fontconfig,
  freetype,
  glib,
  lib,
  libwebp,
  pango,
  pkg-config,
  stdenv,
}:
let
  inherit (lib)
    fileset
    ;
in
stdenv.mkDerivation {
  buildInputs = [
    cairo
    fontconfig
    freetype
    glib
    libwebp
    pango
  ];

  buildPhase = ''
    runHook preBuild

    "$PKG_CONFIG" --atleast-version=2.66 glib-2.0

    # shellcheck disable=SC2046,SC2086
    "$CC" $CPPFLAGS $CFLAGS -O2 -Wall -Wextra \
      $("$PKG_CONFIG" --cflags pangocairo pangofc fontconfig cairo freetype2 glib-2.0 libwebp) \
      font-info.c \
      $LDFLAGS \
      $("$PKG_CONFIG" --libs pangocairo pangofc fontconfig cairo freetype2 glib-2.0 libwebp) \
      -lm -o font-info

    # shellcheck disable=SC2046,SC2086
    "$CC" $CPPFLAGS $CFLAGS -O2 -Wall -Wextra \
      $("$PKG_CONFIG" --cflags pangocairo pangofc fontconfig cairo freetype2 glib-2.0 libwebp) \
      render-samples.c webp-image.c \
      $LDFLAGS \
      $("$PKG_CONFIG" --libs pangocairo pangofc fontconfig cairo freetype2 glib-2.0 libwebp) \
      -lm -o render-font-samples

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 font-info "$out/bin/font-info"
    install -Dm755 render-font-samples "$out/bin/render-font-samples"

    runHook postInstall
  '';

  name = "chinese-fonts-overlay-pages-tools";

  nativeBuildInputs = [
    pkg-config
  ];

  src = fileset.toSource {
    fileset = fileset.unions [
      ./font-info.c
      ./render-samples.c
      ./webp-image.c
      ./webp-image.h
    ];

    root = ./.;
  };
}
