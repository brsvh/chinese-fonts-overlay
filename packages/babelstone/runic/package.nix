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

  pname = "babelstone-runic";
  version = "7.004";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Runic generic Unicode Runic script font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Runic.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Runic from BabelStone, a generic Unicode Runic font
      covering all Unicode 7.0 Runic characters.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-6i5yu4BziCEsir7LL4Bq/16moni1ozfVBrGLMTRTNWE=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneRunic.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneRunic.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Runic";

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
        "sans"
      ];

      vendor = "babelstone";
    };
  };
}
