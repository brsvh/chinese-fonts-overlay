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

  pname = "buttaiwan-bpmf-gensenrounded";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-AVSKxyFnWL0qKkYUPtQbJgBBmN8rB6skszfIhQX45Vg=";
    url = "https://github.com/ButTaiwan/bpmfvs/releases/download/v${version}/BpmfGenSenRounded.zip";
  };

  meta = {
    description = "Bpmf GenSenRounded Traditional Chinese Bopomofo IVS fonts";
    homepage = "https://github.com/ButTaiwan/bpmfvs";
    license = licenses.ofl;

    longDescription = ''
      Provides Bpmf GenSenRounded, a Traditional Chinese rounded font family with Bopomofo IVS ruby annotations derived from GenSenRounded2 TW, using Ideographic Variation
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
      BpmfGenSenRounded-B.ttf \
      BpmfGenSenRounded-EL.ttf \
      BpmfGenSenRounded-H.ttf \
      BpmfGenSenRounded-L.ttf \
      BpmfGenSenRounded-M.ttf \
      BpmfGenSenRounded-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-2.0.txt \
      LICENSE-Gen.txt \
      NOTICE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "源泉注音圓體";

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
        "rounded"
        "sans"
      ];

      vendor = "buttaiwan";
    };
  };
}
