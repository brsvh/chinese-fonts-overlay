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

  pname = "babelstone-jurchen-beijing";
  version = "1.001";

  meta = {
    description = "Jurchen Beijing PUA scan font from the National Library of China manuscript";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/JurchenScan.html"
    ];

    license =
      licenses.babelstone-free-non-resale-license;

    longDescription = ''
      Provides Jurchen Beijing from BabelStone, a Private Use Area scan font
      derived from the Sino-Jurchen Vocabulary manuscript held at the National
      Library of China in Beijing. Free for personal and commercial use and
      redistribution, provided the font is not sold on its own.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-R87Hw7KEwOYAusDg/EAJlO+kgeb52g/1Ke09123GYvw=";
    url = "https://www.babelstone.co.uk/Fonts/Download/JurchenBeijing.ttf";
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

    fontDir=$out/share/fonts/truetype/babelstone
    install -Dm444 $src "$fontDir/JurchenBeijing.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Jurchen Beijing";

      languages = [
        "bem"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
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
            上游页面声明本字体可免费用于个人与商业用途，并允许单独或随免费/商业软件包再分发，但禁止将字体文件本身单独售卖，且未明确授予修改字体的权限。
          '';

          url = "https://www.babelstone.co.uk/Fonts/JurchenScan.html";
        }
      ];

      styles = [
        "cal"
        "handwritten"
      ];

      vendor = "babelstone";
    };
  };
}
