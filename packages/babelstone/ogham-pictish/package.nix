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

  pname = "babelstone-ogham-pictish";
  version = "1.02";

  boldItalicSrc = fetchurl {
    hash = "sha256-b6fAB5Cvtccs2Yo7iXs3MGnlhoUVRZBAD+1uW+fxvjQ=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneOghamPictishBI.ttf";
  };

  boldSrc = fetchurl {
    hash = "sha256-ti0hDkGQpGcU9gZXoXqF0jDA/0P8CG3aPuEjTqY9Ag0=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneOghamPictishB.ttf";
  };

  italicSrc = fetchurl {
    hash = "sha256-3npb+UaAZjyOpJH5er6aMZwOqcB0CKJMSdJUvFaPoIg=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneOghamPictishI.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Ogham Pictish Scottish stone-style Ogham fonts";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Ogham.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Ogham Pictish from BabelStone, a Unicode Ogham font
      family based on Scottish Pictish stone inscriptions. Includes Regular,
      Italic, Bold, and Bold Italic styles.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  regularSrc = fetchurl {
    hash = "sha256-xb9THrVkKh7sy1ylwWHHu5JAjarxL6bcD1f2tnNNjXY=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneOghamPictishR.ttf";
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
    install -Dm444 ${boldSrc} "$fontDir/BabelStoneOghamPictishB.ttf"
    install -Dm444 ${boldItalicSrc} "$fontDir/BabelStoneOghamPictishBI.ttf"
    install -Dm444 ${italicSrc} "$fontDir/BabelStoneOghamPictishI.ttf"
    install -Dm444 ${regularSrc} "$fontDir/BabelStoneOghamPictishR.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Ogham Pictish";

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
