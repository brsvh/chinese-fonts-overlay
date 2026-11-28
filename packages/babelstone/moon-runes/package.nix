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

  pname = "babelstone-moon-runes";
  version = "7.001";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Moon Runes Tolkien Hobbit moon runes Unicode font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/MoonRunes.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Moon Runes from BabelStone, a Unicode Runic font
      mapping J. R. R. Tolkien's moon runes from The Hobbit alongside the
      extended Anglo-Saxon futhorc.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-97uobVR3wS0JROQv4m6JojmtWYSiLEQgiatXTHMv02Y=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneMoonRunes.ttf";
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

    fontDir=$out/share/fonts/truetype/babelstone
    docDir=$out/share/doc/${pname}
    install -Dm444 $src "$fontDir/BabelStoneMoonRunes.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Moon Runes";

      languages = [
        "bem"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "sans"
      ];

      vendor = "babelstone";
    };
  };
}
