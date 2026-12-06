{
  fetchurl,
  lib,
  p7zip,
  stdenvNoCC,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "lxgw-975-hazy-go-sc";
  version = "2.01-SC";

  src = fetchurl {
    hash = "sha256-qv0kDCh4ZJN1kpMpyjypISriMu6uAcp8jP5Ad/WZ9wA=";
    url = "https://github.com/lxgw/975HazyGo/releases/download/v${version}/Lxgw975HazyGoSC-TTFs-2.01.7z";
  };

  licenseSrc = fetchurl {
    hash = "sha256-5WTwbQGOe5W8NZTJahfx1Bhlr0A4w3XnqpdN1p3zhgI=";
    url = "https://raw.githubusercontent.com/lxgw/975HazyGo/v${version}/SIL_Open_Font_License_1.1.txt";
  };

  meta = {
    description = "LXGW 975 HazyGo SC Simplified Chinese softened sans-serif fonts";
    homepage = "https://github.com/lxgw/975HazyGo";
    license = licenses.ofl;

    longDescription = ''
      Provides LXGW 975 HazyGo SC in five weights (200W to 600W), an
      archived Simplified Chinese Source Han Sans derivative with
      softened inner and outer corners for an ink-bleed appearance.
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
    p7zip
  ];

  unpackPhase = ''
    runHook preUnpack

    7z x $src

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/lxgw \
      Lxgw975HazyGoSC-200W.ttf \
      Lxgw975HazyGoSC-300W.ttf \
      Lxgw975HazyGoSC-400W.ttf \
      Lxgw975HazyGoSC-500W.ttf \
      Lxgw975HazyGoSC-600W.ttf
    install -Dm444 ${licenseSrc} $out/share/doc/${pname}/SIL_Open_Font_License_1.1.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "975 朦胧黑体 SC";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "ay"
        "ayc"
        "az-az"
        "bem"
        "bg"
        "bi"
        "bin"
        "br"
        "bs"
        "ca"
        "ch"
        "cmn"
        "co"
        "crh"
        "cs"
        "csb"
        "da"
        "de"
        "dsb"
        "el"
        "en"
        "eo"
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
        "gn"
        "gv"
        "hak"
        "ho"
        "hr"
        "hsb"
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
        "kl"
        "ku-tr"
        "kum"
        "kwm"
        "la"
        "lb"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "lzh"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "miq"
        "mjw"
        "mo"
        "ms"
        "mt"
        "na"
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
        "se"
        "sel"
        "sg"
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
        "szl"
        "tk"
        "tn"
        "tpi"
        "tr"
        "ts"
        "ty"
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
        "hei"
        "rounded"
        "sans"
      ];

      vendor = "lxgw";
    };
  };
}
