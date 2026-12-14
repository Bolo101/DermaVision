{ pkgs ? import <nixpkgs> {
    config.allowUnfree = true;
    config.android_sdk.accept_license = true;
  }
}:
let
  androidSdk = pkgs.androidenv.androidPkgs.androidsdk;
in
pkgs.mkShell {
  buildInputs = [
    pkgs.jdk21
    androidSdk
    pkgs.glibc
    pkgs.patchelf
  ];
  ANDROID_HOME = "/home/bolo/.android-sdk";
  ANDROID_SDK_ROOT = "/home/bolo/.android-sdk";
  GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=/home/bolo/.android-sdk/build-tools/36.0.0/aapt2";
  shellHook = ''
    if [ ! -d "$HOME/.android-sdk" ]; then
      echo "Copie du SDK Android dans ~ (première fois, ~2 Go)..."
      cp -rL "${androidSdk}/libexec/android-sdk" "$HOME/.android-sdk"
    fi
    chmod -R u+w "$HOME/.android-sdk"

    # Patch aapt2/aapt : corrige l'interpréteur dynamique pour NixOS
    NIX_LD=$(patchelf --print-interpreter "$(which find)")
    for binary in "$HOME/.android-sdk"/build-tools/*/aapt2 "$HOME/.android-sdk"/build-tools/*/aapt; do
      [ -f "$binary" ] && patchelf --set-interpreter "$NIX_LD" "$binary" 2>/dev/null
      [ -f "$binary" ] && patchelf --set-rpath "${pkgs.glibc}/lib" "$binary" 2>/dev/null
    done
  '';
}   