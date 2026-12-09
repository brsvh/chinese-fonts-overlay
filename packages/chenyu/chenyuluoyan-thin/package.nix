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

  pname = "chenyu-chenyuluoyan-thin";
  version = "2.0";

  src = fetchurl {
    hash = "sha256-EonkKm0eyZXQyyOu6J78afyVdJ+9VKYQBXo+mS3EU9s=";
    url = "https://github.com/Chenyu-otf/chenyuluoyan_thin/releases/download/v${version}/ChenYuluoyan-2.0-Thin.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-OTcyUS0mWPpYQd+q0yXgAsy2dVuQN6gYUAQ0wKXEptE=";
    url = "https://raw.githubusercontent.com/Chenyu-otf/chenyuluoyan_thin/v${version}/license.txt";
  };

  meta = {
    description = "ChenYuluoyan Thin Traditional Chinese handwriting font";
    homepage = "https://github.com/Chenyu-otf/chenyuluoyan_thin";
    license = licenses.ofl;

    longDescription = ''
      Provides ChenYuluoyan Thin, a slender Traditional Chinese
      handwriting font created by Liu Wei-Chen and Wang Li-Yu.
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

    fontDir=$out/share/fonts/truetype/chenyu
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/ChenYuluoyan-2.0-Thin.ttf
    install -Dm444 ${licenseSrc} $docDir/license.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "辰宇落雁體";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "br"
        "bs"
        "ch"
        "cs"
        "cy"
        "dsb"
        "eo"
        "es"
        "et"
        "eu"
        "fi"
        "fil"
        "fj"
        "fur"
        "gl"
        "ho"
        "hr"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "io"
        "it"
        "ki"
        "kj"
        "kw"
        "kwm"
        "la"
        "li"
        "mg"
        "ms"
        "na"
        "ng"
        "nhn"
        "nl"
        "nr"
        "nso"
        "ny"
        "om"
        "pap-an"
        "pap-aw"
        "rm"
        "rn"
        "rw"
        "sc"
        "sg"
        "sk"
        "sl"
        "sma"
        "smj"
        "sn"
        "ss"
        "st"
        "sv"
        "sw"
        "tn"
        "ts"
        "ty"
        "uz"
        "vo"
        "vot"
        "xh"
        "yap"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "handwritten"
      ];

      vendor = "chenyu";
    };
  };
}
