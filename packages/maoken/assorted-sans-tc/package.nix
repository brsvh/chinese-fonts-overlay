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

  pname = "maoken-assorted-sans-tc";
  version = "0.90";

  src = fetchurl {
    hash = "sha256-KteKn/DsRiRyWTQshp7aZX37oQAJ+coZOI6JIJXn0NQ=";
    url = "https://github.com/Skr-ZERO/MaokenAssortedSans-TC/releases/download/v${version}/MaokenAssortedSans-TC.otf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-Y8Tm7NqE3KIvvGrILVc3QvO22FMv4wzhl5GBZ08Ino4=";
    url = "https://raw.githubusercontent.com/Skr-ZERO/MaokenAssortedSans-TC/v${version}/README.md";
  };

  meta = {
    description = "Maoken Assorted Sans TC Traditional Chinese display font";
    homepage = "https://github.com/Skr-ZERO/MaokenAssortedSans-TC";
    license = licenses.ofl;

    longDescription = ''
      Provides Maoken Assorted Sans TC, the Traditional Chinese branch of
      the marker-style display font derived from Nishiki-teki by Skr-ZERO.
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
    install -Dm444 ${src} $fontDir/MaokenAssortedSans-TC.otf
    install -Dm444 ${licenseSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "貓啃什錦黑 TC";

      languages = [
        "aa"
        "ab"
        "af"
        "agr"
        "ak"
        "an"
        "ar"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "az-ir"
        "ba"
        "be"
        "bem"
        "ber-dz"
        "bg"
        "bi"
        "bin"
        "bm"
        "br"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "chm"
        "co"
        "cop"
        "crh"
        "cs"
        "csb"
        "cu"
        "cv"
        "cy"
        "da"
        "de"
        "dsb"
        "ee"
        "el"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fa"
        "fat"
        "ff"
        "fi"
        "fil"
        "fj"
        "fo"
        "fr"
        "fur"
        "fy"
        "ga"
        "gd"
        "gl"
        "gn"
        "gv"
        "ha"
        "haw"
        "he"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "hy"
        "hz"
        "ia"
        "id"
        "ie"
        "ig"
        "ik"
        "io"
        "is"
        "it"
        "ja"
        "ka"
        "kaa"
        "kab"
        "ki"
        "kj"
        "kk"
        "kl"
        "kr"
        "ku-am"
        "ku-tr"
        "kum"
        "kv"
        "kw"
        "kwm"
        "ky"
        "la"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lis"
        "ln"
        "lt"
        "lv"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mi"
        "miq"
        "mjw"
        "mk"
        "mn-mn"
        "mo"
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
        "nv"
        "ny"
        "oc"
        "om"
        "os"
        "osa"
        "pap-an"
        "pap-aw"
        "pgl"
        "pl"
        "pt"
        "qu"
        "quz"
        "rif"
        "rm"
        "rn"
        "ro"
        "ru"
        "rw"
        "sah"
        "sc"
        "sco"
        "se"
        "sel"
        "sg"
        "sgs"
        "sh"
        "shs"
        "sk"
        "sl"
        "sm"
        "sma"
        "smj"
        "smn"
        "sms"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "szl"
        "tg"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "tt"
        "tw"
        "ty"
        "tyv"
        "uk"
        "und-zmth"
        "unm"
        "uz"
        "ve"
        "vi"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
        "xh"
        "yap"
        "yi"
        "yo"
        "yuw"
        "za"
        "zu"
      ];

      licenseCost = "free";

      notices = [
        {
          level = "note";

          text = ''
            上游声明采用 SIL OFL 1.1，并在 README 中附加说明禁止变相收费、禁止用于违反法律法规与公序良俗的场景，且衍生名称不得使用「什錦」「Assorted」。
          '';
          url = "https://github.com/Skr-ZERO/MaokenAssortedSans-TC/blob/v0.90/README.md";
        }
      ];

      styles = [
        "art"
        "handwritten"
        "sans"
      ];

      vendor = "maoken";
    };
  };
}
