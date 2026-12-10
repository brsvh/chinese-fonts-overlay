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

  pname = "apple-stix";
  version = "1.10";

  src1 = fetchurl {
    hash = "sha256-pFn6vM78D7VnCe8wf0EDAs6ltqHVR20G+ao3WhJAP8I=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/01cd414c9b2762186e9647976b0735d0919fba22.zip";
  };

  src2 = fetchurl {
    hash = "sha256-SwwrM6cOp6dJ3VnqoJT5jSjHAGfpAFW2ICMTslLlU4s=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/039f4ec886434e4111f4a3086b8ff596c620e896.zip";
  };

  src3 = fetchurl {
    hash = "sha256-aKBB3kVOiZog6X3jM7YVV8n08Z2WeV7UPApTSzxzRdY=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/05b60691eab04c51ed4df60823222373a64f1f15.zip";
  };

  src4 = fetchurl {
    hash = "sha256-qa1OSqM3DN5GscZ3Wx/nc4/RIYm6a5LVFprAN3Ce6po=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/066ddfcd9a69c0320e7f0ebe52f9223aa8819940.zip";
  };

  src5 = fetchurl {
    hash = "sha256-g33oUYh1LESA+oTWDtrJ5by8FBrBnRQ0XLQUeN7Pf9A=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/183ec5223e655bb3c14e94285e7a63c1d49370a7.zip";
  };

  src6 = fetchurl {
    hash = "sha256-0bJaYbQIdL/cYbgOnOndqGOwgQIW8jI/0FAq5+AWpZ0=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/190a7ff57316c2d7ce362e66a1b161afd2602b12.zip";
  };

  src7 = fetchurl {
    hash = "sha256-hZPX4qZ9j8UnJrmq0S/lnQhWWEJDun2VuY0DDmO1WHQ=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/1e5da2dafd957f23aff575e313cfc502ae553e6a.zip";
  };

  src8 = fetchurl {
    hash = "sha256-eQq9XBolxo1VFW5ljA1xWfG2YS083jqgtsTm217OZvw=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/1ed9b3237f06736d6e5d6cf29dbab764b665fb37.zip";
  };

  src9 = fetchurl {
    hash = "sha256-prHE9zoPn4/XL2bUVspP6RYgnqPPPhHc6Ob7CFjxtW0=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/23b809b57b1f646c4621075ec9dcfedec5e14eeb.zip";
  };

  src10 = fetchurl {
    hash = "sha256-JPysExoyVDsZEYjY3CoKdUev9VMowNxqOLc3SyyaOBA=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/2a8e3fd846aa7fbe6ef60be0986f3e6e1766f1d8.zip";
  };

  src11 = fetchurl {
    hash = "sha256-V4CTiUIqcup9rUvgVn2vTWAw5cAWnCuxvJ91xuzsGBo=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/2f06408e5c3f5013e0701d5f5d58e9577bd379d6.zip";
  };

  src12 = fetchurl {
    hash = "sha256-yMfU1qoM/I+2sfFhw6XlDyTOZ0h1a3anugF1ng0Isec=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/35e4c1d1bbc46c5706bdb52c77f68e6d18aef3c4.zip";
  };

  src13 = fetchurl {
    hash = "sha256-NNubC2kV7vJwP4zFlYwsXXrEPpuMr2IdTrkInTCMyXU=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/38a3e5b3176a29053a1e92c39e0b434d8d92a65e.zip";
  };

  src14 = fetchurl {
    hash = "sha256-gEV2oUSU2wYiZR75ifTNO47wduY9n+AdZi3uhpmP0jo=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/45ca6caec4bf25c668c63e6e7763053708d482a0.zip";
  };

  src15 = fetchurl {
    hash = "sha256-D/tEA6w+rBoTXysGJYxS5nKklTqUf0DIR34mV5Byb3U=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/5e74e720cf1ed35c628603743fb9b76b89104d68.zip";
  };

  src16 = fetchurl {
    hash = "sha256-gSfUd3IFtD8s3DlwMZMMCajjtPzMolBsSJt1akRJ+M8=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/69ac4056a91d786afc220abf0df529c75f2a35b6.zip";
  };

  src17 = fetchurl {
    hash = "sha256-Qf8XpTrWykw0mUQzQQ5kSFACD7lHTgAZ87ZOkeD2Jh4=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/794cd01fd429acd304122595aeebb86d099cdbf4.zip";
  };

  src18 = fetchurl {
    hash = "sha256-RtnSlB5jvZ0GqAt7XbCBW744Dqd6Ltkswhe09X7Ujt4=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/7d9f144ea69e5f330d4f0ce6ced843461a85ae6a.zip";
  };

  src19 = fetchurl {
    hash = "sha256-RYp4938flvdeVTjHcJY5aYTwTSIwzgyIiQM4VAJsps4=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/800f80a3b82f3d4da27996bb24ffd2e8cca282e8.zip";
  };

  src20 = fetchurl {
    hash = "sha256-s3J6P4rEMmVAeWeQta7NwOf8lfoneX/HvLn5QiJO2Tg=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/850fd3ad96b16b110f35fd93dfa3d5036c68295d.zip";
  };

  src21 = fetchurl {
    hash = "sha256-9xQerxT1QEPa121tUqpPXBYiB16zfbGDD9rxy4eHBd8=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/a215066dea92cdb0888cdd4309fa98162259fa37.zip";
  };

  src22 = fetchurl {
    hash = "sha256-Yj3dgXCoRKBTDEkh7QRLuyc8Ktj9SIIGXt8byAQ3dBw=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/a31b018fe67a7d6326b6ff3dc15b9ad3ba691f16.zip";
  };

  src23 = fetchurl {
    hash = "sha256-5qVJm7i5PBOS14KJ4qt8Y5WNk783kG9eoxByseKHq6E=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/a34010b954f8c3a97b064f7a4b0951cfb4c4622a.zip";
  };

  src24 = fetchurl {
    hash = "sha256-dF1Jjns61FRaUB74sH9hf2XF/6ThSkRo9vQeKzlBhgA=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/ad06f5ccf27d1763851d066f5153eef32a528f52.zip";
  };

  src25 = fetchurl {
    hash = "sha256-LVN0YY1Uwgu7BoPiAuiBW2uzAZc8STbT2VUDs5V9xlo=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/c110d5b657f37caa24e791514b41f088c65c1c5d.zip";
  };

  src26 = fetchurl {
    hash = "sha256-88JeYWWoeDVBT1webqOIDhZ0CFAiizvCb/EYwuHxXc8=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/e288e66decedfe923e11b5598b357f271e9134e1.zip";
  };

  src27 = fetchurl {
    hash = "sha256-95z5nZYkvDqtoITvyDp+U5wdQRSWEYEfn5R64eG9408=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/f2c7112a417afcdaa7886e7a6727eea9d77307f0.zip";
  };

  src28 = fetchurl {
    hash = "sha256-4BPl8Z1eeQylSlrB3ucTKxTEyI9s75X3h5y6V/9zSus=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/fbd09d27243100e24b4ec2400a9125e0904a5cf5.zip";
  };

  src29 = fetchurl {
    hash = "sha256-2c7NJIzFrbQIHkIxI1aaG5yGQCe+3VaORt61nWW68DY=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/fe25bece7867d6585359a6037a3fbb7acb42bfe7.zip";
  };

  meta = {
    description = "Apple STIX font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed STIX font family.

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
    src6
    src7
    src8
    src9
    src10
    src11
    src12
    src13
    src14
    src15
    src16
    src17
    src18
    src19
    src20
    src21
    src22
    src23
    src24
    src25
    src26
    src27
    src28
    src29
  ];

  unpackPhase = ''
    runHook preUnpack

    unzip -oq ${src1} 'AssetData/*' -d .
    unzip -oq ${src2} 'AssetData/*' -d .
    unzip -oq ${src3} 'AssetData/*' -d .
    unzip -oq ${src4} 'AssetData/*' -d .
    unzip -oq ${src5} 'AssetData/*' -d .
    unzip -oq ${src6} 'AssetData/*' -d .
    unzip -oq ${src7} 'AssetData/*' -d .
    unzip -oq ${src8} 'AssetData/*' -d .
    unzip -oq ${src9} 'AssetData/*' -d .
    unzip -oq ${src10} 'AssetData/*' -d .
    unzip -oq ${src11} 'AssetData/*' -d .
    unzip -oq ${src12} 'AssetData/*' -d .
    unzip -oq ${src13} 'AssetData/*' -d .
    unzip -oq ${src14} 'AssetData/*' -d .
    unzip -oq ${src15} 'AssetData/*' -d .
    unzip -oq ${src16} 'AssetData/*' -d .
    unzip -oq ${src17} 'AssetData/*' -d .
    unzip -oq ${src18} 'AssetData/*' -d .
    unzip -oq ${src19} 'AssetData/*' -d .
    unzip -oq ${src20} 'AssetData/*' -d .
    unzip -oq ${src21} 'AssetData/*' -d .
    unzip -oq ${src22} 'AssetData/*' -d .
    unzip -oq ${src23} 'AssetData/*' -d .
    unzip -oq ${src24} 'AssetData/*' -d .
    unzip -oq ${src25} 'AssetData/*' -d .
    unzip -oq ${src26} 'AssetData/*' -d .
    unzip -oq ${src27} 'AssetData/*' -d .
    unzip -oq ${src28} 'AssetData/*' -d .
    unzip -oq ${src29} 'AssetData/*' -d .

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/opentype/apple \
      AssetData/STIXGeneral.otf \
      AssetData/STIXGeneralBol.otf \
      AssetData/STIXGeneralBolIta.otf \
      AssetData/STIXGeneralItalic.otf \
      AssetData/STIXIntDBol.otf \
      AssetData/STIXIntDReg.otf \
      AssetData/STIXIntSmBol.otf \
      AssetData/STIXIntSmReg.otf \
      AssetData/STIXIntUpBol.otf \
      AssetData/STIXIntUpDBol.otf \
      AssetData/STIXIntUpDReg.otf \
      AssetData/STIXIntUpReg.otf \
      AssetData/STIXIntUpSmBol.otf \
      AssetData/STIXIntUpSmReg.otf \
      AssetData/STIXNonUni.otf \
      AssetData/STIXNonUniBol.otf \
      AssetData/STIXNonUniBolIta.otf \
      AssetData/STIXNonUniIta.otf \
      AssetData/STIXSizFiveSymReg.otf \
      AssetData/STIXSizFourSymBol.otf \
      AssetData/STIXSizFourSymReg.otf \
      AssetData/STIXSizOneSymBol.otf \
      AssetData/STIXSizOneSymReg.otf \
      AssetData/STIXSizThreeSymBol.otf \
      AssetData/STIXSizThreeSymReg.otf \
      AssetData/STIXSizTwoSymBol.otf \
      AssetData/STIXSizTwoSymReg.otf \
      AssetData/STIXVar.otf \
      AssetData/STIXVarBol.otf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "STIX";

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
        "cy"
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
        "ki"
        "kj"
        "kl"
        "ku-tr"
        "kum"
        "kwm"
        "la"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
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
        "shs"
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
        "szl"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "ty"
        "uk"
        "und-zmth"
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
        "serif"
        "symbol"
      ];

      vendor = "apple";
    };
  };
}
