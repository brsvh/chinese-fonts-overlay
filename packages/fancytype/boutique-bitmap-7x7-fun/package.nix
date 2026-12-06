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

  pname = "fancytype-boutique-bitmap-7x7-fun";
  version = "1.71";

  circleDotSrc = fetchurl {
    hash = "sha256-uzIkPxeK7paKFeaavDnnVIv9zF+Dj8++LZsbk3EgriM=";
    url = "https://github.com/scott0107000/BoutiqueBitmap7x7/releases/download/${version}/BoutiqueBitmap7x7_Circle_Dot.ttf";
  };

  scanLineSrc = fetchurl {
    hash = "sha256-hGwQARpeEBIfEFPkVMikmvCM7ulKxZRDFRe4uCk8D10=";
    url = "https://github.com/scott0107000/BoutiqueBitmap7x7/releases/download/${version}/BoutiqueBitmap7x7_Scan_Line.ttf";
  };

  squareDotSrc = fetchurl {
    hash = "sha256-7LO0pmJ3syF3Gk9FMBTZh1tiinp7Tr0HWYf0ldcgGZs=";
    url = "https://github.com/scott0107000/BoutiqueBitmap7x7/releases/download/${version}/BoutiqueBitmap7x7_Square_Dot.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-zVeKWV0jaMkVgrPN5T/ehR3avGPGX76mUyYwxvdXJHg=";
    url = "https://raw.githubusercontent.com/scott0107000/BoutiqueBitmap7x7/${version}/OFL.txt";
  };

  meta = {
    description = "BoutiqueBitmap 7x7 Fun stylized pixel display fonts";
    homepage = "https://github.com/scott0107000/BoutiqueBitmap7x7";
    license = licenses.ofl;

    longDescription = ''
      Provides the Circle Dot, Scan Line, and Square Dot stylized pixel
      variants of BoutiqueBitmap 7x7 from Luke Liu (Fancytype Foundry).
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
    version
    ;

  dontUnpack = true;

  srcs = [
    circleDotSrc
    scanLineSrc
    squareDotSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/fancytype
    docDir=$out/share/doc/${pname}
    install -Dm444 ${circleDotSrc} $fontDir/BoutiqueBitmap7x7_Circle_Dot.ttf
    install -Dm444 ${scanLineSrc} $fontDir/BoutiqueBitmap7x7_Scan_Line.ttf
    install -Dm444 ${squareDotSrc} $fontDir/BoutiqueBitmap7x7_Square_Dot.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "精品點陣體 7×7 變化字型";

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
        "art"
        "sans"
      ];

      vendor = "fancytype";
    };
  };
}
