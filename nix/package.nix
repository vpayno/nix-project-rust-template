{
  lib,
  meta,
  pkg-config,
  pname,
  rustPlatform,
  version,
}:
rustPlatform.buildRustPackage (_finalAttrs: {
  inherit pname version meta;

  src = lib.cleanSource ./..;

  cargoLock.lockFile = ../Cargo.lock;

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
  ];

  cargoBuildType = "release";

  verbose = true;

  doCheck = true;
})
