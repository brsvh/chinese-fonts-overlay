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

  pname = "ayaka14732-fanwun-hak";
  version = "2.100";

  src = fetchurl {
    hash = "sha256-cbLuq3xQBTBak6kA3bVnKY/07n5UvDwKgTXDwpOBCMg=";
    url = "https://github.com/ayaka14732/FanWunHak/releases/download/v${version}/FanWunHak.zip";
  };

  meta = {
    description = "FanWunHak Simplified-to-Traditional Chinese sans-serif fonts";
    homepage = "https://github.com/ayaka14732/FanWunHak";
    license = licenses.ofl;

    longDescription = ''
      Provides FanWunHak in seven weights, a context-sensitive
      Simplified-to-Traditional Chinese sans-serif font family derived
      from GenYoGothic using OpenCC conversion rules.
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

  nativeBuildInputs = [
    unzip
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/ayaka14732 \
      FanWunHak-B.ttf \
      FanWunHak-EL.ttf \
      FanWunHak-H.ttf \
      FanWunHak-L.ttf \
      FanWunHak-M.ttf \
      FanWunHak-N.ttf \
      FanWunHak-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "繁媛黑體";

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
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "hei"
        "sans"
      ];

      vendor = "ayaka14732";
    };
  };
}
