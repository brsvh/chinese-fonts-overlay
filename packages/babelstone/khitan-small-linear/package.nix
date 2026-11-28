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

  pname = "babelstone-khitan-small-linear";
  version = "16.000";

  meta = {
    description = "BabelStone Khitan Small Linear Unicode Khitan Small Script font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/KhitanLinear.html"
    ];

    license =
      licenses.babelstone-free-non-resale-license;

    longDescription = ''
      Provides BabelStone Khitan Small Linear from BabelStone, a Unicode 16.0
      font supporting Khitan Small Script characters in non-clustered linear
      presentation. Free for personal and commercial use and redistribution,
      provided the font is not sold on its own.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-B8d0JNNStRfhiIjQnL5h9yVy+2RTGrCkJOrcqYf86Fk=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneKhitanSmallLinear.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneKhitanSmallLinear.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Khitan Small Linear";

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
        "zkt"
        "zu"
      ];

      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "note";

          text = ''
            上游页面声明本字体可免费用于个人与商业用途，并允许单独或随免费/商业软件包再分发，但禁止将字体文件本身单独售卖，且未明确授予修改字体的权限。
          '';

          url = "https://www.babelstone.co.uk/Fonts/KhitanLinear.html";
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
