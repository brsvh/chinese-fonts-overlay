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

  pname = "buttaiwan-taigi-iansui";
  version = "0.960";

  src = fetchurl {
    hash = "sha256-Pxags1ADXSYRvnIHugkw7WovbQLHNV65WZNOlFSKnSA=";
    url = "https://github.com/ButTaiwan/taigivs/releases/download/v${version}/TaigiIansui.zip";
  };

  meta = {
    description = "Taigi Iansui Taiwanese IVS phonetic annotation fonts";
    homepage = "https://github.com/ButTaiwan/taigivs";
    license = licenses.ofl;

    longDescription = ''
      Provides Taigi Iansui, a Taiwanese handwriting font family with Tailo, Pe-oe-ji, phonetic, and Taiwanese kana IVS ruby annotations derived from Iansui, using Ideographic Variation
      Sequences for Taiwanese reading selection.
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
      TaigiIansui-HI-R.ttf \
      TaigiIansui-KN-R.ttf \
      TaigiIansui-POJ-R.ttf \
      TaigiIansui-POJHI-R.ttf \
      TaigiIansui-POJKN-R.ttf \
      TaigiIansui-TL-R.ttf \
      TaigiIansui-TLHI-R.ttf \
      TaigiIansui-TLKN-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-Iansui.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字咍芫荽";

      languages = [
        "aa"
        "agr"
        "bem"
        "fj"
        "fur"
        "ho"
        "ht"
        "ia"
        "id"
        "io"
        "kj"
        "kwm"
        "la"
        "mg"
        "ms"
        "ng"
        "nr"
        "om"
        "rm"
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
