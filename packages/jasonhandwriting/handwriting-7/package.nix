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

  pname = "jasonhandwriting-handwriting-7";
  version = "0-unstable-2025-12-28";
  rev = "e488583c07077850aa4a2a6280baa20374cccde2";

  standardSrc = fetchurl {
    hash = "sha256-QVo7Vprpd96HN3qJLyUOU8jRITng9H73yt2KijWcKI4=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting7.ttf";
  };

  proportionalSrc = fetchurl {
    hash = "sha256-30eKzwRFadP2OTBXV04g0ZYtFu4KSCdvAYwWaUJZzP0=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/JasonHandwriting7p.ttf";
  };

  readmeSrc = fetchurl {
    hash = "sha256-EZltTp+FxYr1mLfceZJoH4rBH1ESLKPWmX9FuLKSdCM=";
    url = "https://raw.githubusercontent.com/jasonhandwriting/JasonHandwriting/${rev}/README.md";
  };

  meta = {
    description = "Jason Handwriting 7 Traditional Chinese handwriting font";
    homepage = "https://github.com/jasonhandwriting/JasonHandwriting";
    license = licenses.ofl;

    longDescription = ''
      Provides Jason Handwriting 7 in both fixed-width and
      proportional (p) editions, a flowing Traditional Chinese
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
    install -Dm444 ${standardSrc} $fontDir/JasonHandwriting7.ttf
    install -Dm444 ${proportionalSrc} $fontDir/JasonHandwriting7p.ttf
    install -Dm444 ${readmeSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "清松手寫體 7";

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
