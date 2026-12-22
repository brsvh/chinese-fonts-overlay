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

  pname = "douyu-font";
  version = "2.0";

  src = fetchurl {
    hash = "sha256-TrSkh69OzKzBtjmP4osoS7m07PP0SQxYx5X1fZtJ+jg=";
    url = "https://sta-op.douyucdn.cn/front-publish/static-master/fontDownloadPage/douyuFont.ttf";
  };

  meta = {
    description = "DouYu ZhuiGuangTi 2.0 Simplified Chinese display TrueType font";
    homepage = "https://www.douyu.com/topic/douyuZGT";
    license = licenses.douyu-font-license;

    longDescription = ''
      Provides DouYu Font 2.0 (DOUYUFont), a bold slanted Simplified Chinese
      display sans-serif typeface published by DouYu.

      The DouYu Font terms allow free personal and commercial use, but
      prohibit trademark registration, imitating, modifying, or creating
      derivative works, providing alternative download channels, selling or
      renting the font for profit, and unlawful use.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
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

    install -Dm444 ${src} \
      $out/share/fonts/truetype/douyu/douyuFont.ttf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "斗鱼追光体";
      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "ay"
        "ayc"
        "az-az"
        "bem"
        "bi"
        "br"
        "bs"
        "ca"
        "ch"
        "co"
        "crh"
        "cs"
        "csb"
        "da"
        "de"
        "dsb"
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
        "ki"
        "kj"
        "kl"
        "ku-tr"
        "kwm"
        "la"
        "lb"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "mfe"
        "mg"
        "mh"
        "mjw"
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
        "ny"
        "oc"
        "om"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "rm"
        "rn"
        "ro"
        "rw"
        "sc"
        "se"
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
        "zh-sg"
        "zu"
      ];
      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "note";

          text = ''
            斗鱼追光体 2.0 允许个人和企业免费用于商业用途，但须遵守斗鱼官方使用规范：不得用于商标注册，不得对字体进行仿制、修改或二次开发，不得对外提供其他下载渠道，不得以出售、出租等方式牟利，且不得用于违法用途。
          '';

          url = "https://www.douyu.com/topic/douyuZGT";
        }
      ];

      styles = [
        "art"
        "hei"
        "sans"
      ];

      vendor = "douyu";
    };
  };
}
