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

  pname = "tanuki-coral-pixels";
  version = "1.000-unstable-2025-03-22";

  meta = {
    description = "Coral Pixels subpixel color pixel display font from Tanuki Font";

    homepage = [
      "https://github.com/tanukifont/Coral-Pixels"
      "https://tanukifont.com/"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Coral Pixels from Tanukizamurai (Tanuki Font), a subpixel-inspired
      color pixel display typeface for Latin scripts released under the SIL
      Open Font License 1.1.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-SS7LW3VSZdBuWebgXiOb18iqD9+cYZVfXloceR2R46Y=";
    url = "https://raw.githubusercontent.com/tanukifont/Coral-Pixels/2817da74e36af89291ed233f6e2d799554eff991/fonts/ttf/CoralPixels-Regular.ttf";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm444 "$src" \
      "$out/share/fonts/truetype/tanuki/CoralPixels-Regular.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Coral Pixels";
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
        "mjw"
        "ms"
        "mt"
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
        "art"
      ];

      vendor = "tanuki";
    };
  };
}
