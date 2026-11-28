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

  pname = "babelstone-jurchen-toyo-bunko";
  version = "1.001";

  meta = {
    description = "Jurchen Toyo Bunko PUA scan font from the Tokyo Sino-Jurchen manuscript";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/JurchenScan.html"
    ];

    license =
      licenses.babelstone-free-non-resale-license;

    longDescription = ''
      Provides Jurchen Toyo Bunko from BabelStone, a Private Use Area scan font
      derived from the Sino-Jurchen Vocabulary manuscript held at the Toyo Bunko
      library in Tokyo. Free for personal and commercial use and redistribution,
      provided the font is not sold on its own.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-dFFrZ879Gx4it40ltprSH/G7crsB4iyXyzSI/fAUsiY=";
    url = "https://www.babelstone.co.uk/Fonts/Download/JurchenToyoBunko.ttf";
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
    install -Dm444 $src "$fontDir/JurchenToyoBunko.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Jurchen Toyo Bunko";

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

          url = "https://www.babelstone.co.uk/Fonts/JurchenScan.html";
        }
      ];

      styles = [
        "cal"
        "handwritten"
      ];

      vendor = "babelstone";
    };
  };
}
