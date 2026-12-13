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

  pname = "zcool-kuaile";
  version = "2.001";
  rev = "97b86ff6f36da243cc5de16185f9e82eebec2970";

  fontSrc = fetchurl {
    hash = "sha256-gSpvwf5Uttc6QZJFwy3+uoqjMQTVvpDRz2rwggB8tx0=";
    url = "https://raw.githubusercontent.com/google/fonts/${rev}/ofl/zcoolkuaile/ZCOOLKuaiLe-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-U4B4Rpg5tKLnrSK+9OvkFoGk5TdJuyoHIUQCTx1tcD0=";
    url = "https://raw.githubusercontent.com/google/fonts/${rev}/ofl/zcoolkuaile/OFL.txt";
  };

  meta = {
    description = "ZCOOL KuaiLe playful Simplified Chinese display TrueType font";
    homepage = "https://github.com/googlefonts/zcool-kuaile";
    license = licenses.ofl;

    longDescription = ''
      Provides ZCOOL KuaiLe Regular, a playful Simplified Chinese display
      typeface created with the ZCOOL community and released via Google
      Fonts under the SIL Open Font License 1.1.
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
      $out/share/fonts/truetype/zcool/ZCOOLKuaiLe-Regular.ttf
    install -Dm444 ${licenseSrc} \
      $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "站酷快乐体";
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
        "art"
        "hei"
        "sans"
      ];

      vendor = "zcool";
    };
  };
}
