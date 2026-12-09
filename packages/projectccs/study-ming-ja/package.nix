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

  pname = "projectccs-study-ming-ja";
  version = "1.001";

  src = fetchurl {
    hash = "sha256-FQdMWNxJAaVpiy3asNy5Uv4jMkksgbLEPkCW8XNWIJY=";
    url = "https://github.com/project-ccs/StudyMing/releases/download/v${version}/StudyMingJA-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-XduvANvBiIslxZZNXwM+oyyOU/rJDvwInFMWGQt3azI=";
    url = "https://raw.githubusercontent.com/project-ccs/StudyMing/v${version}/LICENSE.md";
  };

  meta = {
    description = "Study Ming JA pedagogical serif font";
    homepage = "https://github.com/project-ccs/StudyMing";
    license = licenses.ipa;

    longDescription = ''
      Provides Study Ming JA from the Project on Chinese Character
      Studies, an open-source serif font calibrated to Japanese textbook
      educational glyph standards under the IPA Font License 1.0.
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
    install -Dm444 ${src} $fontDir/StudyMingJA-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/LICENSE.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "学参明体 JA";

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
        "cs"
        "csb"
        "da"
        "de"
        "dsb"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fi"
        "fil"
        "fj"
        "fo"
        "fur"
        "fy"
        "gd"
        "gl"
        "gv"
        "haw"
        "ho"
        "hsb"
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
        "ku-tr"
        "kum"
        "kwm"
        "lb"
        "li"
        "lij"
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
        "pl"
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
        "sk"
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tk"
        "tn"
        "to"
        "tpi"
        "ts"
        "ty"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "xh"
        "yap"
        "yuw"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "serif"
        "song"
      ];

      vendor = "projectccs";
    };
  };
}
