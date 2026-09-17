# nvim-config

[![built with nix](https://builtwithnix.org/badge.svg)](https://builtwithnix.org)

my neovim config

## Install Instructions

open this config with nix:

```sh
nix run github:RisGar/nvim-config
```

or use it as an input for your flake:

```nix
inputs = {
    nvim-config = {
        url = "github:RisGar/nvim-config";
        inputs.nixpkgs.follows = "nixpkgs";
    };
};
```
