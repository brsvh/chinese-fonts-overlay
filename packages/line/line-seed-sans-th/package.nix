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

  pname = "line-seed-sans-th";
  version = "1.003";

  src = fetchurl {
    hash = "sha256-nsZmyLCjJbskx0nMF77o3XarcYpcp4+KIpMNPUpgd40=";
    url = "https://seed.line.me/src/images/fonts/LINE_Seed_Sans_TH.zip";
  };

  meta = {
    description = "LINE Seed Sans TH Thai OpenType font family";
    homepage = "https://seed.line.me/index_th.html";
    license = licenses.ofl;

    longDescription = ''
      Provides LINE Seed Sans TH Desktop OpenType fonts in Thin, Regular,
      Bold, ExtraBold, and Heavy weights, the Thai corporate sans-serif
      typeface family released by LY Corporation (LINE) under the SIL Open
      Font License 1.1.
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

  nativeBuildInputs = [
    unzip
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/opentype/line \
      LINE_Seed_Sans_TH_V1.003/Desktop/OTF/LINESeedSansTH_*.otf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "LINE Seed Sans TH";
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
        "th"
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

      vendor = "line";
    };
  };
}
