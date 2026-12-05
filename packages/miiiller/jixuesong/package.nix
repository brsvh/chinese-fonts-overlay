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

  pname = "miiiller-jixuesong";
  version = "1.000-unstable-2026-01-25";

  meta = {
    description = "Xiangcui Jixuesong decorative Chinese serif font from Miiiller";
    homepage = "https://github.com/Miiiller/Xiangcui-Jixuesong";
    license = licenses.ofl;

    longDescription = ''
      Provides Xiangcui Jixuesong from Miiiller, an open-source decorative
      Chinese serif typeface derived from Source Han Serif. Distributed as a
      single TrueType weight covering GB2312 characters.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-beW1cn19uSyGEFPsYWe8pMF8c57PZG5M6A8w47esdts=";
    name = "XiangcuiJixuesong-Regular.ttf";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Jixuesong/fb0a2b88a29eda6ef70e91cb39cb49efd64cf6f8/XIANGCUIJIXUESONG%20Regular.ttf";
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

    install -Dm444 "$src" \
      "$out/share/fonts/truetype/miiiller/XiangcuiJixuesong-Regular.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "香萃积雪宋";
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
        "da"
        "de"
        "en"
        "es"
        "eu"
        "fil"
        "fj"
        "fo"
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
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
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
        "serif"
        "song"
      ];

      vendor = "miiiller";
    };
  };
}
