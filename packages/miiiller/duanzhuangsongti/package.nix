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

  pname = "miiiller-duanzhuangsongti";
  version = "1.000-unstable-2026-02-02";

  meta = {
    description = "Xiangcui Duanzhuangsongti tall modern Chinese serif font from Miiiller";
    homepage = "https://github.com/Miiiller/Xiangcui-Duanzhuangsongti";
    license = licenses.ofl;

    longDescription = ''
      Provides Xiangcui Duanzhuangsongti from Miiiller, a tall and slender
      modern Chinese serif typeface derived from Source Han Serif and DM Serif
      Display with an elevated center of gravity for crisp headlines and body
      text. Covers GB2312 characters in TrueType format.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-6Pd9GrO4VYs+Ew6c8Hr1K5YLWOJ3q/sUUi3e8mBqc5o=";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Duanzhuangsongti/b71ddbce3abfd58f85f8154c652e029cfa9e192b/XCDUANZHUANGSONGTI.ttf";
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

    install -Dm444 "$src" \
      "$out/share/fonts/truetype/miiiller/XCDUANZHUANGSONGTI.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "香萃端庄宋体";
      languages = [
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kum"
        "kwm"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "rn"
        "ru"
        "rw"
        "sel"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
        "za"
        "zh-cn"
        "zh-sg"
        "zu"
      ];
      licenseCost = "free";

      styles = [
        "serif"
        "song"
      ];

      vendor = "miiiller";
    };
  };
}
