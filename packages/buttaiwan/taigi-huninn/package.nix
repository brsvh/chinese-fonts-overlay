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

  pname = "buttaiwan-taigi-huninn";
  version = "0.960";

  src = fetchurl {
    hash = "sha256-Ng2B8CnTBynZB1H3zxNQzs3F8IS3yQnFrnnmQQYnfDk=";
    url = "https://github.com/ButTaiwan/taigivs/releases/download/v${version}/TaigiHuninn.zip";
  };

  meta = {
    description = "Taigi Huninn Taiwanese IVS phonetic annotation fonts";
    homepage = "https://github.com/ButTaiwan/taigivs";
    license = licenses.ofl;

    longDescription = ''
      Provides Taigi Huninn, a Taiwanese rounded font family with Tailo, Pe-oe-ji, phonetic, and Taiwanese kana IVS ruby annotations derived from justfont Huninn, using Ideographic Variation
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
      TaigiHuninn-HI-R.ttf \
      TaigiHuninn-KN-R.ttf \
      TaigiHuninn-POJ-R.ttf \
      TaigiHuninn-POJHI-R.ttf \
      TaigiHuninn-POJKN-R.ttf \
      TaigiHuninn-TL-R.ttf \
      TaigiHuninn-TLHI-R.ttf \
      TaigiHuninn-TLKN-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE-Huninn.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字咍粉圓";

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
        "rounded"
        "sans"
      ];

      vendor = "buttaiwan";
    };
  };
}
