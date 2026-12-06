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

  pname = "fancytype-fashion-bitmap-16";
  version = "0.092";

  src = fetchurl {
    hash = "sha256-MVQAnKq+A+GBlHRp9U7jyiIktEkSIQKyhszwLLTLUhU=";
    url = "https://github.com/scott0107000/FashionBitmap16/releases/download/${version}/FashionBitmap16_${version}.zip";
  };

  meta = {
    description = "FashionBitmap 16 Traditional Chinese decorative pixel font";
    homepage = "https://github.com/scott0107000/FashionBitmap16";
    license = licenses.ofl;

    longDescription = ''
      Provides FashionBitmap 16, a 16-pixel decorative Chinese bitmap
      font from Luke Liu (Fancytype Foundry) derived from KH Dot
      Kabutochou 16 with Traditional Chinese glyph adaptations.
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
      FashionBitmap16_0.092.ttf
    install -Dm444 -t $out/share/doc/${pname} OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "流行點陣體 16";

      languages = [
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "ja"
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
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "serif"
        "song"
      ];

      vendor = "fancytype";
    };
  };
}
