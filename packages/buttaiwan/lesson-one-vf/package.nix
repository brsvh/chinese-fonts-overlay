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

  pname = "buttaiwan-lesson-one-vf";
  version = "1.100";

  regularSrc = fetchurl {
    hash = "sha256-EB9zgNU+ad0yYo442+evRVcVw60kS5zJBrRsY776iGk=";
    url = "https://raw.githubusercontent.com/ButTaiwan/LessonOne/v${version}/vf/LessonOneVF.ttf";
  };

  italicSrc = fetchurl {
    hash = "sha256-e3jWrhYj3P04RNx9oIYKtxnho9Ah5pw5oF9yFAJbFbE=";
    url = "https://raw.githubusercontent.com/ButTaiwan/LessonOne/v${version}/vf/LessonOne-ItalicVF.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-ptIly0P9H6kEbBncPHH2L6+5lSgVUv2XY+BwyiovwKg=";
    url = "https://raw.githubusercontent.com/ButTaiwan/LessonOne/v${version}/OFL.txt";
  };

  meta = {
    description = "Lesson One variable educational Latin and romanization fonts";
    homepage = "https://github.com/ButTaiwan/LessonOne";
    license = licenses.ofl;

    longDescription = ''
      Provides the upright and italic variable font editions of Lesson
      One, a Latin sans-serif family derived from SIL Andika by
      ButTaiwan for Taiwanese education, supporting Hanyu Pinyin,
      Tailo, Pe-oe-ji, Hakka, Formosan romanizations, and KK and DJ
      phonetic symbols.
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
    version
    ;

  dontUnpack = true;

  srcs = [
    regularSrc
    italicSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/buttaiwan
    docDir=$out/share/doc/${pname}
    install -Dm444 ${regularSrc} $fontDir/LessonOneVF.ttf
    install -Dm444 ${italicSrc} $fontDir/LessonOne-ItalicVF.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Lesson One VF";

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
