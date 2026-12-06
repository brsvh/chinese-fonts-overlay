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

  pname = "lxgw-seal";
  version = "0.001-alpha.10.8";

  src = fetchurl {
    hash = "sha256-BhAMnQr9eWEtwM9++N3vmXzOTsIr99k/fPI4ygi6wp4=";
    url = "https://github.com/lxgw/LxgwSeal/releases/download/v${version}/LXGWSeal-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-AUxe7I6T2d6yItCke09EZo8vY7FPJ0SNz0aPUv0M+RA=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwSeal/v${version}/OFL.txt";
  };

  meta = {
    description = "LXGW Seal Chinese Small Seal script font";
    homepage = "https://github.com/lxgw/LxgwSeal";
    license = licenses.ofl;

    longDescription = ''
      Provides LXGW Seal, an alpha Small Seal Script (Xiaozhuan) font
      compatible with Unicode 18.0 Small Seal code points and mapped
      to corresponding modern Hanzi for decorative and historical use.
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

    fontDir=$out/share/fonts/truetype/lxgw
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/LXGWSeal-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "霞鹜篆书";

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
        "cal"
      ];

      vendor = "lxgw";
    };
  };
}
