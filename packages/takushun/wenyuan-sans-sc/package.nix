{
  fetchurl,
  lib,
  p7zip,
  stdenvNoCC,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "takushun-wenyuan-sans-sc";
  version = "1.110";

  src = fetchurl {
    hash = "sha256-oVH04BxLBYbhNNrrLTFCDmqbU4jd5c6cy6V3pmJeeG8=";
    url = "https://github.com/takushun-wu/WenYuanFonts/releases/download/v${version}/WenYuanSansSC-OTF.7z";
  };

  licenseSrc = fetchurl {
    hash = "sha256-wUnmnS5XjpTj+43Zbg9od1f70ApjYD0KiXnsSSN8+L4=";
    url = "https://raw.githubusercontent.com/takushun-wu/WenYuanFonts/v${version}/LICENSE.md";
  };

  meta = {
    description = "WenYuan Sans SC Simplified Chinese font family";
    homepage = "https://github.com/takushun-wu/WenYuanFonts";
    license = licenses.ofl;

    longDescription = ''
      Provides WenYuan Sans SC, a Simplified Chinese sans-serif font
      family derived from Source Han Sans with GB 18030-2022 Level 2
      mainland glyph standards in four widths and seven weights.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  nativeBuildInputs = [
    p7zip
  ];

  unpackPhase = ''
    runHook preUnpack

    7z x $src

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/opentype/takushun \
      WenYuanSansSC-Bold.otf \
      WenYuanSansSC-Cond.otf \
      WenYuanSansSC-CondBold.otf \
      WenYuanSansSC-CondHeavy.otf \
      WenYuanSansSC-CondLight.otf \
      WenYuanSansSC-CondMedium.otf \
      WenYuanSansSC-CondSemiBold.otf \
      WenYuanSansSC-CondThin.otf \
      WenYuanSansSC-ExCond.otf \
      WenYuanSansSC-ExCondBold.otf \
      WenYuanSansSC-ExCondHeavy.otf \
      WenYuanSansSC-ExCondLight.otf \
      WenYuanSansSC-ExCondMedium.otf \
      WenYuanSansSC-ExCondSemiBold.otf \
      WenYuanSansSC-ExCondThin.otf \
      WenYuanSansSC-Heavy.otf \
      WenYuanSansSC-Light.otf \
      WenYuanSansSC-Medium.otf \
      WenYuanSansSC-Regular.otf \
      WenYuanSansSC-SemiBold.otf \
      WenYuanSansSC-SmCond.otf \
      WenYuanSansSC-SmCondBold.otf \
      WenYuanSansSC-SmCondHeavy.otf \
      WenYuanSansSC-SmCondLight.otf \
      WenYuanSansSC-SmCondMedium.otf \
      WenYuanSansSC-SmCondSemiBold.otf \
      WenYuanSansSC-SmCondThin.otf \
      WenYuanSansSC-Thin.otf
    install -Dm444 ${licenseSrc} $out/share/doc/${pname}/LICENSE.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "文渊黑体";

      languages = [
        "aa"
        "agr"
        "an"
        "av"
        "ay"
        "ayc"
        "be"
        "bem"
        "bg"
        "bi"
        "br"
        "bs"
        "bua"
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
        "el"
        "en"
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
        "hak"
        "haw"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "ik"
        "io"
        "is"
        "it"
        "kaa"
        "kj"
        "kk"
        "ku-tr"
        "kum"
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
        "lzh"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mjw"
        "mn-mn"
        "mo"
        "ms"
        "mt"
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
        "rm"
        "rn"
        "ro"
        "ru"
        "rw"
        "sc"
        "sel"
        "sg"
        "sgs"
        "sk"
        "sl"
        "sm"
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
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
        "xh"
        "yap"
        "yue"
        "yuw"
        "za"
        "zh-cn"
        "zh-hk"
        "zh-mo"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "hei"
        "sans"
      ];

      vendor = "takushun";
    };
  };
}
