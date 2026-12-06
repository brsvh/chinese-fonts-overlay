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

  pname = "fancytype-boutique-bitmap-9x9";
  version = "1.93";

  src = fetchurl {
    hash = "sha256-2mVuJseBdm5PF7qVFumSMBRvJA7zvA8QQGrMNYSA+Sg=";
    url = "https://github.com/scott0107000/BoutiqueBitmap9x9/releases/download/${version}/BoutiqueBitmap9x9_${version}.zip";
  };

  meta = {
    description = "BoutiqueBitmap 9x9 Traditional Chinese pixel fonts";
    homepage = "https://github.com/scott0107000/BoutiqueBitmap9x9";
    license = licenses.ofl;

    longDescription = ''
      Provides BoutiqueBitmap 9x9 in Regular and Bold weights, a 9x9
      Chinese pixel font family from Luke Liu (Fancytype Foundry)
      derived from M+ Bitmap Fonts, BestTen-DOT, and Fusion Pixel.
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

  unpackPhase = ''
    runHook preUnpack

    unzip -q $src \
      BoutiqueBitmap9x9_1.93.ttf \
      BoutiqueBitmap9x9_Bold_1.93.ttf \
      OFL.txt

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/fancytype \
      BoutiqueBitmap9x9_1.93.ttf \
      BoutiqueBitmap9x9_Bold_1.93.ttf
    install -Dm444 -t $out/share/doc/${pname} OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "精品點陣體 9×9";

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
