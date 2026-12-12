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

  pname = "hankyoreh-gyeol";
  version = "2.00";

  src = fetchurl {
    hash = "sha256-Z65faKrtcBNhejqx2w7qXOoZpmKANA0/FOdksiMWXcE=";
    url = "https://company.hani.co.kr/download/Hankyoreh-Font-set.zip";
  };

  meta = {
    description = "Hankyoreh Gyeol Korean newspaper body TrueType font family";
    homepage = "https://company.hani.co.kr/cifont.html";
    license = licenses.hankyoreh-gyeol-font-license;

    longDescription = ''
      Provides Hankyoreh Gyeol (HKyolR, HKyolSB, and HKyolB), the Korean
      newspaper body TrueType font family developed by The Hankyoreh and
      Tae System & Typefaces.

      Copyright belongs to The Hankyoreh and Tae System. The Hankyoreh Gyeol
      font rules permit free personal and commercial use and free unmodified
      redistribution, but prohibit charging fees for copying or distribution,
      modifying or selling the font files, and require source attribution
      when used in publications.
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

    install -Dm444 -t $out/share/fonts/truetype/hankyoreh \
      HKyolR.ttf \
      HKyolSB.ttf \
      HKyolB.ttf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "한겨레결체";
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
        "ca"
        "ch"
        "co"
        "da"
        "de"
        "en"
        "es"
        "eu"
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
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "kj"
        "ko"
        "kum"
        "kwm"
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
        "unm"
        "uz"
        "vo"
        "wa"
        "wae"
        "wo"
        "xh"
        "yap"
        "yuw"
        "za"
        "zu"
      ];
      licenseCost = "free";

      notices = [
        {
          level = "note";

          text = ''
            本字体著作权归韩民族日报社（한겨레신문사）与 Tae System（태시스템）所有，免费提供给个人及企业用户并允许自由无偿原样分发。

            禁止以任何理由收取复制或分发费用，禁止非著作权人修改或销售，须按原分发形态使用；用于出版物时须注明字体来源。
          '';

          url = "https://company.hani.co.kr/cifont.html";
        }
      ];

      styles = [
        "serif"
        "song"
      ];

      vendor = "hankyoreh";
    };
  };
}
