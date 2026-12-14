{
  lib,
  rustPlatform,
  coreutils,
  pkg-config,
  libglvnd,
  vulkan-loader,
  libgbm,
  libinput,
  seatd,
  libxkbcommon,
  pam,
  libpulseaudio,
  ddcutil,
  systemd,
  wayland,
  polkit,
  glib,
  src,
  version ? "0.0.0+unknown",
  buildIdentity ? "nix.unknown",
}:

rustPlatform.buildRustPackage {
  pname = "larks-compositor";
  inherit version src;
  sourceRoot = "source/compositor";
  LARKS_BUILD_VERSION = buildIdentity;

  cargoLock = {
    # Keep evaluation-time lock parsing on the flake source. `src` is a
    # filtered store path that is materialized for the build, and recent Nix
    # versions do not guarantee that it exists while import-cargo-lock reads
    # the lock file during evaluation.
    lockFile = ../compositor/Cargo.lock;
    outputHashes = {
      "smithay-0.7.0" = "sha256-+Ey/zDrbQhw3FkY3Qn+NBaDofTr57KfZ919csFFXP10=";
      "smithay-drm-extras-0.1.0" = "sha256-+Ey/zDrbQhw3FkY3Qn+NBaDofTr57KfZ919csFFXP10=";
    };
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libglvnd
    libgbm
    libinput
    seatd
    libxkbcommon
    pam
    libpulseaudio
    ddcutil
    systemd
    wayland
    polkit
    glib
  ];

  cargoBuildFlags = [
    "--workspace"
    "--features"
    "larks/flutter"
    "--bins"
  ];

  doCheck = true;
  nativeCheckInputs = [ coreutils ];
  LARKS_TEST_CAT = "${coreutils}/bin/cat";
  cargoTestFlags = [
    "--workspace"
    "--features"
    "larks/flutter"
  ];

  postInstall = ''
    test -x $out/bin/larksd
    test -x $out/bin/larksctl
    test -x $out/bin/larks-portal
  '';

  # EGL, Vulkan, PAM, PulseAudio, and DDC support are loaded with dlopen rather than
  # recorded as ELF dependencies. Give those sonames deterministic Nix-store
  # locations instead of relying on a host-global /usr/lib search path.
  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libglvnd
        vulkan-loader
        pam
        libpulseaudio
        ddcutil
      ]
    } $out/bin/larksd
  '';

  meta = {
    description = "Native compositor and portal processes for Larks";
    homepage = "https://github.com/Reixo0/larks";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" ];
  };
}
