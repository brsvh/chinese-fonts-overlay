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

  pname = "tanuki-yusei-magic";
  version = "1.200-unstable-2024-10-31";

  meta = {
    description = "Yusei Magic open-source marker handwriting Japanese font from Tanuki Font";

    homepage = [
      "https://github.com/tanukifont/YuseiMagic"
      "https://tanukifont.com/"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Yusei Magic from Tanukizamurai (Tanuki Font), an open-source
      marker-pen Japanese handwriting typeface created with Google Fonts
      support as a modernized SIL OFL successor to Tanuki Permanent Marker.
      Covers Google Latin Core, hiragana, katakana, and JIS level 1, level 2,
      and IBM extended kanji.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-ggmGFfOe2dpqjMxnS5AG5Jxw3Vt3WnoWl/a+3SLOJaI=";
    url = "https://raw.githubusercontent.com/tanukifont/YuseiMagic/d622b0ea84059a411a1344bd2f948d9e0df92a1b/fonts/ttf/YuseiMagic-Regular.ttf";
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
      "$out/share/fonts/truetype/tanuki/YuseiMagic-Regular.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Yusei Magic";
      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "br"
        "ch"
        "co"
        "cy"
        "da"
        "de"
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
        "ht"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "ja"
        "kj"
        "kwm"
        "lb"
        "li"
        "lij"
        "mfe"
        "mg"
        "mjw"
        "ms"
        "nb"
        "nds"
        "ng"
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
        "pt"
        "rm"
        "rn"
        "rw"
        "sc"
        "sg"
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tn"
        "to"
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "xh"
        "yap"
        "yuw"
        "za"
        "zu"
      ];
      licenseCost = "free";

      styles = [
        "handwritten"
      ];

      vendor = "tanuki";
    };
  };
}
