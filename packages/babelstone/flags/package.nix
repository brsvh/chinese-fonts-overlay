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

  pname = "babelstone-flags";
  version = "4.13";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Flags multicolour COLR/SVG Unicode flag emoji font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Flags.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Flags from BabelStone, a dual COLR/CPAL and SVG
      colour font supporting Unicode Regional Indicator Sequences, Flag Emoji
      Tag Sequences, and ZWJ flag sequences.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-JPyj4EwlfZQadvQ6o/q/rJhUzwjuHS4QTUA4nJIsTLQ=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneFlags.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneFlags.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Flags";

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
