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

  pname = "naver-nanum-naneunigyeonaenda";
  version = "1.000";

  meta = {
    description = "Nanum NaNeunIGyeoNaenDa Korean handwriting font from NAVER CLOVA";

    homepage = [
      "https://clova.ai/handwriting/list.html"
      "https://hangeul.naver.com/fonts/search?f=clova"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Nanum NaNeunIGyeoNaenDa Regular from NAVER and the CLOVA AI OCR Team,
      a Korean handwriting TrueType font from the CLOVA Nanum Handwriting
      collection covering all 11,172 modern Hangul syllables along with basic
      Latin letters, digits, and punctuation.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-OxnOTpgFIMiISEMm6cIkfbXnTsC8FAMbzRuGmbQ2pg4=";
    url = "https://hangeul.naver.com/hangeul_static/webfont/clova/NanumNaNeunIGyeoNaenDa.ttf";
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
    install -Dm444 $src "$fontDir/NanumNaNeunIGyeoNaenDa.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "나눔손글씨 나는 이겨낸다";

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
