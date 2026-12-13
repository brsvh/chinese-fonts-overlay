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

  pname = "zcool-xiaowei";
  version = "1.000";
  rev = "97b86ff6f36da243cc5de16185f9e82eebec2970";

  fontSrc = fetchurl {
    hash = "sha256-pCtiAUD0k9tC90E1HfvzQ8CTbVhYjugAS4sqIY2Zf/E=";
    url = "https://raw.githubusercontent.com/google/fonts/${rev}/ofl/zcoolxiaowei/ZCOOLXiaoWei-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-oJRRTKV8+PnF6NjRratdjNOjdyl/8Bb53ywFs+zXfwo=";
    url = "https://raw.githubusercontent.com/google/fonts/${rev}/ofl/zcoolxiaowei/OFL.txt";
  };

  meta = {
    description = "ZCOOL XiaoWei Simplified Chinese serif display TrueType font";
    homepage = "https://github.com/googlefonts/xiaowei";
    license = licenses.ofl;

    longDescription = ''
      Provides ZCOOL XiaoWei Regular, a Simplified Chinese display serif
      typeface published by ZCOOL and released via Google Fonts under the
      SIL Open Font License 1.1.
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
      $out/share/fonts/truetype/zcool/ZCOOLXiaoWei-Regular.ttf
    install -Dm444 ${licenseSrc} \
      $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "站酷小薇体";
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
        "serif"
        "song"
      ];

      vendor = "zcool";
    };
  };
}
