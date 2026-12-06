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

  pname = "buttaiwan-taigi-kaistd";
  version = "0.960";

  src = fetchurl {
    hash = "sha256-A+jTeA/Fleimc949Pzw/nouUWmHsjCnyu4tNo6R6emA=";
    url = "https://github.com/ButTaiwan/taigivs/releases/download/v${version}/TaigiKaiStd.zip";
  };

  meta = {
    description = "Taigi KaiStd Taiwanese IVS phonetic annotation fonts";
    homepage = "https://github.com/ButTaiwan/taigivs";
    license = licenses.ofl;

    longDescription = ''
      Provides Taigi KaiStd, a Taiwanese standard Kai font family with Tailo, Pe-oe-ji, phonetic, and Taiwanese kana IVS ruby annotations derived from CNS11643 Kai, using Ideographic Variation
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
      TaigiKaiStd-HI-R.ttf \
      TaigiKaiStd-KN-R.ttf \
      TaigiKaiStd-POJ-R.ttf \
      TaigiKaiStd-POJHI-R.ttf \
      TaigiKaiStd-POJKN-R.ttf \
      TaigiKaiStd-TL-R.ttf \
      TaigiKaiStd-TLHI-R.ttf \
      TaigiKaiStd-TLKN-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-TaigiKaiStd.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字咍標楷";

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
        "kai"
      ];

      vendor = "buttaiwan";
    };
  };
}
