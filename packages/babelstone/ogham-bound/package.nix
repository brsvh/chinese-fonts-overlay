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

  pname = "babelstone-ogham-bound";
  version = "2.02";

  italicSrc = fetchurl {
    hash = "sha256-HjSaRl6YVrghFasnIgg6rSLLvQQLBNNk2oVoetPvE10=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneOghamBoundI.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Ogham Bound connected-stroke Ogham script fonts";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Ogham.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Ogham Bound from BabelStone, a bound-stroke Unicode
      Ogham script font family with Regular and Italic styles.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  regularSrc = fetchurl {
    hash = "sha256-CXcZN95dLFVsLp31ffxHe4v0VIV/zi2HK0bAb3GkBuU=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneOghamBoundR.ttf";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/babelstone
    docDir=$out/share/doc/${pname}
    install -Dm444 ${italicSrc} "$fontDir/BabelStoneOghamBoundI.ttf"
    install -Dm444 ${regularSrc} "$fontDir/BabelStoneOghamBoundR.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Ogham Bound";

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
        "pgl"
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
        "sans"
      ];

      vendor = "babelstone";
    };
  };
}
