{
  description = "Ruby playground environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    rscode.url = "git+https://github.com/rokartur/rscode.git";
  };

  outputs = { self, nixpkgs, rscode }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          rscodePkg = rscode.packages.${system}.default;

          # Pin a specific Ruby version (e.g., pkgs.ruby_3_3 or pkgs.ruby_3_4) or use default pkgs.ruby
          rubyPkg = pkgs.ruby;

          # Core Ruby runtime and CLI utilities
          rubyCore = [
            rubyPkg
            pkgs.bundler
            pkgs.bundix
          ];

          # LSP, formatting, and interactive REPL tools
          rubyDevTools = [
            pkgs.ruby-lsp
            pkgs.solargraph
            pkgs.rubocop
          ];

          # Native C/C++ build dependencies required when compiling gems (e.g., nokogiri, pg, sqlite3, ffi)
          nativeBuildDeps = [
            pkgs.pkg-config
            pkgs.gcc
            pkgs.gnumake
            pkgs.openssl
            pkgs.zlib
            pkgs.libyaml
            pkgs.libffi
            pkgs.readline
            pkgs.sqlite
          ];

          # Nix & general repo helpers
          repoHelpers = [
            pkgs.nix-output-monitor
            pkgs.git
            pkgs.fish
            pkgs.starship
            rscodePkg
          ];
        in
        {
          default = pkgs.mkShell {
            packages = rubyCore ++ rubyDevTools ++ nativeBuildDeps ++ repoHelpers;

            # Isolate local gems inside the repo so they don't pollute ~/.gem or conflict across projects
            shellHook = ''
              export GEM_HOME="$PWD/.gem"
              export PATH="$GEM_HOME/bin:$PATH"
              export BUNDLE_PATH="$PWD/vendor/bundle"

              mkdir -p "$GEM_HOME"
              echo "Ruby playground ready ($(ruby -v))"

              # Replace the temporary bash shell with interactive fish
              if [[ $- == *i* ]]; then
                exec ${pkgs.fish}/bin/fish -C "starship init fish | source"
              fi
            '';
          };
        }
      );

      apps = forAllSystems (system: {
        rscode = {
          type = "app";
          program = "${rscode.packages.${system}.default}/bin/rscode";
        };
      });
    };
}

