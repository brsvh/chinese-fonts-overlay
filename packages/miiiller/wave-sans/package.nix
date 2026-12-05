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

  pname = "miiiller-wave-sans";
  version = "0.920-unstable-2024-03-28";

  meta = {
    description = "Xiangcui Wave Sans lively wavy Chinese display sans font from Miiiller";
    homepage = "https://github.com/Miiiller/Xiangcui-Wave-Sans";
    license = licenses.ofl;

    longDescription = ''
      Provides Xiangcui Wave Sans from Miiiller, a playful Chinese sans-serif
      display typeface derived from Glow Sans with alternating vertical slants
      that create a dynamic wave rhythm across lines of text. Supports
      Simplified and Traditional Chinese in TrueType format.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-cKYMnUtto43eIvyXSQErFwFs9aJaADBsjJND9VO0yjE=";
    name = "XiangcuiWaveSans.ttf";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Wave-Sans/a905d6ce379571846569dc7396c4150b44470e88/%E9%A6%99%E8%90%83%E8%87%AA%E5%9C%A8%E8%88%92%E7%95%85%E9%BB%91.ttf";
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
      "$out/share/fonts/truetype/miiiller/XiangcuiWaveSans.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "香萃自在舒畅黑";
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
        "haw"
        "ho"
        "ht"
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
