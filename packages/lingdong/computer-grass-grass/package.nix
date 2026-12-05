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

  pname = "lingdong-computer-grass-grass";
  version = "0.0";

  meta = {
    description = "Computer Grass algorithmic Chinese cursive calligraphy font from LingDong Huang";
    homepage = "https://github.com/LingDong-/computer-grass";
    license = licenses.arphicpl;

    longDescription = ''
      Provides Computer Grass (Grass style) from LingDong Huang, an
      algorithmically generated Chinese calligraphy typeface simulating
      cursive grass script brushwork via a parametric physics system over
      MakeMeAHanzi skeletons. Covers over 6,000 frequent Traditional Chinese
      characters under the Arphic Public License.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-X136XlCRFBCyVDF/Q0xF+cDsoV0c7cAqPVlX0HUTuX4=";
    url = "https://github.com/LingDong-/computer-grass/releases/download/${version}/ComputerGrassGrass.ttf.zip";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/lingdong
    docDir=$out/share/doc/${pname}
    install -Dm444 -t "$fontDir" ComputerGrassGrass.ttf
    install -Dm444 -t "$docDir" ARPHICPL.TXT

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "擬草體·草";
      languages = [ ];
      licenseCost = "free";

      styles = [
        "cal"
      ];

      vendor = "lingdong";
    };
  };

  sourceRoot = ".";
}
