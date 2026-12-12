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

  pname = "bookk-myungjo";
  version = "1.2";

  src = fetchurl {
    hash = "sha256-naDhC11guNaLGWKtczHVEvrfMGsTWK90mzkEaZgG4zI=";
    url = "https://file.bookk.co.kr/resources/primaryFiles/fontFile/primaryFile/1740730065948-9526.zip";
  };

  meta = {
    description = "Bookk Myungjo Korean serif TrueType font family from BOOKK";
    homepage = "https://bookk.co.kr/font";
    license = licenses.bookk-font-license;

    longDescription = ''
      Provides Bookk Myungjo in Light and Bold TrueType weights, a Korean
      book serif font family published by BOOKK and produced by Sandoll
      Tium.

      Intellectual property rights belong to Bookk Co., Ltd. The BOOKK font
      license permits free personal and commercial use, but prohibits
      modifying or editing the font files, unauthorized redistribution, and
      paid sale of the font files.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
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

    find . -type f -name 'BookkMyungjo_*.ttf' -exec \
      install -Dm444 -t $out/share/fonts/truetype/bookk {} +

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "부크크 명조";
      languages = [
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "ko"
        "kum"
        "kwm"
        "lg"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "rn"
        "ru"
        "rw"
        "sel"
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
      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "note";

          text = ''
            本字体知识产权归（株）BOOKK（부크크）所有，向个人及企业用户免费开放商用；严禁修改或编辑字体文件、擅自再分发及有偿销售，须按官方原样使用。
          '';

          url = "https://bookk.co.kr/font";
        }
      ];

      styles = [
        "serif"
        "song"
      ];

      vendor = "bookk";
    };
  };
}
