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

  pname = "jasonhandwriting-handwriting-6";
  version = "0-unstable-2025-12-28";
  rev = "e488583c07077850aa4a2a6280baa20374cccde2";

  standardSrc = fetchurl {
    hash = "sha256-L6WIbBW0BT6zLz3J6D/XqL+PxZnc3dN+bHBrP+/jL/0=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting6.ttf";
  };

  proportionalSrc = fetchurl {
    hash = "sha256-dhzO0j949WyCVOz8fQ+FZtU+3tYdywp7eTa93nR97e4=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting6p.ttf";
  };

  readmeSrc = fetchurl {
    hash = "sha256-EZltTp+FxYr1mLfceZJoH4rBH1ESLKPWmX9FuLKSdCM=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/README.md";
  };

  meta = {
    description = "Jason Handwriting 6 Traditional Chinese handwriting font";
    homepage = "https://github.com/jasonhandwriting/JasonHandwriting";
    license = licenses.ofl;

    longDescription = ''
      Provides Jason Handwriting 6 in both fixed-width and
      proportional (p) editions, a playful Q-cute Traditional Chinese
      handwriting font created by Jason (Yu Ching Sung).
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
    standardSrc
    proportionalSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/jasonhandwriting
    docDir=$out/share/doc/${pname}
    install -Dm444 ${standardSrc} $fontDir/JasonHandwriting6.ttf
    install -Dm444 ${proportionalSrc} $fontDir/JasonHandwriting6p.ttf
    install -Dm444 ${readmeSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "清松手寫體 6";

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
        "art"
        "handwritten"
      ];

      vendor = "jasonhandwriting";
    };
  };
}
