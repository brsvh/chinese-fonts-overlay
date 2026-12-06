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

  pname = "fancytype-boutique-bitmap-7x7";
  version = "1.71";

  src = fetchurl {
    hash = "sha256-REjf2P8EAbCZJFIoiNPHCL/hk36BFPCmKr4xIBhYHDE=";
    url = "https://github.com/scott0107000/BoutiqueBitmap7x7/releases/download/${version}/BoutiqueBitmap7x7_${version}.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-zVeKWV0jaMkVgrPN5T/ehR3avGPGX76mUyYwxvdXJHg=";
    url = "https://raw.githubusercontent.com/scott0107000/BoutiqueBitmap7x7/${version}/OFL.txt";
  };

  meta = {
    description = "BoutiqueBitmap 7x7 Traditional Chinese pixel font";
    homepage = "https://github.com/scott0107000/BoutiqueBitmap7x7";
    license = licenses.ofl;

    longDescription = ''
      Provides BoutiqueBitmap 7x7, an ultra-compact 7x7 Chinese pixel
      font from Luke Liu (Fancytype Foundry) derived from Misaki Font
      with Traditional Chinese, Simplified Chinese, and HKSCS coverage.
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

    fontDir=$out/share/fonts/truetype/fancytype
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/BoutiqueBitmap7x7.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "精品點陣體 7×7";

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
        "bs"
        "ch"
        "co"
        "crh"
        "cs"
        "csb"
        "cy"
        "da"
        "de"
        "dsb"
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
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "ja"
        "kj"
        "ku-tr"
        "kum"
        "kwm"
        "lb"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mjw"
        "mo"
        "ms"
        "mt"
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
        "ny"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "rm"
        "rn"
        "ro"
        "ru"
        "rw"
        "sc"
        "sel"
        "sg"
        "sgs"
        "sk"
        "sl"
        "sma"
        "smj"
        "smn"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tk"
        "tn"
        "tpi"
        "tr"
        "ts"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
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
        "sans"
      ];

      vendor = "fancytype";
    };
  };
}
