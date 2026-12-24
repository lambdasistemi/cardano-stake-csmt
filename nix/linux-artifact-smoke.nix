# The shared smoke of paolino/dev-assets on the release files, after the checks
# of the two files only this project has: SHA256SUMS and the stable AppImage.
{ pkgs, sharedSmoke }:
let
  sharedExe = pkgs.lib.getExe sharedSmoke;
in
pkgs.writeShellApplication {
  name = "linux-artifact-smoke";
  runtimeInputs = [ pkgs.coreutils ];
  text = ''
    # every option of the shared smoke takes a value
    artifactsDir=""
    artifactVersion=""
    options=()
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --artifacts-dir) artifactsDir="$2" ;;
        --artifact-version)
          artifactVersion="$2"
          options+=("$1" "$2")
          ;;
        *) options+=("$1" "$2") ;;
      esac
      shift 2
    done
    test -n "$artifactsDir"
    test -n "$artifactVersion"
    artifactsDir="$(cd "$artifactsDir" && pwd)"

    tmpDir="$(mktemp -d)"
    trap 'rm -rf "$tmpDir"' EXIT

    prefix="cardano-stake-csmt-$artifactVersion-x86_64-linux"
    (cd "$artifactsDir" && sha256sum --check --strict SHA256SUMS)
    cmp "$artifactsDir/$prefix.AppImage" "$artifactsDir/cardano-stake-csmt.AppImage"

    # the shared smoke refuses the AppImage under its second name
    for kind in AppImage deb rpm; do
      cp "$artifactsDir/$prefix.$kind" "$tmpDir/"
    done
    ${sharedExe} --artifacts-dir "$tmpDir" "''${options[@]}"
  '';
}
