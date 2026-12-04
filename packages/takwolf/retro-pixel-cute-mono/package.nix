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

  pname = "retro-pixel-cute-mono";
  version = "2026.09.18";

  meta = {
    description = "Retro Pixel Cute Mono 11px monospaced pixel OpenType font from TakWolf";

    homepage = [
      "https://retro-pixel-font.takwolf.com/"
      "https://github.com/TakWolf/retro-pixel-font"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Retro Pixel Cute Mono Regular from TakWolf, an 11px
      monospaced pixel OpenType CFF font with retro game styling for Latin
      letters, digits, and ASCII punctuation.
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

    install -Dm444 cute-mono/retro-pixel-cute-mono.otf "$fontDir/retro-pixel-cute-mono.otf"
    install -Dm444 OFL.txt "$docDir/OFL.txt"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Retro Pixel Cute Mono";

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
