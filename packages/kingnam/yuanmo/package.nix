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

  pname = "kingnam-yuanmo";
  version = "0.74";

  src = fetchurl {
    hash = "sha256-7jxvLk6v1cr0+PilsgmWeVmEg0iHoFhnl3GTYKkKXNs=";
    url = "https://github.com/maoken-fonts/KNYuanmo/releases/download/v${version}/KNYuanmo-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-eVC6W0i11mDmXuPfX1P+Mrx3OXpoy6ABw9QU5Uaks6s=";
    url = "https://raw.githubusercontent.com/maoken-fonts/KNYuanmo/v${version}/OFL.txt";
  };

  meta = {
    description = "Kingnam Yuanmo heavy display Chinese sans-serif font";
    homepage = "https://github.com/maoken-fonts/KNYuanmo";
    license = licenses.ofl;

    longDescription = ''
      Provides Kingnam Yuanmo Regular from Kingnam Type Foundry, a bold
      rectangular variety-show style Chinese display font redistributed
      under SIL OFL 1.1 with author authorization.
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
    install -Dm444 ${src} $fontDir/KNYuanmo-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "荆南缘默体";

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
        "kj"
        "kum"
        "kwm"
        "lb"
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
