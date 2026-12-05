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

  pname = "miiiller-zerohei";
  version = "2.000-unstable-2024-12-19";

  meta = {
    description = "Xiangcui ZeroHei fractured display sans-serif font from Miiiller";
    homepage = "https://github.com/Miiiller/Xiangcui-ZeroHei";
    license = licenses.ofl;

    longDescription = ''
      Provides Xiangcui ZeroHei from Miiiller, a Simplified Chinese extension
      of the Japanese ZeroGothic typeface based on Source Han Sans Heavy,
      featuring jagged ice-crack cuts and distorted heavy strokes for
      high-impact display use.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-7hhpr0lcDiXuStq0dGsk/7oLNQiV4a13Nue1wWwMTJI=";
    name = "XiangcuiZeroHei-2.0.ttf";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-ZeroHei/11a53413acb56f4c41bad22ae9a0711c838c2109/%E9%A6%99%E8%90%83%E9%9B%B6%E5%BA%A6%E9%BB%912.0.ttf";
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
      "$out/share/fonts/truetype/miiiller/XiangcuiZeroHei-2.0.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "香萃零度黑";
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
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "to"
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
        "hei"
        "sans"
      ];

      vendor = "miiiller";
    };
  };
}
