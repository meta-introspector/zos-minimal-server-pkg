{
  description = "zos-minimal-server packaged as an external flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/0954f7ee2f6bb3dc7d4e3d0d8bcb8fd4bde4cfc5";
    flake-utils.url = "github:numtide/flake-utils/11707dc2f618dd54ca8739b309ec4fc024de578b";
    crane.url = "github:ipetkov/crane/8833b7dc3c7426ce1110ed6fed31b6f63d74f2dc";
  };

  outputs = { self, nixpkgs, flake-utils, crane }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        craneLibOrig = crane.mkLib pkgs;
        # Crates come from nora, the local registry, over HTTPS. Cargo.lock names
        # the crates.io source, so point that source's downloads at nora; the
        # sha256 in Cargo.lock still checks the bytes.
        craneLib = craneLibOrig.appendCrateRegistries [
          (craneLibOrig.registryFromDownloadUrl {
            indexUrl = "https://github.com/rust-lang/crates.io-index";
            dl = "https://solana.solfunmeme.com/nora/cargo/api/v1/crates/{crate}/{version}/download";
          })
        ];
        # Exclude local offline vendoring and the local cargo config (which
        # points cargo at nora) so the sandbox build uses crane's vendor dir.
        src = pkgs.lib.cleanSourceWith {
          src = ./.;
          filter = path: type:
            let rel = baseNameOf path;
            in rel != ".cargo" && rel != "vendor" && rel != "result";
        };
        commonArgs = {
          inherit src;
          strictDeps = true;
          doCheck = false;
        };
        cargoArtifacts = craneLib.buildDepsOnly commonArgs;
      in
      {
        packages.zos-minimal-server = craneLib.buildPackage (commonArgs // {
          inherit cargoArtifacts;
          pname = "zos-minimal-server";
          version = "1.0.0";
          cargoExtraArgs = "--locked --bin zos-minimal-server";
          meta = with pkgs.lib; {
            description = "ZOS minimal server";
            license = licenses.agpl3Plus;
            mainProgram = "zos-minimal-server";
            platforms = platforms.linux;
          };
        });

        packages.default = self.packages.${system}.zos-minimal-server;
      });
}
