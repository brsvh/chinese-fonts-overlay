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

  pname = "ayaka14732-fanwun-hak-tw";
  version = "2.100";

  src = fetchurl {
    hash = "sha256-K5c8fVFGkE7W//4EQuzuzZZzJMzSsN6Z6YaVe5J4Ybc=";
    url = "https://github.com/ayaka14732/FanWunHak/releases/download/v${version}/FanWunHak-TW.zip";
  };

  meta = {
    description = "FanWunHak TW Simplified-to-Traditional Chinese sans-serif fonts";
    homepage = "https://github.com/ayaka14732/FanWunHak";
    license = licenses.ofl;

    longDescription = ''
      Provides FanWunHak TW in seven weights, a Taiwan-standard variant of
      the context-sensitive Simplified-to-Traditional Chinese sans-serif
      font family derived from GenYoGothic.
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
      FanWunHak-TW-B.ttf \
      FanWunHak-TW-EL.ttf \
      FanWunHak-TW-H.ttf \
      FanWunHak-TW-L.ttf \
      FanWunHak-TW-M.ttf \
      FanWunHak-TW-N.ttf \
      FanWunHak-TW-R.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "繁媛黑體 TW";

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
