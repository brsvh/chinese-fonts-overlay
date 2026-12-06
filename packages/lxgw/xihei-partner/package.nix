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

  pname = "lxgw-xihei-partner";
  version = "0-unstable-2026-07-06";
  rev = "d57e84bbb8aea78b60d5c3e88e010e6c91ae8583";

  regularSrc = fetchurl {
    hash = "sha256-gpZjzAj4S/uYusV+VcQxCU5dusvsjt5BVg2qU3adFgY=";
    url = "https://raw.githubusercontent.com/lxgw/XiHeiPartner/${rev}/TTF/XiHeiPartner-Regular.ttf";
  };

  italicSrc = fetchurl {
    hash = "sha256-DijTXJ6LnUEtWt54Lc/RS6R839vOpzEcOStLJ9IvBO0=";
    url = "https://raw.githubusercontent.com/lxgw/XiHeiPartner/${rev}/TTF/XiHeiPartner-Italic.ttf";
  };

  boldSrc = fetchurl {
    hash = "sha256-DgK/xkh52kV0PrEomORZxPpcWLAXrp0XOMV/qEfDwBg=";
    url = "https://raw.githubusercontent.com/lxgw/XiHeiPartner/${rev}/TTF/XiHeiPartner-Bold.ttf";
  };

  boldItalicSrc = fetchurl {
    hash = "sha256-SYxvFj9vOH6pGbyfZFux2DE349aAb2M7mBJ4DpuYzWM=";
    url = "https://raw.githubusercontent.com/lxgw/XiHeiPartner/${rev}/TTF/XiHeiPartner-BoldItalic.ttf";
  };

  monoRegularSrc = fetchurl {
    hash = "sha256-oHjgz5N1kfqmQSQsl5xb7kGDC3yJVYGsQ8m+D7gfR9s=";
    url = "https://raw.githubusercontent.com/lxgw/XiHeiPartner/${rev}/TTF/XiHeiPartnerMono-Regular.ttf";
  };

  monoBoldSrc = fetchurl {
    hash = "sha256-qKqNeMalGyo1woGYKic9tTB3XgSc1SLBbR6YnZHrcIg=";
    url = "https://raw.githubusercontent.com/lxgw/XiHeiPartner/${rev}/TTF/XiHeiPartnerMono-Bold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-J+jeIY3n5Qb/9KTrbEWZN1Dx78ed5sI6uSHApEpdqOc=";
    url = "https://raw.githubusercontent.com/lxgw/XiHeiPartner/${rev}/OFL.txt";
  };

  meta = {
    description = "XiHei Partner companion Latin fonts for LXGW XiHei";
    homepage = "https://github.com/lxgw/XiHeiPartner";
    license = licenses.ofl;

    longDescription = ''
      Provides XiHei Partner and XiHei Partner Mono in Regular and Bold
      styles, static Latin sans-serif fonts extracted from Mona Sans
      with frozen stylistic sets to pair with IPAex Gothic, LXGW Neo
      XiHei, and LXGW XiHei.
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
    version
    ;

  dontUnpack = true;

  srcs = [
    regularSrc
    italicSrc
    boldSrc
    boldItalicSrc
    monoRegularSrc
    monoBoldSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/lxgw
    docDir=$out/share/doc/${pname}
    install -Dm444 ${regularSrc} $fontDir/XiHeiPartner-Regular.ttf
    install -Dm444 ${italicSrc} $fontDir/XiHeiPartner-Italic.ttf
    install -Dm444 ${boldSrc} $fontDir/XiHeiPartner-Bold.ttf
    install -Dm444 ${boldItalicSrc} $fontDir/XiHeiPartner-BoldItalic.ttf
    install -Dm444 ${monoRegularSrc} $fontDir/XiHeiPartnerMono-Regular.ttf
    install -Dm444 ${monoBoldSrc} $fontDir/XiHeiPartnerMono-Bold.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "晰黑伴侣";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "bin"
        "br"
        "bs"
        "ca"
        "ch"
        "co"
        "crh"
        "cs"
        "csb"
        "cy"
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
        "io"
        "is"
        "it"
        "ki"
        "kj"
        "ku-tr"
        "kwm"
        "lb"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "mfe"
        "mg"
        "mh"
        "miq"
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
        "sgs"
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
        "tk"
        "tn"
        "tpi"
        "tr"
        "ts"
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
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "mono"
        "sans"
      ];

      vendor = "lxgw";
    };
  };
}
