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

  pname = "maoken-tangyuan";
  version = "0.12-beta";

  src = fetchurl {
    hash = "sha256-ZOrvf/+6KXSHSah6e2KHwGqe/ACpYw4mg32zkqBE9V8=";
    url = "https://github.com/NightFurySL2001/TangYuan-font/releases/download/v0.12beta/MaoKenTangYuan-beta0.12-20210702.zip";
  };

  meta = {
    description = "MaoKen TangYuan Simplified Chinese rounded font";
    homepage = "https://github.com/NightFurySL2001/TangYuan-font";
    license = licenses.ofl;

    longDescription = ''
      Provides MaoKen TangYuan (beta 0.12), a Simplified Chinese rounded
      sans-serif font derived from jf open huninn by NightFurySL2001 and
      Maoken Fonts.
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

    install -Dm444 -t $out/share/fonts/truetype/maoken \
      MaoKenTangYuan-beta0.12-20210702.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "猫啃网糖圆体";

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

      styles = [
        "rounded"
        "sans"
      ];

      vendor = "maoken";
    };
  };
}
