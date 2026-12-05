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

  pname = "naver-nanum-square-neo";
  version = "1.000";

  meta = {
    description = "NanumSquare Neo static Korean geometric sans-serif font family from NAVER";

    homepage = [
      "https://hangeul.naver.com/font"
      "https://hangeul.naver.com/fonts/search?f=nanum"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides NanumSquare Neo from NAVER and Sandoll, a geometric Korean
      sans-serif typeface designed for clean legibility across print and
      digital displays. Includes the Light, Regular, Bold, ExtraBold, and
      Heavy static TrueType weights with modern Hangul syllables, archaic
      jamo, and Latin characters.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-GNQ19/uaRuOdt82sEgbJXcZef2/CpwdYiEO6+JlsIJo=";
    url = "https://hangeul.naver.com/hangeul_static/webfont/zips/nanum-square-neo.zip";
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
    install -Dm444 -t "$fontDir" TTF/NanumSquareNeo-*.ttf

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "나눔스퀘어 네오";

      languages = [
        "bem"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "ko"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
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
        "hei"
        "sans"
      ];

      vendor = "naver";
    };
  };

  sourceRoot = "nanum-square-neo";
}
