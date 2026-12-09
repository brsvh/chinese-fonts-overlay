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

  pname = "projectccs-study-kaai-hk";
  version = "1.001";

  src = fetchurl {
    hash = "sha256-6lofoTOFjGZVE6RmsiMI03ViX4DS8ylIiuyUVbml+NU=";
    url = "https://github.com/project-ccs/StudyKaai/releases/download/v${version}/StudyKaaiHK-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-GhxZbylfva5NO1f8vre6mUrSfQRuJOSuiSdri1oH78o=";
    url = "https://raw.githubusercontent.com/project-ccs/StudyKaai/v${version}/LICENSE.md";
  };

  meta = {
    description = "Study Kaai HK Hong Kong pedagogical regular-script font";
    homepage = "https://github.com/project-ccs/StudyKaai";
    license = licenses.ofl;

    longDescription = ''
      Provides Study Kaai HK from the Project on Chinese Character
      Studies, a regular-script Kai font calibrated to Hong Kong Education
      Bureau glyph standards and derived from CNS11643 Kai.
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

    fontDir=$out/share/fonts/truetype/projectccs
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/StudyKaaiHK-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/LICENSE.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "学参楷体 HK";

      languages = [
        "bem"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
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
        "kai"
      ];

      vendor = "projectccs";
    };
  };
}
