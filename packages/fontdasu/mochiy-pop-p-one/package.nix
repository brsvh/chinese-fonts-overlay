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

  pname = "mochiy-pop-p-one";
  rev = "abfad63da547669df885d84269b5c1d5d3b913a5";
  version = "2.000";

  licenseSrc = fetchurl {
    hash = "sha256-EGDl2Txig/Jpj99oXJpD/040G5aQkqMO3udMGGu6kDM=";
    url = "https://raw.githubusercontent.com/fontdasu/Mochiypop/${rev}/OFL.txt";
  };

  meta = {
    description = "Mochiy Pop P One proportional rounded Japanese pop font from FONTDASU";

    homepage = [
      "https://fontdasu.com/1750/"
      "https://github.com/fontdasu/Mochiypop"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Mochiy Pop P One Regular from FONTDASU (Tadano Bonji), the
      proportional-spacing companion to Mochiy Pop One with tightened kana
      and symbol metrics for displays, posters, and comics.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-ADEkOqEpDGPHVR+M3waxYxpccgM9ErK3xZXmBmAAclI=";
    url = "https://raw.githubusercontent.com/fontdasu/Mochiypop/${rev}/fonts/ttf/MochiyPopPOne-Regular.ttf";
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

    fontDir=$out/share/fonts/truetype/fontdasu
    docDir=$out/share/doc/${pname}
    install -Dm444 $src "$fontDir/MochiyPopPOne-Regular.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "モッチーポップ P One";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "br"
        "ch"
        "da"
        "de"
        "en"
        "es"
        "eu"
        "fil"
        "fj"
        "fo"
        "fur"
        "fy"
        "gd"
        "gl"
        "gv"
        "ho"
        "ht"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "kj"
        "kwm"
        "lb"
        "li"
        "lij"
        "mg"
        "mjw"
        "ms"
        "nb"
        "nds"
        "ng"
        "nl"
        "nn"
        "no"
        "nr"
        "oc"
        "om"
        "pap-an"
        "pap-aw"
        "pt"
        "rm"
        "rn"
        "rw"
        "sc"
        "sg"
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "to"
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
        "wa"
        "wae"
        "xh"
        "yap"
        "yuw"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "hei"
        "rounded"
        "sans"
      ];

      vendor = "fontdasu";
    };
  };
}
