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

  pname = "kingnam-bobohei";
  version = "1.710";

  src = fetchurl {
    hash = "sha256-TWQb14hb7X4y64I3I8kyWdlniSPEYGgD+pbQgK9GWCU=";
    url = "https://github.com/maoken-fonts/KNBobohei/releases/download/v${version}/KNBobohei-Bold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-L002cHL19NFUwOGmcW8E0QpwegXtVUCpvGjHZh0OR3A=";
    url = "https://raw.githubusercontent.com/maoken-fonts/KNBobohei/v${version}/OFL.txt";
  };

  meta = {
    description = "Kingnam Bobohei playful bold Chinese display font";
    homepage = "https://github.com/maoken-fonts/KNBobohei";
    license = licenses.ofl;

    longDescription = ''
      Provides Kingnam Bobohei Bold from Kingnam Type Foundry, a playful
      bold display font with slightly wavy strokes redistributed under SIL
      OFL 1.1 with author authorization.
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

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/kingnam
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/KNBobohei-Bold.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "荆南波波黑";

      languages = [
        "aa"
        "agr"
        "an"
        "av"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "br"
        "ce"
        "ch"
        "cmn"
        "da"
        "de"
        "el"
        "en"
        "es"
        "et"
        "eu"
        "fi"
        "fil"
        "fj"
        "fo"
        "fur"
        "fy"
        "gd"
        "gl"
        "gv"
        "hak"
        "ho"
        "ht"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "kj"
        "kum"
        "kwm"
        "lb"
        "lez"
        "li"
        "lij"
        "lzh"
        "mg"
        "mhr"
        "mjw"
        "ms"
        "nan"
        "nb"
        "nds"
        "ng"
        "nhn"
        "niu"
        "nl"
        "nn"
        "no"
        "nr"
        "nso"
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
        "xh"
        "yap"
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "hei"
        "sans"
      ];

      vendor = "kingnam";
    };
  };
}
