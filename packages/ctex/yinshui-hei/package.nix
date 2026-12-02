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

  pname = "yinshui-hei";
  version = "0.140";

  boldSrc = fetchurl {
    hash = "sha256-eKp0Rv91dji1/OwTd8JdLAp5aBIS56XNKTIcBPbnFEU=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/YinshuiHei-Bold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-FtV7qnD381M4xYt2fPUYA7lEOMD0C2N9Dill8A6lUac=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/OFL.txt";
  };

  meta = {
    description = "Yinshui Hei TrueType Chinese sans-serif fonts from CTeX-org";

    homepage = [
      "https://github.com/CTeX-org/yinshui"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Yinshui Hei Regular and Bold from CTeX-org, a fallback Chinese
      sans-serif family for ctex-kit converted from Source Han Sans SC 2.005
      to unhinted TrueType outlines. Adjusts the em dash and midline ellipsis
      for consistent rendering across TeX engines.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  regularSrc = fetchurl {
    hash = "sha256-v9lbdT6EKwCXvwfCMPUiAhKTc6miNtXQc7f2ri2oL+c=";
    url = "https://github.com/CTeX-org/yinshui/releases/download/v${version}/YinshuiHei-Regular.ttf";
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
    install -Dm444 ${boldSrc} "$fontDir/YinshuiHei-Bold.ttf"
    install -Dm444 ${regularSrc} "$fontDir/YinshuiHei-Regular.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "饮水黑体";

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
        "ja"
        "ki"
        "kj"
        "ko"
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
        "yue"
        "yuw"
        "za"
        "zh-cn"
        "zh-hk"
        "zh-mo"
        "zh-sg"
        "zh-tw"
        "zu"
      ];

      licenseCost = "free";

      notices = [
        {
          level = "note";

          text = ''
            当前 v0.140 为面向 CTAN 正式发布前的预发布版（公测版）。本字体由思源黑体 2.005 转换而来，转为无 hinting 的 TrueType 轮廓以便 pdfLaTeX 等 TeX 引擎嵌入，并调整了破折号（U+2014）与居中省略号（U+22EF）。
          '';

          url = "https://github.com/CTeX-org/yinshui";
        }
      ];

      styles = [
        "hei"
        "sans"
      ];

      vendor = "ctex";
    };
  };
}
