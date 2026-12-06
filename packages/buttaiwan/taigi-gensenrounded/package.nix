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

  pname = "buttaiwan-taigi-gensenrounded";
  version = "0.960";

  src = fetchurl {
    hash = "sha256-oQb4OlSOkAFwGmJptZiIE6Hk5G7eg4xCplgXNVi3tOg=";
    url = "https://github.com/ButTaiwan/taigivs/releases/download/v${version}/TaigiGenSenRounded.zip";
  };

  meta = {
    description = "Taigi GenSenRounded Taiwanese IVS phonetic annotation fonts";
    homepage = "https://github.com/ButTaiwan/taigivs";
    license = licenses.ofl;

    longDescription = ''
      Provides Taigi GenSenRounded, a Taiwanese rounded font family with Tailo, Pe-oe-ji, phonetic, and Taiwanese kana IVS ruby annotations derived from GenSenRounded2 TW, using Ideographic Variation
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
      TaigiGenSenR-HI-L.ttf \
      TaigiGenSenR-HI-M.ttf \
      TaigiGenSenR-HI-R.ttf \
      TaigiGenSenR-KN-L.ttf \
      TaigiGenSenR-KN-M.ttf \
      TaigiGenSenR-KN-R.ttf \
      TaigiGenSenR-POJ-L.ttf \
      TaigiGenSenR-POJ-M.ttf \
      TaigiGenSenR-POJ-R.ttf \
      TaigiGenSenR-POJHI-M.ttf \
      TaigiGenSenR-POJHI-R.ttf \
      TaigiGenSenR-POJKN-R.ttf \
      TaigiGenSenR-TL-L.ttf \
      TaigiGenSenR-TL-M.ttf \
      TaigiGenSenR-TL-R.ttf \
      TaigiGenSenR-TLHI-M.ttf \
      TaigiGenSenR-TLHI-R.ttf \
      TaigiGenSenR-TLKN-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-Gen.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字咍源泉圓體";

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
        "rounded"
        "sans"
      ];

      vendor = "buttaiwan";
    };
  };
}
