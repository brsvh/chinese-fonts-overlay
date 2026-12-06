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

  pname = "buttaiwan-bpmf-genryumin";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-hqR6KNx1CJTVmwF4afjWHpg18qwTtVy/SP3Mawe/bo0=";
    url = "https://github.com/ButTaiwan/bpmfvs/releases/download/v${version}/BpmfGenRyuMin.zip";
  };

  meta = {
    description = "Bpmf GenRyuMin Traditional Chinese Bopomofo IVS fonts";
    homepage = "https://github.com/ButTaiwan/bpmfvs";
    license = licenses.ofl;

    longDescription = ''
      Provides Bpmf GenRyuMin, a Traditional Chinese Mincho font family with Bopomofo IVS ruby annotations derived from GenRyuMin2 TW, using Ideographic Variation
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
      BpmfGenRyuMin-B.ttf \
      BpmfGenRyuMin-EL.ttf \
      BpmfGenRyuMin-H.ttf \
      BpmfGenRyuMin-L.ttf \
      BpmfGenRyuMin-M.ttf \
      BpmfGenRyuMin-R.ttf \
      BpmfGenRyuMin-SB.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-2.0.txt \
      LICENSE-Gen.txt \
      NOTICE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "源流注音明體";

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
