# ruby-basics

A small Ruby playground with a Nix development shell.

## Open in RSCode

From the project directory, run:

```sh
nix run .#rscode
```

The launcher starts RSCode in this project's development shell and uses
nixGL's NVIDIA Vulkan wrapper for an EndeavourOS/NVIDIA setup. It retains
startup output to help diagnose failures. The first run may download and build
the wrapper; its automatic NVIDIA driver detection requires impure evaluation.
The wrapper is fetched separately from nix-community/nixGL, so it is not pinned
by this repository's flake.lock.

For a Mesa GPU use `RSCODE_GPU_WRAPPER=mesa nix run .#rscode`. On NixOS,
or when a graphics wrapper is already configured, use
`RSCODE_GPU_WRAPPER=none nix run .#rscode`.

Open the project folder and a Ruby file. If Ruby LSP still hangs, inspect
the Ruby LSP and Extension Host channels in View > Output. Launching the editor
inside the shell makes the project's Ruby environment available at startup,
but it does not guarantee extension compatibility with RSCode.

## Play and test

In the development shell (`nix develop`), run a script with
`ruby scripts/01_enumerables.rb` and the existing test with
`ruby -Ilib test/ring_buffer_test.rb`.
