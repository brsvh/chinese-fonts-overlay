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

  pname = "babelstone-erjian-2";
  version = "1.1.12";

  meta = {
    description = "BabelStone Erjian 2 Table 1 and 2 second-stage simplified Chinese font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Erjian.html"
    ];

    license = licenses.arphicpl;

    longDescription = ''
      Provides BabelStone Erjian 2 from BabelStone, a Song/Ming-style Chinese
      font implementing Table 1 and Table 2 glyphs from the withdrawn 1977 Draft
      Plan for the Second Stage of the Simplification of Chinese Characters,
      released under the original 1999 Arphic Public License.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-GsdyyVNEnSh20B/LHaJMvFLUkRZL3qcwnk2x/1e5Csc=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneErjian2.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneErjian2.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Erjian 2";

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
          level = "note";

          text = ''
            本字体呈现 1977 年《第二次汉字简化方案（草案）》中的已废止二简字形，不适用于遵循现行规范汉字标准的正式出版或教育场合。
          '';

          url = "https://www.babelstone.co.uk/Fonts/Erjian.html";
        }
      ];

      styles = [
        "serif"
        "song"
      ];

      vendor = "babelstone";
    };
  };
}
