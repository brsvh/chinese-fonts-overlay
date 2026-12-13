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

  pname = "line-seed-tw";
  version = "1.400";

  src = fetchurl {
    hash = "sha256-oZks2eNy+Uo871K5jO54Fjn+i39NGnfjGKEzrPhXrs0=";
    url = "https://seed.line.me/src/images/fonts/LINE_Seed_TW.zip";
  };

  meta = {
    description = "LINE Seed TW Traditional Chinese OpenType font family";
    homepage = "https://seed.line.me/index_tw.html";
    license = licenses.ofl;

    longDescription = ''
      Provides LINE Seed TW OpenType fonts in Thin, Regular, Bold, and
      ExtraBold weights, the Traditional Chinese corporate sans-serif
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
      "LINE Seed TW_ver02"/OTF/LINESeedTW_OTF_*.otf
    install -Dm444 "LINE Seed TW_ver02/license.txt" \
      $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "LINE Seed TW";
      languages = [
        "bem"
        "cmn"
        "fj"
        "hak"
        "ho"
        "ia"
        "io"
        "kj"
        "kwm"
        "lzh"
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
        "zh-tw"
        "zu"
      ];
      licenseCost = "free";

      styles = [
        "hei"
        "sans"
      ];

      vendor = "line";
    };
  };
}
