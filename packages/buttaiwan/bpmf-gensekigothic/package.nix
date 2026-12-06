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

  pname = "buttaiwan-bpmf-gensekigothic";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-rTGCwOZVMhclEYZq13MgWqq84NagxR5x1dDJ526E1XA=";
    url = "https://github.com/ButTaiwan/bpmfvs/releases/download/v${version}/BpmfGenSekiGothic.zip";
  };

  meta = {
    description = "Bpmf GenSekiGothic Traditional Chinese Bopomofo IVS fonts";
    homepage = "https://github.com/ButTaiwan/bpmfvs";
    license = licenses.ofl;

    longDescription = ''
      Provides Bpmf GenSekiGothic, a Traditional Chinese Gothic font family with Bopomofo IVS ruby annotations derived from GenSekiGothic2 TW, using Ideographic Variation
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
      BpmfGenSekiGothic-B.ttf \
      BpmfGenSekiGothic-H.ttf \
      BpmfGenSekiGothic-L.ttf \
      BpmfGenSekiGothic-M.ttf \
      BpmfGenSekiGothic-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-2.0.txt \
      LICENSE-Gen.txt \
      NOTICE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "源石注音黑體";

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
