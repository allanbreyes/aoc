{ pkgs ? import <nixpkgs> {} }:

let
  py = pkgs.python3Packages;
  unstable = import <nixos-unstable> {};
in pkgs.mkShell {
  name = "aoc";
  venvDir = "./venv";
  dontDetectOcamlConflicts = true;
  nativeBuildInputs = with pkgs; [
    cargo
    gcc
    rustc
  ];
  buildInputs = with pkgs; [
    # Clojure
    clojure

    # Golang
    go

    # Lean
    lean4

    # OCaml
    ocamlPackages.ocaml
    ocamlPackages.containers
    ocamlPackages.dune_3
    ocamlPackages.findlib
    ocamlPackages.janeStreet.ppx_expect
    ocamlPackages.ocaml-lsp
    ocamlPackages.odoc
    ocamlPackages.utop
    ocamlPackages.zarith
    ocamlPackages.ocamlformat

    # Python
    py.numpy
    py.python
    py.venvShellHook

    # Ruby
    ruby

    # Rust
    clippy
    rust-analyzer
    rustfmt

    # TypeScript
    nodejs
    typescript

    # Zig
    zig
  ];
  postVenvCreation = ''
    pip install -r requirements.txt
  '';

  RUST_BACKTRACE = 1;
  RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
}
