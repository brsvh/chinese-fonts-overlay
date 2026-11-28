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

  pname = "babelstone-khitan-large-glyphs";
  version = "1.012";

  meta = {
    description = "BabelStone Khitan Large Glyphs PUA Khitan Large Script font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/KhitanLarge.html"
    ];

    license =
      licenses.babelstone-free-non-resale-license;

    longDescription = ''
      Provides BabelStone Khitan Large Glyphs from BabelStone, a Private Use
      Area font covering Khitan Large Script glyphs. Free for personal and
      commercial use and redistribution, provided the font is not sold on its
      own.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-9ZDQSiWow7SDJQRild+RftKa4C35Cr5vb7R+ILZKpUg=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneKhitanLargeGlyphs.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneKhitanLargeGlyphs.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Khitan Large Glyphs";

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

          url = "https://www.babelstone.co.uk/Fonts/KhitanLarge.html";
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
