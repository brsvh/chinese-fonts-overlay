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

  pname = "buttaiwan-evilsung";
  version = "0-unstable-2026-07-28";
  rev = "38f546fc6d637c60de5de15c27f788ac7d235cc0";

  src = fetchurl {
    hash = "sha256-N3xYiE6JW9mhQHTIog3I32FiScEHLt5s+cEcSRSwD+w=";
    url = "https://raw.githubusercontent.com/ButTaiwan/evilsung/${rev}/EvilSung-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-2EtlLKRlhgQ5RpaaM8Hb9aQwKEQIJa50SjJZZb7EyPs=";
    url = "https://raw.githubusercontent.com/ButTaiwan/evilsung/${rev}/SIL_Open_Font_License_1.1.txt";
  };

  meta = {
    description = "EvilSung Chinese Mincho font with historical simplified variants";
    homepage = "https://github.com/ButTaiwan/evilsung";
    license = licenses.ofl;

    longDescription = ''
      Provides EvilSung, a Chinese Mincho font from ButTaiwan based on
      Source Han Serif that uses Big5 Traditional Chinese code points
      and OpenType stylistic sets ss01 through ss15 to display
      historical simplified Chinese character schemes from the ROC,
      PRC, and Singapore.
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

    install -Dm444 ${src} $out/share/fonts/truetype/buttaiwan/EvilSung-Regular.ttf
    install -Dm444 ${licenseSrc} $out/share/doc/${pname}/SIL_Open_Font_License_1.1.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "邪宋";

      languages = [
        "agr"
        "bem"
        "fj"
        "ho"
        "ht"
        "ia"
        "id"
        "io"
        "kj"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
        "sc"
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
        "serif"
        "song"
      ];

      vendor = "buttaiwan";
    };
  };
}
