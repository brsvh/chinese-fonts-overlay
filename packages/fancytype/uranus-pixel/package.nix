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

  pname = "fancytype-uranus-pixel";
  version = "0.99";

  src = fetchurl {
    hash = "sha256-auE0RpuPjjme21N6YukrTskHTxwojz6mgjgUR4WRSAw=";
    url = "https://github.com/scott0107000/Uranus-Pixel/releases/download/${version}/Uranus_Pixel.zip";
  };

  meta = {
    description = "Uranus Pixel 11px Simplified Chinese bitmap font";
    homepage = "https://github.com/scott0107000/Uranus-Pixel";
    license = licenses.gpl2Only;

    longDescription = ''
      Provides Uranus Pixel 11px, a bold Simplified Chinese pixel font
      from Luke Liu derived from WenQuanYi Bitmap Song covering GB/T
      2312-80 characters without stroke adhesion.

      Licensed under GNU GPL v2 with the WenQuanYi document embedding
      exception.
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

  nativeBuildInputs = [
    unzip
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/fancytype \
      Uranus_Pixel_11Px.ttf
    install -Dm444 -t $out/share/doc/${pname} COPYING.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "天王星像素";

      languages = [
        "agr"
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kum"
        "kwm"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "rn"
        "ru"
        "rw"
        "sel"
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
            本字体继承文泉驿点阵宋体的 GNU GPL v2 许可，并附带允许文档嵌入的例外条款。
          '';

          url = "https://github.com/scott0107000/Uranus-Pixel/blob/0.99/README.md";
        }
      ];

      styles = [
        "art"
        "sans"
      ];

      vendor = "fancytype";
    };
  };
}
