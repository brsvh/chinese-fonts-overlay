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

  pname = "kingnam-maiyuan";
  version = "1.20";

  src = fetchurl {
    hash = "sha256-lOp4xRCGsepYwXRHhLIzXeosXvHFGTuA4Cx9RrjgKD8=";
    url = "https://github.com/maoken-fonts/KNMaiyuan/releases/download/v${version}/KNMaiyuan-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-DTqpTRv0BuhnZZ2Xb8tnpG5uwiT22UkNreNQ1Tfe8hQ=";
    url = "https://raw.githubusercontent.com/maoken-fonts/KNMaiyuan/v${version}/OFL.txt";
  };

  meta = {
    description = "Kingnam Maiyuan rounded handwritten Chinese font";
    homepage = "https://github.com/maoken-fonts/KNMaiyuan";
    license = licenses.ofl;

    longDescription = ''
      Provides Kingnam Maiyuan Regular from Kingnam Type Foundry, a cute
      rounded handwritten-style Chinese display font redistributed under
      SIL OFL 1.1 with author authorization.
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
    install -Dm444 ${src} $fontDir/KNMaiyuan-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "荆南麦圆体";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "br"
        "ch"
        "co"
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
        "ki"
        "kj"
        "kum"
        "kwm"
        "lb"
        "lg"
        "li"
        "lij"
        "mfe"
        "mg"
        "mhr"
        "miq"
        "mjw"
        "ms"
        "na"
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
        "wo"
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
        "handwritten"
        "rounded"
      ];

      vendor = "kingnam";
    };
  };
}
