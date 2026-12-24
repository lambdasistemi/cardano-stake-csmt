# The Linux release files of cardano-stake-csmt: the AppImage, DEB and RPM of
# the shared packaging of paolino/dev-assets, the AppImage again under its
# stable name, and SHA256SUMS over them. The DEB and the RPM install under
# /opt/cardano-stake-csmt, writable by root alone.
{
  pkgs,
  system,
  mkLinuxArtifacts,
  bundlers,
  packageVersion,
  artifactVersion ? packageVersion,
  package,
}:
let
  name = "cardano-stake-csmt";
  base = "${name}-${artifactVersion}-${system}";
  shared = mkLinuxArtifacts {
    inherit
      pkgs
      system
      bundlers
      artifactVersion
      ;
    version = packageVersion;
    executableName = name;
    # the package takes its name from the program's store folder
    glibcPackage = package;
  };
in
pkgs.runCommand "${base}-linux-artifacts" { } ''
  mkdir -p "$out"
  for kind in AppImage deb rpm; do
    cp ${shared}/${base}.$kind "$out/"
  done
  cp "$out/${base}.AppImage" "$out/${name}.AppImage"
  cd "$out"
  sha256sum ${base}.AppImage ${name}.AppImage ${base}.deb ${base}.rpm > SHA256SUMS
''
