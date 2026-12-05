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

  pname = "lingdong-duct-tape";
  version = "0.0";

  irregularSrc = fetchurl {
    hash = "sha256-dNqpi0PSvCVKbDare5jzWeatmaRC16Lwijk9QHiqD+I=";
    url = "https://github.com/LingDong-/duct-tape-font/releases/download/v${version}/DuctTapeIrregular.ttf.zip";
  };

  regularSrc = fetchurl {
    hash = "sha256-9jdmlg7o/PLdoOX+ibULzoBIbSLEOQLaoPfJcu5iNQU=";
    url = "https://github.com/LingDong-/duct-tape-font/releases/download/v${version}/DuctTapeRegular.ttf.zip";
  };

  meta = {
    description = "Duct Tape force-directed Chinese display font family from LingDong Huang";
    homepage = "https://github.com/LingDong-/duct-tape-font";
    license = licenses.arphicpl;

    longDescription = ''
      Provides Duct Tape from LingDong Huang, an algorithmically generated
      Chinese display typeface created by applying force-directed physics
      simulation and subtle brushstroke effects to MakeMeAHanzi skeletons.
      Includes both the Regular (octilinear) and Irregular TrueType styles
      covering over 6,000 frequent Traditional Chinese characters under the
      Arphic Public License.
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
      DuctTapeRegular.ttf \
      DuctTapeIrregular.ttf
    install -Dm444 -t "$docDir" ARPHICPL.TXT

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "膠帶體";
      languages = [ ];
      licenseCost = "free";

      styles = [
        "art"
      ];

      vendor = "lingdong";
    };
  };

  unpackPhase = ''
    runHook preUnpack

    unzip -qo "${regularSrc}"
    unzip -qo "${irregularSrc}"

    runHook postUnpack
  '';
}
