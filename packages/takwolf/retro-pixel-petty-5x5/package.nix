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

  pname = "retro-pixel-petty-5x5";
  version = "2026.09.18";

  meta = {
    description = "Retro Pixel Petty 5x5 monospaced pixel OpenType font from TakWolf";

    homepage = [
      "https://retro-pixel-font.takwolf.com/"
      "https://github.com/TakWolf/retro-pixel-font"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Retro Pixel Petty 5x5 Regular from TakWolf, a compact 5x5
      grid monospaced uppercase-style pixel OpenType CFF font designed for
      retro game interfaces, with Latin letters, digits, and ASCII
      punctuation.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-Lo2GKlndRrsMlroqD3fGnyemGz+15618QbvPP+SC/vw=";
    url = "https://github.com/TakWolf/retro-pixel-font/releases/download/${version}/retro-pixel-font-otf-v${version}.zip";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/opentype/takwolf
    docDir=$out/share/doc/${pname}

    install -Dm444 petty-5x5/retro-pixel-petty-5x5.otf "$fontDir/retro-pixel-petty-5x5.otf"
    install -Dm444 OFL.txt "$docDir/OFL.txt"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Retro Pixel Petty 5x5";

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
        "mono"
        "sans"
      ];

      vendor = "takwolf";
    };
  };

  sourceRoot = ".";
}
