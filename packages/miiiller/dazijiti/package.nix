{
  fetchurl,
  lib,
  stdenvNoCC,
  unar,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "miiiller-dazijiti";
  version = "1.000-unstable-2024-12-22";

  w15Src = fetchurl {
    hash = "sha256-+79GwGW4h+YyxNrSbBHP9YDb2ctNgl9PuFSghGB1XKs=";
    name = "xiangcui-dazijiti-w15.rar";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Dazijiti/59ee692a30c46f98797aa80a25c18206b5f8079e/%E9%A6%99%E8%90%83%E6%89%93%E5%AD%97%E6%9C%BA%E4%BD%93%20W15.rar";
  };

  w35Src = fetchurl {
    hash = "sha256-3TbLoF1Ao3OFI+Qm+s64QQ7TP4s60rsc9MBNRPHWspw=";
    name = "xiangcui-dazijiti-w35.rar";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Dazijiti/59ee692a30c46f98797aa80a25c18206b5f8079e/%E9%A6%99%E8%90%83%E6%89%93%E5%AD%97%E6%9C%BA%E4%BD%93%20W35.rar";
  };

  w40Src = fetchurl {
    hash = "sha256-48Uc0xqQLSPEtHiwCxgDLaeJ49CfuUdmYgL9RNxcM3M=";
    name = "xiangcui-dazijiti-w40.rar";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Dazijiti/59ee692a30c46f98797aa80a25c18206b5f8079e/%E9%A6%99%E8%90%83%E6%89%93%E5%AD%97%E6%9C%BA%E4%BD%93%20W40.rar";
  };

  meta = {
    description = "Xiangcui Dazijiti ink-bleed Chinese typewriter serif font family from Miiiller";
    homepage = "https://github.com/Miiiller/Xiangcui-Dazijiti";
    license = licenses.ofl;

    longDescription = ''
      Provides Xiangcui Dazijiti from Miiiller, a Chinese serif family derived
      from Source Han Serif that imitates vintage typewriter ink spread and
      soft stroke joins. Includes the W15, W35, and W40 TrueType weights
      covering GB2312 characters.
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

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/miiiller
    install -Dm444 w15/*.ttf "$fontDir/XiangcuiDazijiti-W15.ttf"
    install -Dm444 w35/*.ttf "$fontDir/XiangcuiDazijiti-W35.ttf"
    install -Dm444 w40/*.ttf "$fontDir/XiangcuiDazijiti-W40.ttf"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unar
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "香萃打字机体";
      languages = [
        "agr"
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
        "art"
        "serif"
        "song"
      ];

      vendor = "miiiller";
    };
  };

  unpackPhase = ''
    runHook preUnpack

    unar -quiet -output-directory w15 "${w15Src}"
    unar -quiet -output-directory w35 "${w35Src}"
    unar -quiet -output-directory w40 "${w40Src}"

    runHook postUnpack
  '';
}
