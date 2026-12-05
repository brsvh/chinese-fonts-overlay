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

  pname = "lingdong-computer-grass-regular";
  version = "0.0";

  meta = {
    description = "Computer Grass Regular algorithmic Chinese calligraphy font from LingDong Huang";
    homepage = "https://github.com/LingDong-/computer-grass";
    license = licenses.arphicpl;

    longDescription = ''
      Provides Computer Grass Regular from LingDong Huang, an algorithmically
      generated Chinese calligraphy typeface simulating regular script
      brushwork via a parametric physics system over MakeMeAHanzi skeletons.
      Covers over 6,000 frequent Traditional Chinese characters under the
      Arphic Public License.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-A8to509aeMkU6IH94If2vPMDDv4E++A/gogJS3PwB6M=";
    url = "https://github.com/LingDong-/computer-grass/releases/download/${version}/ComputerGrassRegular.ttf.zip";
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
    install -Dm444 -t "$fontDir" ComputerGrassRegular.ttf
    install -Dm444 -t "$docDir" ARPHICPL.TXT

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "擬草體·楷";
      languages = [ ];
      licenseCost = "free";

      styles = [
        "cal"
        "kai"
      ];

      vendor = "lingdong";
    };
  };

  sourceRoot = ".";
}
