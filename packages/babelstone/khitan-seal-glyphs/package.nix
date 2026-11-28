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

  pname = "babelstone-khitan-seal-glyphs";
  version = "1.004";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Khitan Seal Glyphs PUA Khitan seal-script font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/KhitanSeals.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Khitan Seal Glyphs from BabelStone, a Private Use
      Area font covering individual Khitan Large Script seal-style characters.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-/Oj5jhL6TV8melErHFSnm37v+qr/cTRVou9jkrcHAlA=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneKhitanSealGlyphs.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneKhitanSealGlyphs.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Khitan Seal Glyphs";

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
