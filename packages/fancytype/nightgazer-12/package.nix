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

  pname = "fancytype-nightgazer-12";
  version = "1.0";

  src = fetchurl {
    hash = "sha256-I73fFmC10vbkr2CqnA+tn3pKvYXB+K1PVA26qZ1WUJI=";
    url = "https://github.com/scott0107000/Nightgazer-Bitmap/releases/download/${version}/Nightgazer.zip";
  };

  gpl3LicenseSrc = fetchurl {
    hash = "sha256-OXLcl0T2SZ8Pmy2/dmlvKuetivmyPd5m1q+Gyd+zaYY=";
    url = "https://raw.githubusercontent.com/scott0107000/Nightgazer-Bitmap/${version}/LICENSE";
  };

  meta = {
    description = "Nightgazer 12px Traditional Chinese bitmap fonts";
    homepage = "https://github.com/scott0107000/Nightgazer-Bitmap";
    license = licenses.gpl2Plus;

    longDescription = ''
      Provides Nightgazer 12px in Regular and Bold weights, a TrueType
      bitmap font converted from Firefly BDF bitmaps by Luke Liu with
      Traditional and Simplified Chinese coverage.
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

  unpackPhase = ''
    runHook preUnpack

    unzip -q $src \
      Nightgazer12.ttf \
      Nightgazer12B.ttf \
      GPL.txt

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/fancytype \
      Nightgazer12.ttf \
      Nightgazer12B.ttf
    install -Dm444 -t $out/share/doc/${pname} GPL.txt
    install -Dm444 ${gpl3LicenseSrc} $out/share/doc/${pname}/LICENSE

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "夜照飛點陣字型 12px";

      languages = [
        "agr"
        "bem"
        "bg"
        "cmn"
        "fj"
        "hak"
        "ho"
        "ia"
        "io"
        "kj"
        "kum"
        "kwm"
        "lzh"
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
        "zh-sg"
        "zh-tw"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "serif"
        "song"
      ];

      vendor = "fancytype";
    };
  };
}
