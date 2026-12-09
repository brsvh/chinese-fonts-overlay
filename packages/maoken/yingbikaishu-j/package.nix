{
  fetchurl,
  lib,
  stdenvNoCC,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "maoken-yingbikaishu-j";
  version = "0.20-unstable-2026-03-11";
  rev = "862082834f1f8686db122f20bebc69d2bd787467";

  src = fetchurl {
    hash = "sha256-aPuEt6frLB/6tZ57dckBdslbwaB4xKH2a9UWxgrHXho=";
    url = "https://raw.githubusercontent.com/maoken-fonts/MaokenYingBiKaiShuJ/${rev}/MaokenYingBiKaiShuJ_0.20.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-3Vp2OxxQfUuxfY8d6O5fFhwFpvEVz+TwdLRYpoSmbMA=";
    url = "https://raw.githubusercontent.com/maoken-fonts/MaokenYingBiKaiShuJ/${rev}/OFL.txt";
  };

  meta = {
    description = "Maoken YingBiKaiShu Simplified Chinese pen-calligraphy font";
    homepage = "https://github.com/maoken-fonts/MaokenYingBiKaiShuJ";
    license = licenses.ofl;

    longDescription = ''
      Provides Maoken YingBiKaiShu Simplified Chinese edition (0.20), a
      hard-pen regular-script handwriting font derived from ThePeakFont
      and ToneOZ Tsuipita covering GB/T 2312.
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

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/maoken
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/MaokenYingBiKaiShuJ_0.20.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "猫啃硬笔楷书简体版";

      languages = [
        "agr"
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kum"
        "kwm"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "rn"
        "ru"
        "rw"
        "sel"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
        "za"
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "handwritten"
        "kai"
      ];

      vendor = "maoken";
    };
  };
}
