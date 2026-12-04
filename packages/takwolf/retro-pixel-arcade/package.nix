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

  pname = "retro-pixel-arcade";
  version = "2026.09.18";

  meta = {
    description = "Retro Pixel Arcade 8px monospaced pixel OpenType font from TakWolf";

    homepage = [
      "https://retro-pixel-font.takwolf.com/"
      "https://github.com/TakWolf/retro-pixel-font"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Retro Pixel Arcade Regular from TakWolf, an 8px monospaced
      pixel OpenType CFF font inspired by classic arcade video games with
      Latin letters, digits, punctuation, and card suit symbols.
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

    install -Dm444 arcade/retro-pixel-arcade.otf "$fontDir/retro-pixel-arcade.otf"
    install -Dm444 OFL.txt "$docDir/OFL.txt"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Retro Pixel Arcade";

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
