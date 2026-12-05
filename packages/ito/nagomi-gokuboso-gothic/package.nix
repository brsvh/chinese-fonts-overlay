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

  pname = "ito-nagomi-gokuboso-gothic";
  version = "1.000";

  meta = {
    description = "Nagomi Gokuboso Gothic ultra-light old-style Japanese font from Ito Font";
    homepage = "https://font.websozai.jp/line-font2-mihon.html";
    license =
      licenses.ito-nagomi-gokuboso-gothic-license;

    longDescription = ''
      Provides Nagomi Gokuboso Gothic from Ito Font, an ultra-light Japanese
      sans-serif OpenType font combining narrow old-style proportional kana
      with linear M+ kanji. Intended for horizontal typesetting only.

      Personal and commercial use in logos, print, websites, and video is
      permitted free of charge, but redistributing font data containing the
      original kana designs is prohibited and software embedding is not
      explicitly granted.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    hash = "sha256-XBQSXRf1kLkiZZmqOgTYhImjLxIR+onKenOG6/uhvx0=";
    url = "https://font.websozai.jp/fontdata-8/nagomigokubosogothic.zip";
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

    fontDir=$out/share/fonts/opentype/ito
    docDir=$out/share/doc/${pname}
    install -Dm444 -t "$fontDir" NagomiGokubosoGothic-ExtraLight.otf
    install -Dm444 -t "$docDir" readme.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "なごみ極細ゴシック";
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
        "haw"
        "he"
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
        "ln"
        "lt"
        "lv"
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
        "sco"
        "se"
        "sel"
        "sg"
        "sgs"
        "sh"
        "shs"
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
        "yi"
        "yo"
        "yuw"
        "za"
        "zu"
      ];
      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "warning";

          text = ''
            なごみ極細ゴシック 允许免费用于个人与商业作品（Logo、印刷、网页、影像等），但依假名作者意向禁止再分发包含假名部分的字体数据，亦未明确授予软件嵌入权限；当前仅支持横排。
          '';

          url = "https://font.websozai.jp/line-font2-mihon.html";
        }
      ];

      styles = [
        "hei"
        "sans"
      ];

      vendor = "ito";
    };
  };

  sourceRoot = "nagomigokubosogothic";
}
