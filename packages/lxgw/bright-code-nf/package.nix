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

  pname = "lxgw-bright-code-nf";
  version = "26.10.22";

  src = fetchurl {
    hash = "sha256-XkUqlN7XmRVhuK8c81OaEFjYcAFBbS6joV1gj+wxbRk=";
    url = "https://github.com/lxgw/LxgwBright-Code/releases/download/${version}/LxgwBrightCodeNF.7z";
  };

  licenseSrc = fetchurl {
    hash = "sha256-TqxMtsO5LDmoU+ZLQsCqn9JHanaNYs74s7fBWERlHBU=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwBright-Code/${version}/OFL.txt";
  };

  meta = {
    description = "LXGW Bright Code NF monospaced programming font family";
    homepage = "https://github.com/lxgw/LxgwBright-Code";
    license = licenses.ofl;

    longDescription = ''
      Provides LXGW Bright Code NF in ExtraLight, Light, and Regular upright and
      italic styles, a monospaced coding font family combining Monaspace Argon, LXGW WenKai Lite, and Nerd Font icons.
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
      LxgwBrightCodeNF/LXGWBrightCodeNF-ExtraLight.ttf \
      LxgwBrightCodeNF/LXGWBrightCodeNF-ExtraLightItalic.ttf \
      LxgwBrightCodeNF/LXGWBrightCodeNF-Italic.ttf \
      LxgwBrightCodeNF/LXGWBrightCodeNF-Light.ttf \
      LxgwBrightCodeNF/LXGWBrightCodeNF-LightItalic.ttf \
      LxgwBrightCodeNF/LXGWBrightCodeNF-Regular.ttf
    install -Dm444 ${licenseSrc} $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "LXGW Bright Code NF";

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
        "cmn"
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
        "sc"
        "sco"
        "se"
        "sel"
        "sg"
        "sgs"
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
        "mono"
        "sans"
        "symbol"
      ];

      vendor = "lxgw";
    };
  };
}
