{
  _7zz,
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

  pname = "apple-sf-arabic";
  version = "2.00";

  src = fetchurl {
    hash = "sha256-J2DGLVArdwEsSVF8LqOS7C1MZH/gYJhckn30jRBRl7k=";
    url = "https://devimages-cdn.apple.com/design/resources/download/SF-Arabic.dmg";
  };

  meta = {
    description = "Apple SF Arabic sans-serif font family";
    homepage = "https://developer.apple.com/fonts/";
    license = licenses.apple-fonts-license;

    longDescription = ''
      Provides Apple Developer SF Arabic sans-serif font family.

      Obtain a valid license under the Apple Fonts License Agreement
      before use. Apple limits these fonts to creating user interface
      mock-ups for software products running on Apple platforms, and
      prohibits redistributing the font files or publishing them
      through a binary cache.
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
    _7zz
  ];

  unpackPhase = ''
    runHook preUnpack

    mkdir -p dmg pkg mid payload
    7zz x -y -odmg ${src} >/dev/null
    pkgFile=$(find dmg -name '*.pkg' | head -n 1)
    7zz x -y -opkg "$pkgFile" >/dev/null
    while IFS= read -r -d "" pl; do
      7zz x -y -omid "$pl" >/dev/null
    done < <(find pkg -type f \( -name 'Payload' -o -name 'Payload~' \) -print0)
    while IFS= read -r -d "" cf; do
      7zz x -y -opayload "$cf" >/dev/null
    done < <(find mid -type f -name 'Payload*' -print0)

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    find payload -type f \( -iname '*.otf' -o -iname '*.otc' -o -iname '*.ttf' -o -iname '*.ttc' \) \
      -exec install -Dm444 -t "$out/share/fonts/truetype/apple" {} +

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "SF Arabic";

      languages = [
        "ar"
        "az-ir"
        "ckb"
        "fa"
        "ks"
        "ku-iq"
        "ku-ir"
        "lah"
        "ota"
        "pa-pk"
        "ps-af"
        "ps-pk"
        "sd"
        "ug"
        "ur"
      ];

      licenseCost = "paid";

      notices = [
        {
          level = "caution";

          text = ''
            Apple 开发者字体是专有软件，受 Apple Fonts License Agreement 约束。这个仓库只提供本地构建与安装表达式，不授予额外使用或再分发权利。

            相关限制可以概括为：仅限用于为 Apple 平台软件产品设计用户界面原型，不得用于非 Apple 平台或一般再分发。
          '';
        }
      ];

      styles = [
        "sans"
      ];

      vendor = "apple";
    };
  };
}
