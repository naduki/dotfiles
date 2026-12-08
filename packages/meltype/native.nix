# Meltype の本体 (C# の Meltype.Core を NativeAOT にした libMeltypeNative.so)。
# native/build-core-linux.sh の「本体 (C#, NativeAOT) をビルド」に相当する。
#
# NuGet のパッケージは参照していない (PackageReference が無い) ので、nugetDeps は要らない。
# NativeAOT のコンパイラ (Microsoft.DotNet.ILCompiler など) は nixpkgs の .NET SDK に同梱されている。
{
  lib,
  callPackage,
  buildDotnetModule,
  dotnetCorePackages,
  clang,
  lld,
  zlib,
  icu,
  patchelf,
  src,
}:
buildDotnetModule {
  pname = "meltype-native";
  version = callPackage ./version.nix { inherit src; };
  inherit src;

  # 1.7.0 で src/Meltype.Mac.Native から名前が変わった (AssemblyName は MeltypeNative のまま)
  projectFile = "src/Meltype.Core.CApi/Meltype.Core.CApi.csproj";
  dotnet-sdk = dotnetCorePackages.sdk_11_0;
  dotnet-runtime = null;

  selfContainedBuild = true;
  dotnetFlags = [
    "-p:PublishAot=true"
    "-p:NativeLib=Shared"
    "-p:StripSymbols=true"
  ];
  executables = [ ];

  nativeBuildInputs = [
    clang
    lld
    patchelf
  ];
  buildInputs = [
    zlib
    icu
  ];

  # buildDotnetModule の既定の配置 ($out/lib/meltype-native/) から、必要な .so だけを残す。
  # (.NET 11 から NativeAOT の共有ライブラリに lib プレフィックスが付くため libMeltypeNative.so になる)
  postInstall = ''
    so="$out/lib/meltype-native/libMeltypeNative.so"
    if [[ ! -f "$so" ]]; then
      echo "libMeltypeNative.so が見つかりません" >&2
      find "$out" >&2
      exit 1
    fi
    mv "$so" "$out/lib/libMeltypeNative.so"
    rm -rf "$out/lib/meltype-native"
  '';

  # InvariantGlobalization が false なので、.NET のランタイムは起動時に ICU (libicuuc.so.*) を dlopen する。
  # NixOS には決まった場所の ICU が無く、見つからないと読み込んだ fcitx5 ごと落ちるので、RUNPATH に足す。
  # (DT_NEEDED に無いので fixup の shrink-rpath で消される。そのため fixup の後で足す)
  postFixup = ''
    patchelf --add-rpath "${lib.getLib icu}/lib" "$out/lib/libMeltypeNative.so"
  '';

  meta = {
    description = "Meltype core library (NativeAOT build of Meltype.Core)";
    homepage = "https://github.com/yksr-melt/Meltype";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" "aarch64-linux" ];
  };
}
