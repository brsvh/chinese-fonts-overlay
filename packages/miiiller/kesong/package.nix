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

  pname = "miiiller-kesong";
  version = "1.501-unstable-2024-04-22";

  meta = {
    description = "Xiangcui Kesong woodblock-inspired Chinese serif font from Miiiller";
    homepage = "https://github.com/Miiiller/Xiangcui-Kesong";
    license = licenses.ofl;

    longDescription = ''
      Provides Xiangcui Kesong from Miiiller, a Chinese serif typeface derived
      from the Source Han series with sharp, antique woodblock-carved stroke
      edges and traditional old-style glyph forms. Supports Simplified and
      Traditional Chinese across over 31,000 glyphs.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-lvz7P+XQxQEfAUuj/aTmER69c5Gq3xT6JtsnVWkzDUU=";
    name = "XiangcuiKesong.ttf";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Kesong/c49b2946c48a7b27b087800d2190cd7fc43363b8/%E9%A6%99%E8%90%83%E5%88%BB%E5%AE%8B%EF%BC%88%E7%9B%AE%E5%89%8D%E6%9C%80%E6%96%B0%E7%89%88%EF%BC%89.ttf";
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
      "$out/share/fonts/truetype/miiiller/XiangcuiKesong.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "香萃刻宋";
      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "bin"
        "br"
        "ch"
        "cmn"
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
        "gn"
        "gv"
        "hak"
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
        "ja"
        "ki"
        "kj"
        "kum"
        "kwm"
        "la"
        "lb"
        "li"
        "lij"
        "lzh"
        "mg"
        "mhr"
        "miq"
        "mjw"
        "ms"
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
        "zh-sg"
        "zh-tw"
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
