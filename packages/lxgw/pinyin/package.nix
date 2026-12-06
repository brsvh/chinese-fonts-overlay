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

  pname = "lxgw-pinyin";
  version = "0-unstable-2021-01-15";
  rev = "89a9cd51c440d9e02d9d9896a7f30e1bc8db1530";

  src = fetchurl {
    hash = "sha256-cF3FAt8rz4b6z6GvrCqq+a3fdoGfkYFpTKDQIX9xK7Y=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwPinyinFont/${rev}/LxgwPinyin-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-5WTwbQGOe5W8NZTJahfx1Bhlr0A4w3XnqpdN1p3zhgI=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwPinyinFont/${rev}/SIL_Open_Font_License_1.1.txt";
  };

  meta = {
    description = "LXGW Pinyin Hanyu Pinyin ligature font derived from Lato";
    homepage = "https://github.com/lxgw/LxgwPinyinFont";
    license = licenses.ofl;

    longDescription = ''
      Provides LXGW Pinyin, a Latin sans-serif font derived from Lato
      with single-story letterforms and OpenType ligatures for typing
      and displaying tone-marked Hanyu Pinyin.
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
    install -Dm444 ${src} $fontDir/LxgwPinyin-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/SIL_Open_Font_License_1.1.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "霞鹜拼音体";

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
        "sans"
      ];

      vendor = "lxgw";
    };
  };
}
