# nvim-config

[![built with nix](https://builtwithnix.org/badge.svg)](https://builtwithnix.org)

my neovim config

## Install Instructions

open this config with nix:

```sh
nix run git+https://git.rishab.org/did:plc:tvm5zlpbusxv3fqb5qlhrnun?ref=main
# or
nix run github:RisGar/nvim-config
```

or use it as an input for your flake:

```nix
inputs = {
    nvim-config = {
        url = "git+https://git.rishab.org/did:plc:tvm5zlpbusxv3fqb5qlhrnun?ref=main";
        inputs.nixpkgs.follows = "nixpkgs";
    };
};
```
