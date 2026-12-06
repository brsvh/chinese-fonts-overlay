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

  pname = "jasonhandwriting-handwriting-9";
  version = "0-unstable-2025-12-28";
  rev = "e488583c07077850aa4a2a6280baa20374cccde2";

  standardSrc = fetchurl {
    hash = "sha256-tQco4sdEKnamYcTUPI7CIULo7cg5CanUC3wl0EvQTPU=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting9.ttf";
  };

  proportionalSrc = fetchurl {
    hash = "sha256-4OoeYpVQCOBl4eX8cYbdjwuocwOYcDjzT7/+VgDAbFU=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting9p.ttf";
  };

  readmeSrc = fetchurl {
    hash = "sha256-EZltTp+FxYr1mLfceZJoH4rBH1ESLKPWmX9FuLKSdCM=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/README.md";
  };

  meta = {
    description = "Jason Handwriting 9 Traditional Chinese handwriting font";
    homepage = "https://github.com/jasonhandwriting/JasonHandwriting";
    license = licenses.ofl;

    longDescription = ''
      Provides Jason Handwriting 9 in both fixed-width and
      proportional (p) editions, a literary Traditional Chinese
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
    install -Dm444 ${standardSrc} $fontDir/JasonHandwriting9.ttf
    install -Dm444 ${proportionalSrc} $fontDir/JasonHandwriting9p.ttf
    install -Dm444 ${readmeSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "清松手寫體 9";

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
