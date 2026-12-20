{
  lib,
  neovim-unwrapped,
  neovimUtils,
  pkgs,
  vimPlugins,
  vimUtils,
  wrapNeovimUnstable,
  jdks ? [ ],
}:
let
  vimPlugins' = {
    atcode-nvim = pkgs.vimUtils.buildVimPlugin {
      name = "atcode.nvim";
      src = pkgs.fetchFromTangled {
        did = "did:plc:b7yw7qygewp5nvakcpb6jygn";
        rev = "3dc73786feb5fa76d287208603623bfe67c12b33";
        hash = "sha256-MPXsWOazjK7GsJIucXCHY4njpTgrjv6Xi5NTPakaJfU=";
      };
    };

    jjsigns-nvim = pkgs.vimUtils.buildVimPlugin {
      name = "jjsigns-nvim";
      src = pkgs.fetchFromGitHub {
        owner = "evanphx";
        repo = "jjsigns.nvim";
        rev = "f5f5cefef0945cc00ba914584275f9cef8c2e792";
        hash = "sha256-nZu61pIkd85nISneMBy82ZZPB7Wj85Uy2LsOoWo99CE=";
      };
    };

    sense-nvim =
      let
        version = "1.0.1";

        src = pkgs.fetchFromTangled {
          did = "did:plc:4oh6b6mcjznprhdijxwxpxk7";
          tag = "v${version}";
          hash = "sha256-I3k8811otMCTppqeCuu5buevJgDyNtn5nreFw8GFlL8=";
        };

        lua = neovim-unwrapped.lua.override {
          packageOverrides = luaself: _luaprev: {
            sense-nvim = luaself.buildLuarocksPackage {
              pname = "sense.nvim";
              inherit version;

              rockspecVersion = "scm-1";
              knownRockspec = "${src}/sense.nvim-scm-1.rockspec";
              inherit src;

              propagatedBuildInputs = [ luaself.luautf8 ];

              meta = {
                description = "Show diagnostics that are not visible in the current view with their distance";
                homepage = "https://tangled.org/boltless.me/sense.nvim";
                license = lib.licenses.gpl3Only;
              };
            };
          };
        };
      in
      neovimUtils.buildNeovimPlugin { luaAttr = lua.pkgs.sense-nvim; };
  };

  # CLI runtime dependency for atcode.nvim
  atcode-cli =
    let
      src = pkgs.fetchFromTangled {
        did = "did:plc:7skyopptekm4xj35paq3yaso";
        rev = "95a8733b14b1dc59b0ec03d340f95a2a14f190f9";
        hash = "sha256-nrJzjmkdXjZXu9Vh2xCkO5yYrT2RLYryx3xbH931JGY=";
      };
    in
    pkgs.rustPlatform.buildRustPackage {
      pname = "atcode";
      version = "0.1.0";

      inherit src;

      cargoLock = {
        lockFile = "${src}/Cargo.lock";
      };

      nativeBuildInputs = [ pkgs.pkg-config ];
      buildInputs = [ pkgs.sqlite ];

      meta = {
        description = "Coding time tracker that publishes data to an ATproto PDS";
        homepage = "https://tangled.org/did:plc:7skyopptekm4xj35paq3yaso";
        license = lib.licenses.eupl12;
      };
    };

  # Runtime dependencies that will be added to PATH
  extraPackages = with pkgs; [

    # LSPs & Formatters
    astro-language-server
    statix
    bash-language-server
    biome
    clang-tools
    docker-language-server
    fish-lsp
    gleam
    jdt-language-server
    lua-language-server
    markdownlint-cli2
    nixd
    nixfmt
    ocamlPackages.ocaml-lsp
    ocamlPackages.ocamlformat
    prettierd
    ruff
    stylua
    svelte-language-server
    tailwindcss-language-server
    taplo
    texlab
    tinymist
    ty
    vscode-langservers-extracted
    typescript
    yaml-language-server
    dune
    rust-analyzer
    oxlint
    texliveFull

    vscode-extensions.vadimcn.vscode-lldb.adapter # For rust debugging
    tree-sitter # For nvim-treesitter
    atcode-cli # For atcode.nvim
  ];

  plugins =
    with vimPlugins;
    with vimPlugins';
    [
      # debugging
      nvim-dap
      nvim-dap-ui # TODO: replace with nvim-dap-view? or do i need this at all?
      nvim-dap-virtual-text

      # langs
      clangd_extensions-nvim
      crates-nvim
      lazydev-nvim
      ocaml-nvim
      SchemaStore-nvim
      rustaceanvim
      typst-preview-nvim
      vimtex

      # Startup plugins
      atcode-nvim
      blink-cmp
      colorful-menu-nvim
      comment-nvim
      conform-nvim
      fidget-nvim
      friendly-snippets
      fzf-lua
      hunk-nvim
      jjsigns-nvim
      lualine-nvim
      mini-ai
      mini-indentscope
      mini-surround
      nvim-autopairs
      nvim-highlight-colors
      nvim-jdtls
      nvim-lint
      nvim-lspconfig
      nvim-treesitter-context
      nvim-treesitter-textobjects
      nvim-treesitter.withAllGrammars
      nvim-web-devicons
      onedarkpro-nvim
      rainbow-delimiters-nvim
      render-markdown-nvim
      sense-nvim
      todo-comments-nvim
      ts-comments-nvim
      vim-be-good
      which-key-nvim
      yazi-nvim

      # Local config as a plugin
      neovim-config
    ];

  # Local config plugin
  neovim-config = vimUtils.buildVimPlugin {
    name = "neovim-config";
    src = ./.;
    doCheck = false;
  };

  # Extra paths for plugins
  extraPaths = {
    java-debug = "${pkgs.vscode-extensions.vscjava.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug/server";
    astro-ts-plugin = "${pkgs.astro-language-server}/lib/node_modules/astro-language-server/packages/language-tools/ts-plugin";
    svelte-ts-plugin = "${pkgs.svelte-language-server}/lib/node_modules/svelte-language-server/packages/typescript-plugin";
    typescript-sdk = "${pkgs.typescript_5}/lib/node_modules/typescript/lib"; # TODO: astro with typescript7
    vscode-cpptools = "${pkgs.vscode-extensions.ms-vscode.cpptools}/share/vcode/extensions/ms-vscode.cpptools/debugAdapters/bin/OpenDebugAD7";
    vscode-js-debug = "${pkgs.vscode-js-debug}/bin/js-debug";
  };

  # JDK paths for jdtls
  jdkPaths = lib.listToAttrs (
    map (jdk: lib.nameValuePair "java-${lib.versions.major jdk.version}" "${jdk.outPath}") jdks
  );

  luaRcContent = ''
    vim.g.astro_ts_plugin_path = "${extraPaths.astro-ts-plugin}"
    vim.g.svelte_ts_plugin_path = "${extraPaths.svelte-ts-plugin}"
    vim.g.typescript_sdk_path = "${extraPaths.typescript-sdk}"
    vim.g.java_debug_jar_dir = "${extraPaths.java-debug}"
    vim.g.jdks = vim.json.decode('${builtins.toJSON jdkPaths}')
    vim.g.vscode_cpptools = "${extraPaths.vscode-cpptools}"
    vim.g.vscode_js_debug = "${extraPaths.vscode-js-debug}"
    ${lib.readFile ./init.lua}
  '';

  wrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath extraPackages)
  ];
in

# Final wrapped Neovim package
wrapNeovimUnstable neovim-unwrapped {
  autoconfigure = true;
  autowrapRuntimeDeps = true;
  wrapRc = true;
  # sense.nvim requires `lua-utf8` from luarocks at runtime
  extraLuaPackages = ps: [ ps.luautf8 ];
  inherit
    luaRcContent
    wrapperArgs
    plugins
    ;
}
