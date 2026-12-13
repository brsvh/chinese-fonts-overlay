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

  pname = "line-seed-sans-kr";
  version = "1.000";

  src = fetchurl {
    hash = "sha256-v8PV9zeke+HZ/GzJcdj3jHtmiPMnUBtSIHHzBtzc8+E=";
    url = "https://seed.line.me/src/images/fonts/LINE_Seed_Sans_KR.zip";
  };

  meta = {
    description = "LINE Seed Sans KR Korean OpenType font family";
    homepage = "https://seed.line.me/index_kr.html";
    license = licenses.ofl;

    longDescription = ''
      Provides LINE Seed Sans KR OpenType fonts in Thin, Regular, and Bold
      weights, the Korean corporate sans-serif typeface family released by
      LY Corporation (LINE) under the SIL Open Font License 1.1.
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
      LINE_SeedKR_2023.09.06/OTF/LINESeedKR-*.otf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "LINE Seed Sans KR";
      languages = [
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "ko"
        "kum"
        "kwm"
        "lg"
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
