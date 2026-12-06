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

  pname = "buttaiwan-lesson-one";
  version = "1.100";

  src = fetchurl {
    hash = "sha256-UrFheaJHLAJiQvGKiC3dx5UK9hZnQmCguAiq21WcIIc=";
    url = "https://github.com/ButTaiwan/LessonOne/releases/download/v${version}/LessonOne.zip";
  };

  meta = {
    description = "Lesson One educational Latin and romanization font family";
    homepage = "https://github.com/ButTaiwan/LessonOne";
    license = licenses.ofl;

    longDescription = ''
      Provides Lesson One in Light, Regular, Medium, Bold, and Extra
      weights with matching italics, a Latin sans-serif family derived
      from SIL Andika by ButTaiwan for Taiwanese education, supporting
      Hanyu Pinyin, Tailo, Pe-oe-ji, Hakka, Formosan romanizations,
      and KK and DJ phonetic symbols.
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
      LessonOne-Light.ttf \
      LessonOne-LightItalic.ttf \
      LessonOne-Regular.ttf \
      LessonOne-Italic.ttf \
      LessonOne-Medium.ttf \
      LessonOne-MediumItalic.ttf \
      LessonOne-Bold.ttf \
      LessonOne-BoldItalic.ttf \
      LessonOne-Extra.ttf \
      LessonOne-ExtraItalic.ttf
    install -Dm444 -t $out/share/doc/${pname} OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Lesson One";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "bin"
        "br"
        "ch"
        "cy"
        "da"
        "de"
        "es"
        "eu"
        "fil"
        "fj"
        "fo"
        "fur"
        "fy"
        "gl"
        "gn"
        "ho"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "ig"
        "io"
        "is"
        "it"
        "ki"
        "kj"
        "kw"
        "kwm"
        "la"
        "lb"
        "li"
        "mg"
        "miq"
        "ms"
        "na"
        "nb"
        "nds"
        "ng"
        "nhn"
        "nl"
        "nn"
        "no"
        "nr"
        "ny"
        "om"
        "pap-an"
        "pap-aw"
        "qu"
        "quz"
        "rm"
        "rn"
        "rw"
        "sc"
        "sg"
        "sma"
        "smj"
        "sn"
        "ss"
        "st"
        "sv"
        "sw"
        "ts"
        "ty"
        "uz"
        "vo"
        "wae"
        "xh"
        "yap"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "sans"
      ];

      vendor = "buttaiwan";
    };
  };
}
