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

  pname = "naver-nanum-square-neo-vf";
  version = "1.000";

  meta = {
    description = "NanumSquare Neo variable Korean geometric sans-serif font from NAVER";

    homepage = [
      "https://hangeul.naver.com/font"
      "https://hangeul.naver.com/fonts/search?f=nanum"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides NanumSquare Neo Variable from NAVER and Sandoll, the variable
      TrueType edition of the geometric Korean sans-serif family with a
      continuous weight axis covering Light through Heavy, modern Hangul
      syllables, archaic jamo, and Latin characters.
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
    install -Dm444 NanumSquareNeo-Variable.ttf "$fontDir/NanumSquareNeo-Variable.ttf"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "나눔스퀘어 네오 Variable";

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
