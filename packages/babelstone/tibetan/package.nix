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

  pname = "babelstone-tibetan";
  version = "10.011";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Tibetan calligraphic Uchen Unicode font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Tibetan.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Tibetan from BabelStone, a Bhutanese calligraphic
      Uchen Tibetan Unicode font extending Jomolhari with expanded Unicode
      Tibetan block coverage and OpenType shaping.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-Z5G6s5Gd+xbekiOBe0DjeG/VZ0J6d3kOyxe07+Zvpmc=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneTibetan.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneTibetan.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Tibetan";

      languages = [
        "bem"
        "bo"
        "dz"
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
        "cal"
      ];

      vendor = "babelstone";
    };
  };
}
