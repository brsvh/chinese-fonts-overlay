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

  pname = "babelstone-khitan-small-seal";
  version = "13.000";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Khitan Small Seal Unicode seal-script font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/KhitanSmallSeal.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Khitan Small Seal from BabelStone, a Unicode font for
      the seal-script style Khitan Small Script characters engraved on the
      eulogy covers of Emperor Daozong and Empress Xuanyi.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-JGrGIpygvl9g9sAcu7r2sDtji0in6b8rBM+3ssNb7yA=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneKhitanSmallSeal.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneKhitanSmallSeal.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Khitan Small Seal";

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
        "cal"
      ];

      vendor = "babelstone";
    };
  };
}
