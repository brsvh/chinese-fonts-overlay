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

  pname = "lxgw-bright-tc";
  version = "26.10.22";

  src = fetchurl {
    hash = "sha256-BK4aCOFDdLrfzn4oSAYVPENBUsvhm1JLDJIoCm2VNBM=";
    url = "https://github.com/lxgw/LxgwBright/releases/download/${version}/LXGWBrightTC.7z";
  };

  licenseSrc = fetchurl {
    hash = "sha256-9/vY/KwL7ty5HWYRfPVGVoFkjPxK3AfEZjN57sFbe74=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwBright/${version}/OFL.txt";
  };

  meta = {
    description = "LXGW Bright TC merged Ysabeau and WenKai font family";
    homepage = "https://github.com/lxgw/LxgwBright";
    license = licenses.ofl;

    longDescription = ''
      Provides LXGW Bright TC in Light, Regular, and Medium upright and
      italic styles, a merged font family combining Ysabeau Office with Traditional Chinese LXGW WenKai TC.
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

    install -Dm444 -t $out/share/fonts/truetype/lxgw \
      LXGWBrightTC/LXGWBrightTC-Italic.ttf \
      LXGWBrightTC/LXGWBrightTC-Light.ttf \
      LXGWBrightTC/LXGWBrightTC-LightItalic.ttf \
      LXGWBrightTC/LXGWBrightTC-Medium.ttf \
      LXGWBrightTC/LXGWBrightTC-MediumItalic.ttf \
      LXGWBrightTC/LXGWBrightTC-Regular.ttf
    install -Dm444 ${licenseSrc} $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "LXGW Bright TC";

      languages = [
        "aa"
        "ab"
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
        "cmn"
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
        "sah"
        "sc"
        "sco"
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

      styles = [
        "handwritten"
        "kai"
        "sans"
      ];

      vendor = "lxgw";
    };
  };
}
