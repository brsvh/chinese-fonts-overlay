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

  pname = "naver-nanum-myeongjo-eco";
  version = "1.00";

  meta = {
    description = "NanumMyeongjo Eco ink-saving Korean serif font family from NAVER";

    homepage = [
      "https://hangeul.naver.com/font"
      "https://hangeul.naver.com/fonts/search?f=nanum"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides NanumMyeongjo Eco from NAVER, an ink-saving Korean serif
      typeface featuring micro-perforated strokes to reduce printer toner
      consumption while preserving reading clarity. Includes the Regular,
      Bold, and ExtraBold TrueType weights.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-3GAKRFFxEU/ttwohlofp1tmStQYrK12UaR/JwfrFB9g=";
    url = "https://hangeul.naver.com/hangeul_static/webfont/zips/nanum-myeongjo-eco.zip";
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
      NanumMyeongjoEco.ttf \
      NanumMyeongjoEcoBold.ttf \
      NanumMyeongjoEcoExtraBold.ttf

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "나눔명조 에코";

      languages = [
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "ko"
        "kum"
        "kwm"
        "lg"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "rn"
        "ru"
        "rw"
        "sel"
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
        "serif"
        "song"
      ];

      vendor = "naver";
    };
  };

  sourceRoot = ".";
}
