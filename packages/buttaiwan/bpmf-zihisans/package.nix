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

  pname = "buttaiwan-bpmf-zihisans";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-VxllocHyXFaB0KKTtfibXNVChdIuJcWXAtRamFArE6k=";
    url = "https://github.com/ButTaiwan/bpmfvs/releases/download/v${version}/BpmfZihiSans.zip";
  };

  meta = {
    description = "Bpmf ZihiSans Traditional Chinese Bopomofo IVS fonts";
    homepage = "https://github.com/ButTaiwan/bpmfvs";
    license = licenses.ofl;

    longDescription = ''
      Provides Bpmf ZihiSans, a Traditional Chinese educational sans-serif font family with Bopomofo IVS ruby annotations, using Ideographic Variation
      Sequences and OpenType stylistic sets for polyphone selection.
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

    install -Dm444 -t $out/share/fonts/truetype/buttaiwan \
      BpmfZihiSans-Bold.ttf \
      BpmfZihiSans-ExtraLight.ttf \
      BpmfZihiSans-Heavy.ttf \
      BpmfZihiSans-Light.ttf \
      BpmfZihiSans-Medium.ttf \
      BpmfZihiSans-Regular.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-2.0.txt \
      LICENSE-ZihiSans.txt \
      NOTICE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字嗨注音黑體";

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
        "hei"
        "sans"
      ];

      vendor = "buttaiwan";
    };
  };
}
