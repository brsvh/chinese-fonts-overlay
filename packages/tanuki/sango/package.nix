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

  pname = "tanuki-sango";
  version = "1.01";

  meta = {
    description = "Sango Japanese subpixel color display font family from Tanuki Font";
    homepage = "https://tanukifont.com/sango/";
    license = licenses.ofl;

    longDescription = ''
      Provides Sango from Tanukizamurai (Tanuki Font), a Japanese and Latin
      subpixel-inspired color display font family distributed under the SIL
      Open Font License 1.1. Includes OpenType-SVG, COLR/CPAL (with CJK
      supplementary faces), and monochrome fallback TrueType fonts.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-cxoTa0RzrtXA3l1riq0rdmwxCGH94+x+x0Cs1HtnPOQ=";
    url = "https://tanukifont.com/download/Sango_1_01.zip";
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

    fontDir=$out/share/fonts/truetype/tanuki
    docDir=$out/share/doc/${pname}
    install -Dm444 -t "$fontDir" \
      "1 JA/1 SVG/Sango-JA-SVG.ttf" \
      "1 JA/2 COLR-CPAL/Sango-JA-CPAL.ttf" \
      "1 JA/2 COLR-CPAL/Sango-JA-CPAL-CJK-1.ttf" \
      "1 JA/2 COLR-CPAL/Sango-JA-CPAL-CJK-2.ttf" \
      "1 JA/2 COLR-CPAL/Sango-JA-CPAL-CJK-3.ttf" \
      "2 EN/1 SVG/Sango-EN-SVG.ttf" \
      "2 EN/2 COLR-CPAL/Sango-EN-CPAL.ttf" \
      "3 OTHERS/Sango-JA-FALLBACK.ttf"
    install -Dm444 -t "$docDir" readme_sango.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "珊瑚";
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
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tn"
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
        "art"
      ];

      vendor = "tanuki";
    };
  };

  sourceRoot = ".";
}
