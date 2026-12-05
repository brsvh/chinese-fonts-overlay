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

  pname = "naver-nanum-human";
  version = "1.000";

  meta = {
    description = "NanumHuman Korean humanist sans-serif font family from NAVER";

    homepage = [
      "https://hangeul.naver.com/font"
      "https://hangeul.naver.com/fonts/search?f=nanum"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides NanumHuman from NAVER and Sandoll, a warm humanist Korean
      sans-serif typeface designed for approachable reading across digital
      and print media. Includes the ExtraLight, Light, Regular, Bold,
      ExtraBold, and Heavy TrueType weights with modern Hangul syllables,
      archaic jamo, and Latin characters.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-CWu0aOLQhnqqbZrHma4rLd0b/ftDKcP2GMiRekpayI8=";
    url = "https://hangeul.naver.com/hangeul_static/webfont/zips/NanumHuman.zip";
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
      NanumHuman/NanumHumanEL.ttf \
      NanumHuman/NanumHumanLight.ttf \
      NanumHuman/NanumHumanRegular.ttf \
      NanumHuman/NanumHumanBold.ttf \
      NanumHuman/NanumHumanEB.ttf \
      NanumHuman/NanumHumanHeavy.ttf

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "나눔휴먼";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "br"
        "ca"
        "ch"
        "co"
        "cy"
        "da"
        "de"
        "en"
        "es"
        "et"
        "eu"
        "fi"
        "fil"
        "fj"
        "fo"
        "fr"
        "fur"
        "fy"
        "gd"
        "gl"
        "gv"
        "ho"
        "ht"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "kj"
        "ko"
        "kum"
        "kwm"
        "lb"
        "lg"
        "li"
        "lij"
        "mfe"
        "mg"
        "mhr"
        "mjw"
        "ms"
        "nb"
        "nds"
        "ng"
        "nl"
        "nn"
        "no"
        "nr"
        "nso"
        "ny"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pt"
        "rm"
        "rn"
        "ru"
        "rw"
        "sc"
        "sel"
        "sg"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tn"
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "wo"
        "xh"
        "yap"
        "yuw"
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
