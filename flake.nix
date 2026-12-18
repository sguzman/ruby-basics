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
            packages = rubyCore ++ nativeBuildDeps ++ repoHelpers;

            # Isolate local gems inside the repo so they don't pollute ~/.gem or conflict across projects
            shellHook = ''
              export GEM_HOME="$PWD/.gem"
              export PATH="$GEM_HOME/bin:$PATH"
              export BUNDLE_PATH="$PWD/vendor/bundle"

              mkdir -p "$GEM_HOME"
              if [[ $- == *i* ]]; then
                echo "Ruby playground ready ($(ruby -v))"
              fi
            '';
          };
        }
      );

      apps = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          editor = "${rscode.packages.${system}.default}/lib/rscode/rscode";
          launcher = pkgs.writeShellScript "ruby-basics-rscode" ''
            set -euo pipefail
            if [ ! -f ./flake.nix ]; then
              echo "Run this launcher from the ruby-basics project directory." >&2
              exit 1
            fi
            if [ "$#" -eq 0 ]; then
              set -- .
            fi

            # Keep this workspace independent of any hidden RSCode instance.
            # Reuse the normal extension directory so Ruby LSP remains available.
            profile="''${XDG_STATE_HOME:-$HOME/.local/state}/ruby-basics/rscode"
            extensions="$HOME/.rscode/extensions"
            mkdir -p "$profile" "$extensions"
            log="$profile/launcher.log"
            # Prepare the project bundle before the Ruby LSP extension starts.
            if [ ! -f Gemfile.lock ] || ! nix develop . --command bundle check >/dev/null 2>&1; then
              nix develop . --command bundle install
            fi
            project_args=("$@")
            launch_editor() {
              echo "Starting RSCode with profile $profile"
              echo "Startup log: $log"
              if nix develop . --command "$@" --user-data-dir "$profile" \
                --extensions-dir "$extensions" "''${project_args[@]}" 2>&1 | ${pkgs.coreutils}/bin/tee "$log"; then
                echo "RSCode exited successfully."
              else
                status=$?
                echo "RSCode exited with status $status. See $log" >&2
                return "$status"
              fi
            }

            case "''${RSCODE_GPU_WRAPPER:-nvidia}" in
              nvidia)
                # Read the host driver version before evaluating Nix. The build
                # sandbox may not expose /proc/driver/nvidia/version.
                if ! command -v nvidia-smi >/dev/null; then
                  echo "nvidia-smi was not found. Set RSCODE_GPU_WRAPPER=mesa or none if appropriate." >&2
                  exit 1
                fi
                driver_output="$(nvidia-smi --query-gpu=driver_version --format=csv,noheader)"
                IFS= read -r RSCODE_NVIDIA_VERSION <<< "$driver_output"
                if [[ ! "$RSCODE_NVIDIA_VERSION" =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
                  echo "Could not determine the NVIDIA driver version." >&2
                  exit 1
                fi
                export RSCODE_NVIDIA_VERSION
                wrapper="$(nix build --impure --no-link --print-out-paths --expr '
                  let
                    gl = builtins.getFlake "github:nix-community/nixGL/4306ae1d15adf3d386f1462b330d4f2648404711";
                    pkgs = import gl.inputs.nixpkgs {
                      system = builtins.currentSystem;
                      config.allowUnfree = true;
                    };
                    wrappers = import (gl.outPath + "/default.nix") {
                      inherit pkgs;
                      nvidiaVersion = builtins.getEnv "RSCODE_NVIDIA_VERSION";
                      enable32bits = false;
                      enableIntelX86Extensions = false;
                    };
                  in wrappers.nixVulkanNvidia
                ')"
                # RSCode's CLI can hide a failed GUI child. Start the packaged
                # GUI directly so its errors and exit status remain visible.
                # Some NVIDIA systems crash while probing the NVIDIA EGL vendor.
                # Use Mesa for EGL probing when the host provides its vendor file.
                egl_env=()
                if [ -r /usr/share/glvnd/egl_vendor.d/50_mesa.json ]; then
                  egl_env+=( "__EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json" )
                fi
                export RUST_BACKTRACE="''${RUST_BACKTRACE:-1}"
                launch_editor "$wrapper/bin/nixVulkanNvidia-$RSCODE_NVIDIA_VERSION" \
                  ${pkgs.coreutils}/bin/env "''${egl_env[@]}" ${editor}
                ;;
              mesa)
                launch_editor nix run github:nix-community/nixGL#nixVulkanIntel -- ${editor}
                ;;
              none)
                launch_editor ${editor}
                ;;
              *)
                echo "RSCODE_GPU_WRAPPER must be nvidia, mesa, or none." >&2
                exit 2
                ;;
            esac
          '';
        in {
          rscode = {
            type = "app";
            program = "${launcher}";
          };
        });
    };
}

