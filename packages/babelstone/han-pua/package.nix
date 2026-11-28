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

  pname = "babelstone-han-pua";
  version = "1.472";

  meta = {
    description = "BabelStone Han PUA unencoded CJK ideographs companion font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/PUA.html"
    ];

    license = licenses.arphicpl;

    longDescription = ''
      Provides BabelStone Han PUA from BabelStone, a companion Song/Ming font
      containing unencoded CJK ideographs mapped to the Unicode Private Use Area
      that were split out from BabelStone Han starting at version 15.1.3. Released
      under the original 1999 Arphic Public License.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-kucVW9KPVXBEn03HHpu2+pGfZ+8BINT4O1jGG+0+1Nw=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneHanPUA.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneHanPUA.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Han PUA";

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
            本字体收录尚未收入 Unicode 正式码位的私用区（PUA）汉字字形，随 Unicode 新版本发布，已正式编码的字形会逐步迁入 BabelStone Han 并从本字体移除。
          '';

          url = "https://www.babelstone.co.uk/Fonts/PUA.html";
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
