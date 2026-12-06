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

  pname = "buttaiwan-bpmf-special";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-pUg57pIrftr92M1f09i0CBCtrIEQcEsiDgdwrd8Nnf8=";
    url = "https://github.com/ButTaiwan/bpmfvs/releases/download/v${version}/BpmfSpecial.zip";
  };

  meta = {
    description = "Bpmf ZihiBox and Bpmf ZihiOnly Traditional Chinese Bopomofo IVS fonts";
    homepage = "https://github.com/ButTaiwan/bpmfvs";
    license = licenses.ofl;

    longDescription = ''
      Provides Bpmf ZihiBox and Bpmf ZihiOnly, a Bopomofo IVS educational utility fonts providing writing-box and Bopomofo-only variants, using Ideographic Variation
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
      BpmfZihiBox-R.ttf \
      BpmfZihiOnly-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-2.0.txt \
      LICENSE-Gen.txt \
      NOTICE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字嗨注音特殊字型";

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
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "sans"
        "symbol"
      ];

      vendor = "buttaiwan";
    };
  };
}
