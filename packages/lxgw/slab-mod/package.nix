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

  pname = "lxgw-slab-mod";
  version = "0-unstable-2026-07-05";
  rev = "1915e6c08e535c4ef4b1e9cda70a704c730c9a9e";

  regularSrc = fetchurl {
    hash = "sha256-TQ8fGqhNroyDmOUNDk9EupcYzVPL/Rtw+S1cf/bPBb8=";
    url = "https://raw.githubusercontent.com/lxgw/SlabMod/${rev}/TTF/SlabMod-Regular.ttf";
  };

  wideSrc = fetchurl {
    hash = "sha256-mewue1PZ7I89N14hjIScdwXiLcbA2+QsPtxj/PxoiRQ=";
    url = "https://raw.githubusercontent.com/lxgw/SlabMod/${rev}/TTF/SlabModWide-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-trBMTlEyw5Is4uozc2uQ06W/g+muRiIsNPm+pA5D/To=";
    url = "https://raw.githubusercontent.com/lxgw/SlabMod/${rev}/OFL.txt";
  };

  meta = {
    description = "SlabMod Latin slab-serif fonts with lining figures and Pinyin";
    homepage = "https://github.com/lxgw/SlabMod";
    license = licenses.ofl;

    longDescription = ''
      Provides SlabMod and SlabMod Wide, Latin slab-serif fonts derived
      from Slabo 13px and 27px with lining figures and GB/T 2312 Hanyu
      Pinyin tone-marked characters for CJK mixed typography.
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
    wideSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/lxgw
    docDir=$out/share/doc/${pname}
    install -Dm444 ${regularSrc} $fontDir/SlabMod-Regular.ttf
    install -Dm444 ${wideSrc} $fontDir/SlabModWide-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "SlabMod";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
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
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "serif"
      ];

      vendor = "lxgw";
    };
  };
}
