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

  pname = "lxgw-fasmart-gothic-tc";
  version = "1.201";

  classicSrc = fetchurl {
    hash = "sha256-/wKE1aYre/DfarCffcqzjMK/ilvQO3BcotNjxqd+6MA=";
    url = "https://github.com/lxgw/LxgwFasmartGothic/releases/download/v${version}/LXGWFasmartGothicCL.ttf";
  };

  modernSrc = fetchurl {
    hash = "sha256-CVhKyxSf1lkCloEOw8m+s0x08d7Fbh/bSm222vN3K9Y=";
    url = "https://github.com/lxgw/LxgwFasmartGothic/releases/download/v${version}/LXGWFasmartGothicMN.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-2vkThtb5pqeOTnNsDAA3XK4wIUrFwdqyR58KBfy2Pt0=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwFasmartGothic/v${version}/license.txt";
  };

  readmeSrc = fetchurl {
    hash = "sha256-yEXG3HbbfhCTAKMJeEbvs7DLaCsHn9t9kYDeNCC0bCI=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwFasmartGothic/v${version}/README.md";
  };

  meta = {
    description = "LXGW Fasmart Gothic Traditional Chinese CL and MN sans-serif fonts";
    homepage = "https://github.com/lxgw/LxgwFasmartGothic";
    license = licenses.lxgw-fasmart-gothic-license;

    longDescription = ''
      Provides the Classic (CL) and Modern (MN) Traditional Chinese
      variants of LXGW Fasmart Gothic, a condensed sans-serif family
      derived from 03SmartFontUI and LXGW XiHei.

      The LXGW Fasmart Gothic license combines IPA Font License 1.0
      with FLOP DESIGN terms for 03SmartFontUI kana glyphs, which
      permit free commercial print and media use but forbid embedding
      into applications, games, software, or webfont servers and
      restrict redistribution without a separate commercial kit.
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
    version
    ;

  dontUnpack = true;

  srcs = [
    classicSrc
    modernSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/lxgw
    docDir=$out/share/doc/${pname}
    install -Dm444 ${classicSrc} $fontDir/LXGWFasmartGothicCL.ttf
    install -Dm444 ${modernSrc} $fontDir/LXGWFasmartGothicMN.ttf
    install -Dm444 ${licenseSrc} $docDir/license.txt
    install -Dm444 ${readmeSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "霞鶩尚智黑";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "av"
        "ay"
        "ayc"
        "az-az"
        "ba"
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
        "ff"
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
        "ha"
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
        "ja"
        "kaa"
        "kab"
        "ki"
        "kj"
        "kk"
        "kl"
        "kr"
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
        "lis"
        "ln"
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
        "ny"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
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
        "sh"
        "sk"
        "sl"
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
        "tpi"
        "tr"
        "ts"
        "tt"
        "tyv"
        "uk"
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
        "yo"
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "warning";

          text = ''
            本字体衍生自 IPAex Gothic 与 FLOP DESIGN「03スマートフォントUI」。除须遵守 IPA 1.0 衍生字体再分发要求外，FLOP DESIGN 声明假名设计版权归其所有，禁止用于 APP、游戏、程序嵌入或作为 Webfont 上传至服务器，亦禁止有偿公开、出售或可提取再分发；嵌入用途需另向 FLOP DESIGN 购买授权套件。
          '';

          url = "https://github.com/lxgw/LxgwFasmartGothic/blob/v1.201/README.md#%E6%8E%88%E6%9D%83%E4%BF%A1%E6%81%AF";
        }
      ];

      styles = [
        "hei"
        "sans"
      ];

      vendor = "lxgw";
    };
  };
}
