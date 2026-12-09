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

  pname = "projectccs-study-ming-jp";
  version = "1.001";

  src = fetchurl {
    hash = "sha256-tX1YYa5aqqXQS5WfrRcPhcSDEkdfS4CEwWN8V8KB5S8=";
    url = "https://github.com/project-ccs/StudyMing/releases/download/v${version}/StudyMingJP-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-XduvANvBiIslxZZNXwM+oyyOU/rJDvwInFMWGQt3azI=";
    url = "https://raw.githubusercontent.com/project-ccs/StudyMing/v${version}/LICENSE.md";
  };

  meta = {
    description = "Study Ming JP pedagogical serif font";
    homepage = "https://github.com/project-ccs/StudyMing";
    license = licenses.ipa;

    longDescription = ''
      Provides Study Ming JP from the Project on Chinese Character
      Studies, an open-source serif font calibrated to Japanese printing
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
    install -Dm444 ${src} $fontDir/StudyMingJP-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/LICENSE.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "学参明体 JP";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "av"
        "ay"
        "ayc"
        "be"
        "bem"
        "bg"
        "bi"
        "br"
        "bs"
        "ca"
        "ce"
        "ch"
        "co"
        "crh"
        "cs"
        "csb"
        "da"
        "de"
        "dsb"
        "el"
        "en"
        "eo"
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
        "haw"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "ik"
        "io"
        "is"
        "it"
        "ja"
        "ki"
        "kj"
        "kl"
        "ku-tr"
        "kum"
        "kwm"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lt"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mjw"
        "ms"
        "mt"
        "na"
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
        "ny"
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
        "se"
        "sel"
        "sg"
        "sgs"
        "sk"
        "sl"
        "sm"
        "sma"
        "smj"
        "smn"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "ty"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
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
