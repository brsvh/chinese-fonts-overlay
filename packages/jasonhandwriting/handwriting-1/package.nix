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

  pname = "jasonhandwriting-handwriting-1";
  version = "0-unstable-2025-12-28";
  rev = "e488583c07077850aa4a2a6280baa20374cccde2";

  src = fetchurl {
    hash = "sha256-3nahWx4sGnBQ0GFIXigZX1toLUXjdJnPcwwrhVTETPM=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting1.ttf";
  };

  readmeSrc = fetchurl {
    hash = "sha256-EZltTp+FxYr1mLfceZJoH4rBH1ESLKPWmX9FuLKSdCM=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/README.md";
  };

  meta = {
    description = "Jason Handwriting 1 Traditional Chinese handwriting font";
    homepage = "https://github.com/jasonhandwriting/JasonHandwriting";
    license = licenses.ofl;

    longDescription = ''
      Provides Jason Handwriting 1, a rounded Traditional
      Chinese handwriting font created by Jason (Yu Ching Sung).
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

    fontDir=$out/share/fonts/truetype/jasonhandwriting
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/JasonHandwriting1.ttf
    install -Dm444 ${readmeSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "清松手寫體 1";

      languages = [
        "agr"
        "ayc"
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
        "handwritten"
      ];

      vendor = "jasonhandwriting";
    };
  };
}
