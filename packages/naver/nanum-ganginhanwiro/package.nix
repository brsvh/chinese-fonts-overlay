{
  fetchurl,
  lib,
  stdenvNoCC,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "naver-nanum-ganginhanwiro";
  version = "1.001";

  meta = {
    description = "Nanum GangInHanWiRo Korean handwriting font from NAVER CLOVA";

    homepage = [
      "https://clova.ai/handwriting/list.html"
      "https://hangeul.naver.com/fonts/search?f=clova"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Nanum GangInHanWiRo Regular from NAVER and the CLOVA AI OCR Team,
      a Korean handwriting TrueType font from the CLOVA Nanum Handwriting
      collection covering all 11,172 modern Hangul syllables along with basic
      Latin letters, digits, and punctuation.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-HseXiswDAsq9rEts0cZ/Jpt+7knJGNh7KAh+38frfWY=";
    url = "https://hangeul.naver.com/hangeul_static/webfont/clova/NanumGangInHanWiRo.ttf";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/naver
    install -Dm444 $src "$fontDir/NanumGangInHanWiRo.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "나눔손글씨 강인한 위로";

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
        "handwritten"
      ];

      vendor = "naver";
    };
  };
}
