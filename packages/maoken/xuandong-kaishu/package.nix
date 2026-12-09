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

  pname = "maoken-xuandong-kaishu";
  version = "0.12";

  src = fetchurl {
    hash = "sha256-s8+139LSyJuhVJKKxaj1ynp+cStwQpLlBJUIRG4Aeds=";
    url = "https://github.com/Skr-ZERO/Xuandong-Kaishu/releases/download/v${version}/XuandongKaishu.otf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-zMKRWJYUEHu+V1notV8mHCEWwh/vxcDyGGlW/tp84aM=";
    url = "https://raw.githubusercontent.com/Skr-ZERO/Xuandong-Kaishu/v${version}/README.md";
  };

  meta = {
    description = "Xuandong Kaishu brush calligraphy Chinese font";
    homepage = "https://github.com/Skr-ZERO/Xuandong-Kaishu";
    license = licenses.ofl;

    longDescription = ''
      Provides Xuandong Kaishu, an improved Simplified Chinese brush
      calligraphy font derived from Ma Shan Zheng with glyph corrections
      and vertical typesetting support by Skr-ZERO.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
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

    fontDir=$out/share/fonts/opentype/maoken
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/XuandongKaishu.otf
    install -Dm444 ${licenseSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "玄冬楷书";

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
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      notices = [
        {
          level = "note";

          text = ''
            上游声明采用 SIL OFL 1.1，并在 README 中附加说明禁止变相收费、禁止用于违反法律法规与公序良俗的场景，且衍生名称不得使用「玄冬」「Xuandong」。
          '';
          url = "https://github.com/Skr-ZERO/Xuandong-Kaishu/blob/v0.12/README.md";
        }
      ];

      styles = [
        "cal"
        "kai"
      ];

      vendor = "maoken";
    };
  };
}
