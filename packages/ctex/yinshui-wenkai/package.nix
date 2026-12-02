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

  pname = "yinshui-wenkai";
  version = "0.140";

  boldSrc = fetchurl {
    hash = "sha256-V8XbUajOSdliewOg2LQ5Cn9C8+R6x7J7rX1vy/ndycc=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/YinshuiWenKai-Bold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-FtV7qnD381M4xYt2fPUYA7lEOMD0C2N9Dill8A6lUac=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/OFL.txt";
  };

  meta = {
    description = "Yinshui WenKai TrueType Chinese kai fonts from CTeX-org";

    homepage = [
      "https://github.com/CTeX-org/yinshui"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Yinshui WenKai Regular and Bold from CTeX-org, a fallback
      Chinese kai family for ctex-kit derived from LXGW WenKai GB Lite 1.530.
      Raises and slightly enlarges CJK glyphs to align with Yinshui Song, and
      synthesizes the Bold weight by thickening Regular strokes.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  regularSrc = fetchurl {
    hash = "sha256-y1AL6kFBENFcUUHp/hw9inX7t3n2btBTHFqErWADHq0=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/YinshuiWenKai-Regular.ttf";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/ctex
    docDir=$out/share/doc/${pname}
    install -Dm444 ${boldSrc} "$fontDir/YinshuiWenKai-Bold.ttf"
    install -Dm444 ${regularSrc} "$fontDir/YinshuiWenKai-Regular.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "饮水文楷";

      languages = [
        "aa"
        "af"
        "agr"
        "ak"
        "an"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "be"
        "bem"
        "ber-dz"
        "bg"
        "bi"
        "bin"
        "bm"
        "br"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "cmn"
        "co"
        "crh"
        "cs"
        "csb"
        "cy"
        "da"
        "de"
        "dsb"
        "ee"
        "el"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fat"
        "ff"
        "fi"
        "fil"
        "fj"
        "fo"
        "fr"
        "fur"
        "fy"
        "ga"
        "gd"
        "gl"
        "gn"
        "gv"
        "ha"
        "hak"
        "haw"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "hz"
        "ia"
        "id"
        "ie"
        "ig"
        "ik"
        "io"
        "is"
        "it"
        "ja"
        "kaa"
        "kab"
        "ki"
        "kj"
        "kk"
        "kl"
        "kr"
        "ku-tr"
        "kum"
        "kv"
        "kw"
        "kwm"
        "ky"
        "la"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lis"
        "ln"
        "lt"
        "lv"
        "lzh"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mi"
        "miq"
        "mjw"
        "mk"
        "mn-mn"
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
        "nv"
        "ny"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "qu"
        "quz"
        "rif"
        "rm"
        "rn"
        "ro"
        "ru"
        "rw"
        "sc"
        "sco"
        "se"
        "sel"
        "sg"
        "sgs"
        "sk"
        "sl"
        "sm"
        "sma"
        "smj"
        "smn"
        "sms"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "szl"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "tt"
        "tw"
        "ty"
        "tyv"
        "uk"
        "unm"
        "uz"
        "ve"
        "vi"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
        "xh"
        "yap"
        "yo"
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zh-tw"
        "zu"
      ];

      licenseCost = "free";

      notices = [
        {
          level = "note";

          text = ''
            当前 v0.140 为面向 CTAN 正式发布前的预发布版（公测版）。本字体基于霞鹜文楷 GB 轻便版 1.530 调整中文字形重心与字面大小；Bold 字重由常规体均匀加粗笔画合成，并非独立设计的粗体。
          '';

          url = "https://github.com/CTeX-org/yinshui";
        }
      ];

      styles = [
        "handwritten"
        "kai"
      ];

      vendor = "ctex";
    };
  };
}
