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
    pkgs.jdk17
    androidSdk
    pkgs.glibc
  ];
  ANDROID_HOME = "$HOME/.android-sdk";
  ANDROID_SDK_ROOT = "$HOME/.android-sdk";
  GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=$HOME/.android-sdk/build-tools/36.0.0/aapt2";
  shellHook = ''
    if [ ! -d "$HOME/.android-sdk" ]; then
      echo "Copie du SDK Android dans ~ (première fois, ~2 Go)..."
      cp -rL "${androidSdk}/libexec/android-sdk" "$HOME/.android-sdk"
    fi
  '';
}   