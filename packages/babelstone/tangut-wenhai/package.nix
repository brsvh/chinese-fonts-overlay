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

  pname = "babelstone-tangut-wenhai";
  version = "1.002";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Tangut Wenhai Unicode Tangut woodblock scan font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Wenhai.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Tangut Wenhai from BabelStone, a Unicode Tangut font
      covering 3,061 ideographs scanned from the Sea of Writing (Wenhai) rhyme
      dictionary woodblock edition.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-p8IemplEfD/EfEmJtiXofnB6/jj5vqjcqmdqv4Ct2sk=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneTangutWenhai.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneTangutWenhai.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Tangut Wenhai";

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
        "serif"
        "song"
      ];

      vendor = "babelstone";
    };
  };
}
