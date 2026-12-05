{
  fetchurl,
  lib,
  stdenvNoCC,
  unzip,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "oppo-sans-3";
  version = "3.04";

  meta = {
    description = "OPPO Sans 3.0 static Chinese and Latin sans-serif font family";
    homepage = "https://www.coloros.com/article/A00000050/";
    license = licenses.oppo-sans-fonts-license;

    longDescription = ''
      Provides OPPO Sans 3.0 as static TrueType fonts in Regular, Medium,
      and Bold weights covering Simplified Chinese, Latin, and Cyrillic.

      OPPO permits free personal and commercial use of OPPO Sans, while
      prohibiting font modification, sale, and standalone redistribution.
      Unlike OPPO Sans 4.0, the official 3.0 archive does not bundle an
      explicit software-embedding license notice, so embedding is treated
      conservatively as disallowed.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    curlOptsList = [
      "--user-agent"
      "Mozilla/5.0"
      "--referer"
      "https://www.coloros.com/article/A00000050/"
    ];

    hash = "sha256-St4ixR0DRoLEZs7JnY+tlBslQYedT536sX1xh7trag4=";
    url = "https://coloros-website-cn.allawnfs.com/font/OPPOSans3.0.zip";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/oppo
    find . -name 'OPPOSans-*.ttf' -exec install -Dm444 -t "$fontDir" {} +

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "OPPO Sans 3.0";
      languages = [
        "aa"
        "agr"
        "an"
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
        "ny"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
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
        "sma"
        "smj"
        "smn"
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
      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "warning";

          text = ''
            OPPO Sans 3.0 允许个人与企业免费商用，但禁止修改、出售或单独分发字体文件。官方 3.0 压缩包未附带 4.0 中明确允许软件捆绑嵌入的许可全文，因此保守标记为不允许嵌入。
          '';

          url = "https://www.coloros.com/article/A00000050/";
        }
      ];

      styles = [
        "hei"
        "sans"
      ];

      vendor = "oppo";
    };
  };

  sourceRoot = ".";
}
