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

  pname = "buttaiwan-diapro";
  version = "1.200";

  src = fetchurl {
    hash = "sha256-VSr0PU0szuP2mOVmx+0Dz7vKV/wShrysE21lVKbyGu0=";
    url = "https://github.com/ButTaiwan/diapro/releases/download/v${version}/DiaProV1200.zip";
  };

  meta = {
    description = "DiaPro Japanese railway timetable numeral and symbol font";
    homepage = "https://github.com/ButTaiwan/diapro";
    license = licenses.ofl;

    longDescription = ''
      Provides DiaPro Regular and Bold, TrueType fonts from ButTaiwan
      containing numerals and symbols designed for editing Japanese
      railway timetables.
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

    install -Dm444 -t $out/share/fonts/truetype/buttaiwan \
      DiaPro-Regular.ttf \
      DiaPro-Bold.ttf
    install -Dm444 -t $out/share/doc/${pname} OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "DiaPro";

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

      styles = [
        "sans"
        "symbol"
      ];

      vendor = "buttaiwan";
    };
  };
}
