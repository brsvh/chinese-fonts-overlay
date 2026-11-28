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

  pname = "babelstone-tibetan-slim";
  version = "10.011";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Tibetan Slim narrow line-spacing Tibetan font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Tibetan.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Tibetan Slim from BabelStone, a narrow line-spacing
      variant of the BabelStone Tibetan calligraphic Uchen Unicode font.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-5dhokdgfwFJDTqHwOnNTNUrs7m8QNz3UqfNMfKI+vhw=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneTibetanSlim.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneTibetanSlim.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Tibetan Slim";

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
