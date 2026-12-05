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

  pname = "lingdong-bad-cut";
  version = "0.0";

  negativeSrc = fetchurl {
    hash = "sha256-+1krvCDSevrVrPodDdZfoSLbNAtbC9r9f+HNvsMzSYc=";
    url = "https://github.com/LingDong-/bad-cut-font/releases/download/${version}/BadCutNegative.ttf.zip";
  };

  positiveSrc = fetchurl {
    hash = "sha256-uS9moTaj88FMmSBAS/n1qxJ0TWG09qMNT5mWr0XqtpE=";
    url = "https://github.com/LingDong-/bad-cut-font/releases/download/${version}/BadCutPositive.ttf.zip";
  };

  meta = {
    description = "Bad Cut raw woodcut-inspired Chinese display font family from LingDong Huang";
    homepage = "https://github.com/LingDong-/bad-cut-font";
    license = licenses.ofl;

    longDescription = ''
      Provides Bad Cut from LingDong Huang, an algorithmically generated
      Chinese display typeface that simulates rough woodblock carving on
      Source Han Serif. Includes both the Positive (relief) and Negative
      (intaglio) TrueType styles covering over 6,000 frequent Traditional
      Chinese characters.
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
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/lingdong
    docDir=$out/share/doc/${pname}
    install -Dm444 -t "$fontDir" \
      BadCutPositive.ttf \
      BadCutNegative.ttf
    install -Dm444 -t "$docDir" OFL.TXT

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "劣刻體";
      languages = [ ];
      licenseCost = "free";

      styles = [
        "art"
        "serif"
        "song"
      ];

      vendor = "lingdong";
    };
  };

  unpackPhase = ''
    runHook preUnpack

    unzip -qo "${positiveSrc}"
    unzip -qo "${negativeSrc}"

    runHook postUnpack
  '';
}
