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

  pname = "buttaiwan-bpmf-zihiserif";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-qN6aQvY6xaYYv9dV3p4uh2g6o3/S791rmtD7i7rPgKs=";
    url = "https://github.com/ButTaiwan/bpmfvs/releases/download/v${version}/BpmfZihiSerif.zip";
  };

  meta = {
    description = "Bpmf ZihiSerif Traditional Chinese Bopomofo IVS fonts";
    homepage = "https://github.com/ButTaiwan/bpmfvs";
    license = licenses.ofl;

    longDescription = ''
      Provides Bpmf ZihiSerif, a Traditional Chinese educational serif font family with Bopomofo IVS ruby annotations, using Ideographic Variation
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
      BpmfZihiSerif-Bold.ttf \
      BpmfZihiSerif-ExtraLight.ttf \
      BpmfZihiSerif-Heavy.ttf \
      BpmfZihiSerif-Light.ttf \
      BpmfZihiSerif-Medium.ttf \
      BpmfZihiSerif-Regular.ttf \
      BpmfZihiSerif-SemiBold.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-2.0.txt \
      LICENSE-ZihiSerif.txt \
      NOTICE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字嗨注音宋體";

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
        "serif"
        "song"
      ];

      vendor = "buttaiwan";
    };
  };
}
