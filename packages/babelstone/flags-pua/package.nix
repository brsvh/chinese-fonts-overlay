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

  pname = "babelstone-flags-pua";
  version = "4.13";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Flags PUA Private Use Area colour flag font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Flags.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Flags PUA from BabelStone, a COLR/CPAL colour font
      mapping all BabelStone Flags glyphs directly to Unicode Private Use Area
      code points without requiring OpenType sequence shaping.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-H/bYySNGErRlNU4PQsRhlquD9rFvYX/23OPgmZqi9jo=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneFlagsPUA.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneFlagsPUA.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Flags PUA";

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

      notices = [
        {
          level = "warning";

          text = ''
            本字体整体采用 SIL Open Font License 1.1 发布，但上游页面注明其中包含的澳大利亚原住民旗帜（<1F3F4 200D 1F998>）依据澳大利亚联邦政府版权转让条款仅限非商业用途使用。
          '';

          url = "https://www.babelstone.co.uk/Fonts/Flags.html";
        }
      ];

      styles = [
        "symbol"
      ];

      vendor = "babelstone";
    };
  };
}
