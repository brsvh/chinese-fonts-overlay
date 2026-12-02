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

  pname = "yinshui-zhuquefang";
  version = "0.140";

  boldSrc = fetchurl {
    hash = "sha256-Z+bGW3guWZ+Zw8ZbaiVOUawPsPQrIqMDdcSbYJe5HRQ=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/YinshuiZhuqueFang-Bold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-FtV7qnD381M4xYt2fPUYA7lEOMD0C2N9Dill8A6lUac=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/OFL.txt";
  };

  meta = {
    description = "Yinshui ZhuqueFang TrueType Chinese fangsong fonts from CTeX-org";

    homepage = [
      "https://github.com/CTeX-org/yinshui"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Yinshui ZhuqueFang Regular and Bold from CTeX-org, a fallback
      Chinese fangsong family for ctex-kit derived from Zhuque Fangsong 0.212
      with permission from TrionesType for typesetting metric adjustments.
      Raises and slightly enlarges CJK glyphs to align with Yinshui Song,
      separates the midline ellipsis glyph, and synthesizes the Bold weight
      by thickening Regular strokes.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  regularSrc = fetchurl {
    hash = "sha256-idSJIi06zHhQOPdOnFtzWpzZUM+QIkRNjHTcubpwjYY=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/YinshuiZhuqueFang-Regular.ttf";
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
    install -Dm444 ${boldSrc} "$fontDir/YinshuiZhuqueFang-Bold.ttf"
    install -Dm444 ${regularSrc} "$fontDir/YinshuiZhuqueFang-Regular.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "饮水朱雀仿宋";

      languages = [
        "aa"
        "agr"
        "an"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "ba"
        "be"
        "bem"
        "bg"
        "bi"
        "bin"
        "br"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "chm"
        "co"
        "crh"
        "cs"
        "csb"
        "cv"
        "cy"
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
        "haw"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "ig"
        "ik"
        "io"
        "is"
        "it"
        "kaa"
        "ki"
        "kj"
        "kk"
        "kl"
        "ku-am"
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
        "lt"
        "lv"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "miq"
        "mjw"
        "mk"
        "mn-mn"
        "mo"
        "ms"
        "mt"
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
        "sah"
        "sc"
        "se"
        "sel"
        "sg"
        "sgs"
        "sh"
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
        "tg"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "tt"
        "ty"
        "tyv"
        "uk"
        "unm"
        "uz"
        "vi"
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

      notices = [
        {
          level = "note";

          text = ''
            当前 v0.140 为面向 CTAN 正式发布前的预发布版（公测版），底本朱雀仿宋 0.212 亦为预发布版。CTeX-org 已于 2026 年 11 月征得璇玑造字同意对中文字形位置与字面大小及居中省略号（U+22EF）作排版调整；Bold 字重由常规体均匀加粗笔画合成，并非独立设计的粗体。
          '';

          url = "https://github.com/CTeX-org/yinshui#%E8%AE%B8%E5%8F%AF%E8%AF%81";
        }
      ];

      styles = [
        "fangsong"
        "serif"
      ];

      vendor = "ctex";
    };
  };
}
