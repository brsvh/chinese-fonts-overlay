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

  pname = "buttaiwan-taigi-gensekigothic";
  version = "0.960";

  src = fetchurl {
    hash = "sha256-Xj5AywDHuMsSkWmLBFI4vn1TkO5XDtdwDlugern0U+Q=";
    url = "https://github.com/ButTaiwan/taigivs/releases/download/v${version}/TaigiGenSekiGothic.zip";
  };

  meta = {
    description = "Taigi GenSekiGothic Taiwanese IVS phonetic annotation fonts";
    homepage = "https://github.com/ButTaiwan/taigivs";
    license = licenses.ofl;

    longDescription = ''
      Provides Taigi GenSekiGothic, a Taiwanese Gothic font family with Tailo, Pe-oe-ji, phonetic, and Taiwanese kana IVS ruby annotations derived from GenSekiGothic2 TW, using Ideographic Variation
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
      TaigiGenSekiG-HI-B.ttf \
      TaigiGenSekiG-HI-H.ttf \
      TaigiGenSekiG-HI-L.ttf \
      TaigiGenSekiG-HI-R.ttf \
      TaigiGenSekiG-KN-B.ttf \
      TaigiGenSekiG-KN-H.ttf \
      TaigiGenSekiG-KN-L.ttf \
      TaigiGenSekiG-KN-R.ttf \
      TaigiGenSekiG-POJ-B.ttf \
      TaigiGenSekiG-POJ-H.ttf \
      TaigiGenSekiG-POJ-L.ttf \
      TaigiGenSekiG-POJ-R.ttf \
      TaigiGenSekiG-POJHI-B.ttf \
      TaigiGenSekiG-POJHI-R.ttf \
      TaigiGenSekiG-POJKN-R.ttf \
      TaigiGenSekiG-TL-B.ttf \
      TaigiGenSekiG-TL-H.ttf \
      TaigiGenSekiG-TL-L.ttf \
      TaigiGenSekiG-TL-R.ttf \
      TaigiGenSekiG-TLHI-B.ttf \
      TaigiGenSekiG-TLHI-R.ttf \
      TaigiGenSekiG-TLKN-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-Gen.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字咍源石黑體";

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
        "hei"
        "sans"
      ];

      vendor = "buttaiwan";
    };
  };
}
