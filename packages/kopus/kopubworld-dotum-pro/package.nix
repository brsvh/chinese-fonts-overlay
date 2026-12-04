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

  pname = "kopubworld-dotum-pro";
  version = "1.1.2";

  licenseSrc = fetchurl {
    hash = "sha256-iYOHlWLBQ0iTbORcytVd6LbVz1RlSZn01GvWhOgvuYI=";
    name = "kopub-license.pdf";
    url = "https://www.kopus.org/wp-content/uploads/2021/04/%EC%84%9C%EC%B2%B4_%EB%9D%BC%EC%9D%B4%EC%84%A0%EC%8A%A4.pdf";
  };

  meta = {
    description = "KoPubWorld Dotum Pro multilingual Korean sans-serif OpenType font family from KOPUS";

    homepage = [
      "https://www.kopus.org/biz-electronic-font2/"
    ];

    license = licenses.kopus-kopub-font-license;

    longDescription = ''
      Provides KoPubWorld Dotum Pro in Light, Medium, and Bold OpenType CFF
      weights, a multilingual Korean sans-serif font family published by the
      Korea Publishers Society and designed by Fontrix for electronic and
      print publishing, extending KoPub with archaic Hangul, extended hanja,
      Japanese, Latin, Cyrillic, Hebrew, Arabic, and Devanagari scripts.

      The Ministry of Culture, Sports and Tourism and Korea Publishers Society
      KoPub and KoPubWorld Font License permits free personal and commercial
      use, but the KOPUS website requires usage registration before use and
      separate approval for server-hosted web or in-program embedding and font
      modification, and prohibits paid sale of the font files. Because of the
      registration requirement, this package is marked non-redistributable.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    hash = "sha256-95pww0dGDI5yoaPf/YPm9qanojmoASFTkz7wJiUPsfY=";
    url = "https://www.kopus.org/wp-content/uploads/2026/04/KOPUBWORLD_OTF_FONTS2026.zip";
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

    fontDir=$out/share/fonts/opentype/kopus
    docDir=$out/share/doc/${pname}

    install -Dm444 -t "$fontDir" \
      "KoPubWorld Dotum_Pro Light.otf" \
      "KoPubWorld Dotum_Pro Medium.otf" \
      "KoPubWorld Dotum_Pro Bold.otf"
    install -Dm444 ${licenseSrc} "$docDir/license.pdf"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "KoPubWorld 돋움체 Pro";

      languages = [
        "aa"
        "ab"
        "af"
        "agr"
        "an"
        "anp"
        "ar"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "az-ir"
        "ba"
        "be"
        "bem"
        "ber-dz"
        "bg"
        "bh"
        "bhb"
        "bho"
        "bi"
        "bm"
        "br"
        "brx"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "chm"
        "ckb"
        "co"
        "crh"
        "cs"
        "csb"
        "cu"
        "cv"
        "cy"
        "da"
        "de"
        "doi"
        "dsb"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fa"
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
        "he"
        "hi"
        "hif"
        "hne"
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
        "kab"
        "ki"
        "kj"
        "kk"
        "kl"
        "ko"
        "kok"
        "kr"
        "ks"
        "ku-am"
        "ku-iq"
        "ku-ir"
        "ku-tr"
        "kum"
        "kv"
        "kw"
        "kwm"
        "ky"
        "la"
        "lah"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "mag"
        "mai"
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
        "mr"
        "ms"
        "mt"
        "na"
        "nb"
        "nds"
        "ne"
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
        "ota"
        "pa-pk"
        "pap-an"
        "pap-aw"
        "pl"
        "ps-af"
        "ps-pk"
        "pt"
        "raj"
        "rif"
        "rm"
        "rn"
        "ro"
        "ru"
        "rw"
        "sa"
        "sah"
        "sc"
        "sco"
        "sd"
        "se"
        "sel"
        "sg"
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
        "the"
        "tk"
        "tn"
        "tpi"
        "tr"
        "ts"
        "tt"
        "tyv"
        "ug"
        "uk"
        "unm"
        "ur"
        "uz"
        "ve"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
        "xh"
        "yap"
        "yi"
        "yuw"
        "za"
        "zu"
      ];

      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "warning";

          text = ''
            韩国出版人会议官网要求使用者先通过「사용 등록하기（使用登记）」提交使用信息后方可免费使用（含商用），因此本包保守标记为不可再分发且不进入公开二进制缓存；官网另规定在服务器搭载用于 Web 服务或程序内服务嵌入，以及未经事先批准修改字体，均需另行审批。
          '';

          url = "https://www.kopus.org/biz-electronic-font2/";
        }
        {
          level = "note";

          text = ''
            《KoPub／KoPubWorld 字体许可条款》由韩国文化体育观光部与韩国出版人会议共同享有著作权，禁止未经同意有偿销售字体本身，修改版不得擅自使用「KoPub」「KoPubWorld」名称，分发须沿用原许可并告知条款（以韩文原文为准）；官网另注明使用本字体的作品可能用于字体宣传，如不希望展示可联系发行方。
          '';

          url = "https://www.kopus.org/wp-content/uploads/2021/04/%EC%84%9C%EC%B2%B4_%EB%9D%BC%EC%9D%B4%EC%84%A0%EC%8A%A4.pdf";
        }
      ];

      styles = [
        "hei"
        "sans"
      ];

      vendor = "kopus";
    };
  };

  sourceRoot = ".";
}
