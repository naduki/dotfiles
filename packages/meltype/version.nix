# Meltype のバージョンを src/Directory.Build.props (無ければ src/Meltype.Core/Meltype.Core.csproj) の <Version> から読む。
# 読めなければ "unstable" にする (ビルド自体は止めない)。
{ lib, src }:
let
  readVersion =
    path:
    if builtins.pathExists path then
      builtins.match ".*<Version>([^<]+)</Version>.*" (builtins.readFile path)
    else
      null;
  m =
    let
      props = readVersion "${src}/src/Directory.Build.props";
    in
    if props != null then props else readVersion "${src}/src/Meltype.Core/Meltype.Core.csproj";
in
if m == null then "unstable" else lib.head m
