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

  pname = "naver-nanum-gothic-eco";
  version = "1.000";

  meta = {
    description = "NanumGothic Eco ink-saving Korean sans-serif font family from NAVER";

    homepage = [
      "https://hangeul.naver.com/font"
      "https://hangeul.naver.com/fonts/search?f=nanum"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides NanumGothic Eco from NAVER, an ink-saving Korean sans-serif
      typeface featuring micro-perforated strokes to reduce printer toner
      consumption while preserving reading clarity. Includes the Regular,
      Bold, and ExtraBold TrueType weights.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-9dz7MdT2nw2u8JESbc3OXjlPI6Kw0QOMgkjviEZMcXE=";
    url = "https://hangeul.naver.com/hangeul_static/webfont/zips/nanum-gothic-eco.zip";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/naver
    install -Dm444 -t "$fontDir" \
      NanumGothicEco.ttf \
      NanumGothicEcoBold.ttf \
      NanumGothicEcoExtraBold.ttf

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "나눔고딕 에코";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "ayc"
        "bem"
        "bg"
        "bi"
        "br"
        "ch"
        "es"
        "eu"
        "fj"
        "gl"
        "gv"
        "ho"
        "ia"
        "id"
        "io"
        "kj"
        "ko"
        "kum"
        "kwm"
        "lg"
        "mg"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "pap-aw"
        "rn"
        "ru"
        "rw"
        "sel"
        "sn"
        "sq"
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
        "hei"
        "sans"
      ];

      vendor = "naver";
    };
  };

  sourceRoot = ".";
}
