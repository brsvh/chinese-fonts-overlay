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

  pname = "miiiller-dengcusong";
  version = "1.0-unstable-2024-12-29";

  meta = {
    description = "Xiangcui Dengcusong low-contrast screen serif font from Miiiller";
    homepage = "https://github.com/Miiiller/Xiangcui-Dengcusong";
    license = licenses.ofl;

    longDescription = ''
      Provides Xiangcui Dengcusong from Miiiller, an open-source Chinese serif
      typeface with balanced horizontal and vertical stroke proportions and
      softened terminals tuned for both screen reading and print. Primarily
      follows traditional old-style glyph forms across over 25,000 glyphs.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-qXxYifgEzeF70Z5Ekpc26Q8M1MlqwlEghHE1qIhPZrI=";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Dengcusong/e4317ae43be649459fe270ba65a7f844c7f83a8e/XiangcuiDengcusong.ttf";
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
      "$out/share/fonts/truetype/miiiller/XiangcuiDengcusong.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "香萃等粗宋";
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
        "kum"
        "kwm"
        "la"
        "lb"
        "li"
        "lij"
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
        "serif"
        "song"
      ];

      vendor = "miiiller";
    };
  };
}
