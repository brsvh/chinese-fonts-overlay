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

  pname = "zcool-qingke-huangyou";
  version = "1.000";
  rev = "97b86ff6f36da243cc5de16185f9e82eebec2970";

  fontSrc = fetchurl {
    hash = "sha256-VPDA30MIzXTNDy/TSUrgVNvEof1vp9cfSAfrTN2LQTY=";
    url = "https://raw.githubusercontent.com/google/fonts/${rev}/ofl/zcoolqingkehuangyou/ZCOOLQingKeHuangYou-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-8bzjG4F97gHB5O+LxF2Oy5XwH0q78KmFAHyzzQ/YEj0=";
    url = "https://raw.githubusercontent.com/google/fonts/${rev}/ofl/zcoolqingkehuangyou/OFL.txt";
  };

  meta = {
    description = "ZCOOL QingKe HuangYou rounded Simplified Chinese display TrueType font";
    homepage = "https://github.com/googlefonts/zcool-qingke-huangyou";
    license = licenses.ofl;

    longDescription = ''
      Provides ZCOOL QingKe HuangYou Regular, a geometric rounded
      Simplified Chinese display sans-serif typeface published by ZCOOL and
      released via Google Fonts under the SIL Open Font License 1.1.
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

    install -Dm444 ${fontSrc} \
      $out/share/fonts/truetype/zcool/ZCOOLQingKeHuangYou-Regular.ttf
    install -Dm444 ${licenseSrc} \
      $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "站酷庆科黄油体";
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
        "zh-cn"
        "zh-sg"
        "zu"
      ];
      licenseCost = "free";

      styles = [
        "hei"
        "rounded"
        "sans"
      ];

      vendor = "zcool";
    };
  };
}
