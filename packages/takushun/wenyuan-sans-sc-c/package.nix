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

  pname = "takushun-wenyuan-sans-sc-c";
  version = "1.110";

  src = fetchurl {
    hash = "sha256-+dSn1mlkUtopqs5ihj2db0EA6B+0j/C/bHGkoDWP5QQ=";
    url = "https://github.com/takushun-wu/WenYuanFonts/releases/download/v${version}/WenYuanSansSCC-TTF.7z";
  };

  licenseSrc = fetchurl {
    hash = "sha256-wUnmnS5XjpTj+43Zbg9od1f70ApjYD0KiXnsSSN8+L4=";
    url = "https://raw.githubusercontent.com/takushun-wu/WenYuanFonts/v${version}/LICENSE.md";
  };

  meta = {
    description = "WenYuan Sans SC C Simplified Chinese font family";
    homepage = "https://github.com/takushun-wu/WenYuanFonts";
    license = licenses.ofl;

    longDescription = ''
      Provides WenYuan Sans SC C, a compact line-spacing TrueType
      edition of WenYuan Sans SC in four widths and seven weights.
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

    install -Dm444 -t $out/share/fonts/truetype/takushun \
      WenYuanSansSCC-Bold.ttf \
      WenYuanSansSCC-Cond.ttf \
      WenYuanSansSCC-CondBold.ttf \
      WenYuanSansSCC-CondHeavy.ttf \
      WenYuanSansSCC-CondLight.ttf \
      WenYuanSansSCC-CondMedium.ttf \
      WenYuanSansSCC-CondSemiBold.ttf \
      WenYuanSansSCC-CondThin.ttf \
      WenYuanSansSCC-ExCond.ttf \
      WenYuanSansSCC-ExCondBold.ttf \
      WenYuanSansSCC-ExCondHeavy.ttf \
      WenYuanSansSCC-ExCondLight.ttf \
      WenYuanSansSCC-ExCondMedium.ttf \
      WenYuanSansSCC-ExCondSemiBold.ttf \
      WenYuanSansSCC-ExCondThin.ttf \
      WenYuanSansSCC-Heavy.ttf \
      WenYuanSansSCC-Light.ttf \
      WenYuanSansSCC-Medium.ttf \
      WenYuanSansSCC-Regular.ttf \
      WenYuanSansSCC-SemiBold.ttf \
      WenYuanSansSCC-SmCond.ttf \
      WenYuanSansSCC-SmCondBold.ttf \
      WenYuanSansSCC-SmCondHeavy.ttf \
      WenYuanSansSCC-SmCondLight.ttf \
      WenYuanSansSCC-SmCondMedium.ttf \
      WenYuanSansSCC-SmCondSemiBold.ttf \
      WenYuanSansSCC-SmCondThin.ttf \
      WenYuanSansSCC-Thin.ttf
    install -Dm444 ${licenseSrc} $out/share/doc/${pname}/LICENSE.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "文渊黑体 C";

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
