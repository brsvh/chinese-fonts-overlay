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

  pname = "maoken-wd-xl-lubrifont-jps";
  version = "2.100";

  src = fetchurl {
    hash = "sha256-AOsdcCMGc34lUy+Qruu0ALSnNzveqjLthKgFZNOA/kg=";
    url = "https://github.com/NightFurySL2001/WD-XL-font/releases/download/v${version}/WD-XLLubrifontJPS-Regular.otf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-wUJiebw43eKjm+1221TpPJ8trzr/lgvmI4Kh7+tLMOU=";
    url = "https://raw.githubusercontent.com/NightFurySL2001/WD-XL-font/v${version}/OFL.txt";
  };

  meta = {
    description = "WD-XL Lubrifont JPS rounded Chinese display font";
    homepage = "https://github.com/NightFurySL2001/WD-XL-font";
    license = licenses.ofl;

    longDescription = ''
      Provides WD-XL Lubrifont JPS, a condensed rounded display font
      expanded from ZCOOL QingKe HuangYou for Simplified Chinese,
      Traditional Chinese, and Japanese by NightFurySL2001.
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

    fontDir=$out/share/fonts/opentype/maoken
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/WD-XLLubrifontJPS-Regular.otf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "WD-XL 滑油字 JPS";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "br"
        "ch"
        "co"
        "da"
        "de"
        "el"
        "en"
        "es"
        "et"
        "eu"
        "fi"
        "fil"
        "fj"
        "fo"
        "fr"
        "fur"
        "fy"
        "gd"
        "gl"
        "gv"
        "ho"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "ja"
        "kj"
        "kum"
        "kw"
        "kwm"
        "la"
        "lb"
        "lg"
        "li"
        "lij"
        "mfe"
        "mg"
        "mhr"
        "mjw"
        "ms"
        "nb"
        "nds"
        "ng"
        "nhn"
        "niu"
        "nl"
        "nn"
        "no"
        "nr"
        "nso"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pt"
        "qu"
        "quz"
        "rm"
        "rn"
        "ru"
        "rw"
        "sc"
        "sel"
        "sg"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tn"
        "tpi"
        "ts"
        "ty"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "wo"
        "xh"
        "yap"
        "yuw"
        "za"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "rounded"
        "sans"
      ];

      vendor = "maoken";
    };
  };
}
