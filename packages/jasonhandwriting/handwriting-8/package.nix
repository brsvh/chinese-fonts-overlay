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

  pname = "jasonhandwriting-handwriting-8";
  version = "0-unstable-2025-12-28";
  rev = "e488583c07077850aa4a2a6280baa20374cccde2";

  standardSrc = fetchurl {
    hash = "sha256-FDfeSl/uKaXGtDRQ31bnNK+c3bWzpo0jbPX0K+F4yT8=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting8.ttf";
  };

  proportionalSrc = fetchurl {
    hash = "sha256-No5kuJ1Gj3KYaldmdPikNExGTU0/RZbJP+ZpLHDBh0M=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting8p.ttf";
  };

  readmeSrc = fetchurl {
    hash = "sha256-EZltTp+FxYr1mLfceZJoH4rBH1ESLKPWmX9FuLKSdCM=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/README.md";
  };

  meta = {
    description = "Jason Handwriting 8 Traditional Chinese handwriting font";
    homepage = "https://github.com/jasonhandwriting/JasonHandwriting";
    license = licenses.ofl;

    longDescription = ''
      Provides Jason Handwriting 8 in both fixed-width and
      proportional (p) editions, a casual Traditional Chinese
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
    install -Dm444 ${standardSrc} $fontDir/JasonHandwriting8.ttf
    install -Dm444 ${proportionalSrc} $fontDir/JasonHandwriting8p.ttf
    install -Dm444 ${readmeSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "清松手寫體 8";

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
        "handwritten"
      ];

      vendor = "jasonhandwriting";
    };
  };
}
