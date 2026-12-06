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

  pname = "buttaiwan-bpmf-genyogothic";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-uDe+7g5YdLLoqmGqYCDAqO/tTMiJgmKlHF0VdQ5qLq8=";
    url = "https://github.com/ButTaiwan/bpmfvs/releases/download/v${version}/BpmfGenYoGothic.zip";
  };

  meta = {
    description = "Bpmf GenYoGothic Traditional Chinese Bopomofo IVS fonts";
    homepage = "https://github.com/ButTaiwan/bpmfvs";
    license = licenses.ofl;

    longDescription = ''
      Provides Bpmf GenYoGothic, a Traditional Chinese Gothic font family with Bopomofo IVS ruby annotations derived from GenYoGothic2 TW, using Ideographic Variation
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
      BpmfGenYoGothic-B.ttf \
      BpmfGenYoGothic-EL.ttf \
      BpmfGenYoGothic-H.ttf \
      BpmfGenYoGothic-L.ttf \
      BpmfGenYoGothic-M.ttf \
      BpmfGenYoGothic-N.ttf \
      BpmfGenYoGothic-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-2.0.txt \
      LICENSE-Gen.txt \
      NOTICE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "源樣注音黑體";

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
