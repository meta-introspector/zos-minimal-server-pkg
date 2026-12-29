# zos-minimal-server-pkg

`zos-minimal-server` packaged as an external Nix flake.

## Build

    nix build
    ./result/bin/zos-minimal-server

Crate dependencies come from the nora registry over HTTPS. `vendor/` is not
tracked. To build with cargo, use the checked-in `.cargo/config.toml`, which
also points cargo at nora.
