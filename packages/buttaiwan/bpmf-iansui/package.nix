{
  fetchurl,
  lib,
  stdenvNoCC,
  unzip,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "buttaiwan-bpmf-iansui";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-U4moC3QQT3rMeZmwuwUz6shHcG+jFU3LzPT58456JKY=";
    url = "https://github.com/ButTaiwan/bpmfvs/releases/download/v${version}/BpmfIansui.zip";
  };

  meta = {
    description = "Bpmf Iansui Traditional Chinese Bopomofo IVS fonts";
    homepage = "https://github.com/ButTaiwan/bpmfvs";
    license = licenses.ofl;

    longDescription = ''
      Provides Bpmf Iansui, a Traditional Chinese handwriting font with Bopomofo IVS ruby annotations derived from Iansui, using Ideographic Variation
      Sequences and OpenType stylistic sets for polyphone selection.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  nativeBuildInputs = [
    unzip
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/buttaiwan \
      BpmfIansui-Regular.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-2.0.txt \
      LICENSE-Iansui.txt \
      NOTICE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "注音芫荽";

      languages = [
        "agr"
        "bem"
        "fj"
        "ho"
        "ht"
        "ia"
        "id"
        "io"
        "kj"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
        "sc"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "handwritten"
        "kai"
      ];

      vendor = "buttaiwan";
    };
  };
}
