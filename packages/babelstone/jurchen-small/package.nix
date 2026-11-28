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

  pname = "babelstone-jurchen-small";
  version = "1.000";

  meta = {
    description = "Jurchen Small PUA font reproducing the Chengde paizi inscription";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/JurchenSmall.html"
    ];

    license =
      licenses.babelstone-free-non-resale-license;

    longDescription = ''
      Provides Jurchen Small from BabelStone, a Private Use Area font
      reproducing the Jurchen small script characters inscribed on gold and
      silver paizi travel passes found at Chengde. Free for personal and
      commercial use and redistribution, provided the font is not sold on its
      own.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-+/vs+vtCR9PkigJdHfh5NlL41vCcfUWTw/2OMtCPkY0=";
    url = "https://www.babelstone.co.uk/Fonts/Download/JurchenSmall.ttf";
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
    install -Dm444 $src "$fontDir/JurchenSmall.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Jurchen Small";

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

      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "note";

          text = ''
            上游页面声明本字体可免费用于个人与商业用途，并允许单独或随免费/商业软件包再分发，但禁止将字体文件本身单独售卖，且未明确授予修改字体的权限。
          '';

          url = "https://www.babelstone.co.uk/Fonts/JurchenSmall.html";
        }
      ];

      styles = [
        "art"
        "sans"
      ];

      vendor = "babelstone";
    };
  };
}
