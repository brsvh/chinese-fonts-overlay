{
  fetchurl,
  lib,
  stdenvNoCC,
  unzip,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "fontdasu-naisho-moji";
  version = "1.001";

  meta = {
    description = "Naisho Moji retro Japanese katakana display font from FONTDASU";

    homepage = [
      "https://fontdasu.com/658"
    ];

    license = licenses.fontdasu-naisho-moji-license;

    longDescription = ''
      Provides Naisho Moji Regular from FONTDASU (Tadano Bonji), a retro
      Japanese katakana display OpenType font inspired by Showa-era home
      appliance brand logos with bold diagonal strokes, alternate kana
      glyphs, Latin letters, and a small set of custom kanji.

      The FONTDASU Naisho Moji terms permit free personal and commercial
      use across print, web, video, and logo design without reporting.
      Redistributing or reselling the font file and registering trademarks
      with the font are prohibited.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    hash = "sha256-m2ND49gSuGr33EwePIvD5RpRxn68LgniW6vScXNaEko=";
    url = "https://fontdasu.com/download/naishomoji.zip";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/opentype/fontdasu
    install -Dm444 NaishoMoji-Regular.otf "$fontDir/NaishoMoji-Regular.otf"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "ナイショ文字";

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
          level = "warning";

          text = ''
            本字体可免费用于个人与商业用途（广告、印刷、同人志、网页、视频、标志等），无需报备；随包说明禁止字体文件二次分发与转卖，官网另禁止单独出售字体与商标注册。
          '';

          url = "https://fontdasu.com/658";
        }
      ];

      styles = [
        "art"
        "sans"
      ];

      vendor = "fontdasu";
    };
  };

  sourceRoot = ".";
}
