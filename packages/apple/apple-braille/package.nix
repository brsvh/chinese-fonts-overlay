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

  pname = "apple-apple-braille";
  version = "1.00";

  src1 = fetchurl {
    hash = "sha256-KOW4wcyLzLbA7+WI2fOVdw4rr45sAp4FqjigvzzSJwg=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/18c9a58c187d2a126382272e98f8e2250b960c52.zip";
  };

  src2 = fetchurl {
    hash = "sha256-tV/iHOVYhKEvIhIGIbKmck3RB3iPrB8DJHn11bg05Ts=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/1bf63cdd8bab45e6f8f7be4ea3b9bfd6d1a17477.zip";
  };

  src3 = fetchurl {
    hash = "sha256-zvean65376/YuHM2iP9USuw8GACwAMaULU9vOuzwGTk=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/38b08edc3fa023e1cd1c59e161ee491c1d3792ba.zip";
  };

  src4 = fetchurl {
    hash = "sha256-hSVNbOtvZ+ulvt2+vosA7IKS2KoCNf4aTLsiNEYIRi8=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/66fdfecaabda7b24eb1985ba780a99409986e4e5.zip";
  };

  src5 = fetchurl {
    hash = "sha256-49IXb1fd2ee8jGdV0xhz1bZh/+52ZzjtroPmAOeWCUI=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/940c10f1e79d2bf3fc3b7055e4492491ede3e57c.zip";
  };

  meta = {
    description = "Apple Apple Braille font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed Apple Braille font family.

      Obtain a valid license under the Software License Agreement for
      macOS before use. Use these fonts only while running macOS on
      Apple-branded hardware, check per-font embedding restrictions
      before embedding, and do not redistribute the font files or
      publish them through a binary cache.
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
    version
    ;

  nativeBuildInputs = [
    unzip
  ];

  srcs = [
    src1
    src2
    src3
    src4
    src5
  ];

  unpackPhase = ''
    runHook preUnpack

    unzip -oq ${src1} 'AssetData/*' -d .
    unzip -oq ${src2} 'AssetData/*' -d .
    unzip -oq ${src3} 'AssetData/*' -d .
    unzip -oq ${src4} 'AssetData/*' -d .
    unzip -oq ${src5} 'AssetData/*' -d .

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/apple \
      AssetData/AppleBraille-Outline6Dot.ttf \
      AssetData/AppleBraille-Outline8Dot.ttf \
      AssetData/AppleBraille-Pinpoint6Dot.ttf \
      AssetData/AppleBraille-Pinpoint8Dot.ttf \
      AssetData/AppleBraille.ttf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Apple Braille";

      languages = [ ];

      licenseCost = "paid";

      notices = [
        {
          level = "caution";

          text = ''
            Apple 字体是专有软件，受 Software License Agreement for macOS 约束。这个仓库只提供本地构建与安装表达式，不授予额外使用或再分发权利。

            相关限制可以概括为：您只能在运行 macOS 的 Apple 品牌计算机上使用它们，且文档嵌入须遵循各字体文件附带的嵌入限制。
          '';
        }
      ];

      styles = [
        "symbol"
      ];

      vendor = "apple";
    };
  };
}
