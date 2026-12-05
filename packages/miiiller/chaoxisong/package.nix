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

  pname = "miiiller-chaoxisong";
  version = "1.000-unstable-2024-06-29";

  w15Src = fetchurl {
    hash = "sha256-5BYVhNUTkOJSDb0WWTY5dH7BAz4yDYzT33eskDyTH6g=";
    name = "XiangcuiChaoxisong-W15.ttf";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Chaoxisong/d1b5a89ad0548287c9f3aef912d653b6b59cf689/%E9%A6%99%E8%90%83%E6%BD%AE%E6%B1%90%E5%AE%8BW15.ttf";
  };

  w40Src = fetchurl {
    hash = "sha256-YNJijmtjKBzmanw1uhWS3Ypa1tBvDCKJYlvOH13cJd4=";
    name = "XiangcuiChaoxisong-W40.ttf";
    url = "https://raw.githubusercontent.com/Miiiller/Xiangcui-Chaoxisong/d1b5a89ad0548287c9f3aef912d653b6b59cf689/%E9%A6%99%E8%90%83%E6%BD%AE%E6%B1%90%E5%AE%8B%20W40.ttf";
  };

  meta = {
    description = "Xiangcui Chaoxisong stylized Chinese serif font family from Miiiller";
    homepage = "https://github.com/Miiiller/Xiangcui-Chaoxisong";
    license = licenses.ofl;

    longDescription = ''
      Provides Xiangcui Chaoxisong from Miiiller, a Chinese serif family
      derived from Source Han Serif with rounded corners, high horizontal and
      vertical stroke contrast, and soft organic ligature-like joins. Includes
      the W15 and W40 TrueType weights covering GB2312 characters.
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

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/miiiller
    install -Dm444 "${w15Src}" "$fontDir/XiangcuiChaoxisong-W15.ttf"
    install -Dm444 "${w40Src}" "$fontDir/XiangcuiChaoxisong-W40.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "香萃潮汐宋";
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
}
