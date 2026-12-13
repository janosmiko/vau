{
  description = "A yazi-inspired terminal UI for browsing and editing HashiCorp Vault KV secrets";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      forAllSystems = lib.genAttrs lib.systems.flakeExposed;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};

          go = pkgs.go_1_27;

          version = "0.7.4"; # x-release-please-version
          commit = self.shortRev or self.dirtyShortRev or "unknown";
        in
        {
          default = self.packages.${system}.vau;

          vau = (pkgs.buildGoModule.override { inherit go; }) {
            pname = "vau";
            inherit version;

            src = lib.cleanSource ./.;
            vendorHash = "sha256-KjJ1KzuTxJvtkTj+EKEjG4JwXvMY67Xo0qWLe7SeAJs=";

            env = {
              CGO_ENABLED = 0;
            };

            # Some tests persist bookmarks under $HOME/.local/state
            preCheck = ''
              export HOME=$(mktemp -d)
            '';
            # `TestEditorCommand_FromConfig` looks up vim in PATH
            nativeCheckInputs = [ pkgs.vim ];

            ldflags = [
              "-s"
              "-w"
              "-X github.com/janosmiko/vau/internal/version.Version=v${version}"
              "-X github.com/janosmiko/vau/internal/version.GitCommit=${commit}"
            ];

            meta = {
              description = "Yazi-inspired terminal UI for HashiCorp Vault KV secrets";
              homepage = "https://github.com/janosmiko/vau";
              license = lib.licenses.mit;
              mainProgram = "vau";
            };
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
