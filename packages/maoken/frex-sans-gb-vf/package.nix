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

  pname = "maoken-frex-sans-gb-vf";
  version = "1.100";

  src = fetchurl {
    hash = "sha256-qCwyVMfxBwziJ8ua+8b5ijDTK6IC98gydZkhQd+1LBU=";
    url = "https://github.com/maoken-fonts/frex-sans/releases/download/v${version}/FrexSansGB.zip";
  };

  licenseSrc = fetchurl {
    hash = "sha256-DlbKC+8rcLsAg7AG+Bzyl0kps0S6UnS+zNnHC1agsMs=";
    url = "https://raw.githubusercontent.com/maoken-fonts/frex-sans/v${version}/OFL.txt";
  };

  meta = {
    description = "Frex Sans GB VF Simplified Chinese variable sans-serif font";
    homepage = "https://github.com/maoken-fonts/frex-sans";
    license = licenses.ofl;

    longDescription = ''
      Provides the variable TrueType edition of Frex Sans GB supporting
      continuous weight variation from Maoken Fonts.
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

    install -Dm444 -t $out/share/fonts/truetype/maoken \
      "variable/Frex Sans GB[wght].ttf"
    install -Dm444 ${licenseSrc} $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "械黑 GB VF";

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
        "hei"
        "sans"
      ];

      vendor = "maoken";
    };
  };
}
