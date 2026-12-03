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

  pname = "shippori-antique";
  rev = "5653d23ee96e457921b2dbec7692e8e5d243e5fe";
  version = "2.001";

  licenseSrc = fetchurl {
    hash = "sha256-mtYpUV+2LfwqgxGHsmC7U7T8rhSU3Uy5TCsw2iRm2lE=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiAntique/${rev}/OFL.txt";
  };

  meta = {
    description = "Shippori Antique Japanese comic dialogue font from FONTDASU";

    homepage = [
      "https://fontdasu.com/1460"
      "https://github.com/fontdasu/ShipporiAntique"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Shippori Antique Regular from FONTDASU (Tadano Bonji), a
      traditional Japanese antique typeface designed for manga dialogue and
      picture books that pairs bold Mincho-derived kana with gothic kanji
      from GenSeki Gothic.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-uI/VE4x3wTWUBgUXhtRciKs04gQMbfo4XwCk4X7aq1I=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiAntique/${rev}/fonts/ttf/ShipporiAntique-Regular.ttf";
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

    fontDir=$out/share/fonts/truetype/fontdasu
    docDir=$out/share/doc/${pname}
    install -Dm444 $src "$fontDir/ShipporiAntique-Regular.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "しっぽりアンチック";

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
        "da"
        "de"
        "en"
        "es"
        "eu"
        "fil"
        "fj"
        "fo"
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
        "to"
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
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
        "hei"
        "sans"
        "serif"
      ];

      vendor = "fontdasu";
    };
  };
}
