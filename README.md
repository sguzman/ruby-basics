# ruby-basics

A small Ruby playground with a Nix development shell.

## Open in RSCode

From the project directory, run:

```sh
nix run .#rscode
```

The launcher starts RSCode in this project's development shell and uses
nixGL's NVIDIA Vulkan wrapper for an EndeavourOS/NVIDIA setup. It retains
startup output to help diagnose failures. The launcher reads the host driver version with `nvidia-smi` and passes it
to a pinned nixGL revision. The first run may download and build the wrapper.
This uses impure Nix evaluation to access the host driver version. The nixGL
revision is pinned in `flake.nix` separately from `flake.lock`.

The launcher starts the packaged GUI directly to expose startup errors. On
NVIDIA it selects the host Mesa EGL vendor file when available, following a
[workaround reported for RSCode startup crashes](https://github.com/rokartur/rscode/issues/1089).
Vulkan remains configured for NVIDIA. If the Mesa file is absent, the launcher
leaves EGL selection to nixGL.

The launcher uses a separate persistent editor profile under
`$XDG_STATE_HOME/ruby-basics/rscode` (default `~/.local/state/ruby-basics/rscode`)
to avoid forwarding to an invisible existing window. It shares extensions from
`~/.rscode/extensions`. Startup output is saved in `launcher.log` in the profile.
The profile has its own editor settings.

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
