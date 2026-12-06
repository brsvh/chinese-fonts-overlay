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

  pname = "buttaiwan-taigi-genwanmin";
  version = "0.960";

  src = fetchurl {
    hash = "sha256-Sz5bdYou3D2NmoIHkYooMzMYBGGwxYaB6Zdhkosd0h0=";
    url = "https://github.com/ButTaiwan/taigivs/releases/download/v${version}/TaigiGenWanMin.zip";
  };

  meta = {
    description = "Taigi GenWanMin Taiwanese IVS phonetic annotation fonts";
    homepage = "https://github.com/ButTaiwan/taigivs";
    license = licenses.ofl;

    longDescription = ''
      Provides Taigi GenWanMin, a Taiwanese Mincho font family with Tailo, Pe-oe-ji, phonetic, and Taiwanese kana IVS ruby annotations derived from GenWanMin2 TW, using Ideographic Variation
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
      TaigiGenWanM-HI-L.ttf \
      TaigiGenWanM-KN-L.ttf \
      TaigiGenWanM-POJ-L.ttf \
      TaigiGenWanM-POJHI-L.ttf \
      TaigiGenWanM-POJKN-L.ttf \
      TaigiGenWanM-TL-L.ttf \
      TaigiGenWanM-TLHI-L.ttf \
      TaigiGenWanM-TLKN-L.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-Gen.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字咍源雲明體";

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
