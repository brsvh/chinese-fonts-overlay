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

  pname = "buttaiwan-taigi-genryumin";
  version = "0.960";

  src = fetchurl {
    hash = "sha256-YyZqXqD5Uy4j2miyOjok9T3dZGn57VO4PH5o9GEj0/M=";
    url = "https://github.com/ButTaiwan/taigivs/releases/download/v${version}/TaigiGenRyuMin.zip";
  };

  meta = {
    description = "Taigi GenRyuMin Taiwanese IVS phonetic annotation fonts";
    homepage = "https://github.com/ButTaiwan/taigivs";
    license = licenses.ofl;

    longDescription = ''
      Provides Taigi GenRyuMin, a Taiwanese Mincho font family with Tailo, Pe-oe-ji, phonetic, and Taiwanese kana IVS ruby annotations derived from GenRyuMin2 TW, using Ideographic Variation
      Sequences for Taiwanese reading selection.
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
      TaigiGenRyuM-HI-B.ttf \
      TaigiGenRyuM-HI-H.ttf \
      TaigiGenRyuM-HI-R.ttf \
      TaigiGenRyuM-KN-B.ttf \
      TaigiGenRyuM-KN-H.ttf \
      TaigiGenRyuM-KN-R.ttf \
      TaigiGenRyuM-POJ-B.ttf \
      TaigiGenRyuM-POJ-H.ttf \
      TaigiGenRyuM-POJ-R.ttf \
      TaigiGenRyuM-POJHI-B.ttf \
      TaigiGenRyuM-POJHI-R.ttf \
      TaigiGenRyuM-POJKN-R.ttf \
      TaigiGenRyuM-TL-B.ttf \
      TaigiGenRyuM-TL-H.ttf \
      TaigiGenRyuM-TL-R.ttf \
      TaigiGenRyuM-TLHI-B.ttf \
      TaigiGenRyuM-TLHI-R.ttf \
      TaigiGenRyuM-TLKN-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-Gen.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字咍源流明體";

      languages = [
        "aa"
        "agr"
        "bem"
        "fj"
        "fur"
        "ho"
        "ht"
        "ia"
        "id"
        "io"
        "kj"
        "kwm"
        "la"
        "mg"
        "ms"
        "ng"
        "nr"
        "om"
        "rm"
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
