{ pkgs, ... }:
{
  imports = [
    ../../../../options/nixpkgs.nix
    ./nvim-queries.nix
  ];

  unstableUnfreePackages = [ "poimandres.nvim" ];

  nixpkgs.overlays = [
    (final: prev: {
      # programs.neovim.package に unstable の neovim-unwrapped (0.13.0+) を渡しているため、
      # stable 側の wrapNeovimUnstable だと desktop ファイル名 (nvim.desktop vs org.neovim.nvim.desktop) が不整合になる。
      # unstable の neovim-unwrapped をラップする場合は unstable 側の wrapNeovimUnstable を使用する。
      wrapNeovimUnstable =
        neovim-unwrapped:
        if neovim-unwrapped.outPath == final.unstable.neovim-unwrapped.outPath then
          final.unstable.wrapNeovimUnstable neovim-unwrapped
        else
          prev.wrapNeovimUnstable neovim-unwrapped;
    })
  ];

  programs.neovim = {
    enable = true;
    package = pkgs.unstable.neovim-unwrapped;

    withNodeJs = false;
    withPerl = false;
    withPython3 = false;
    withRuby = false;

    extraPackages = with pkgs; [
      bash-language-server
      clang-tools
      lldb
      nixd
      nixfmt
      shellcheck-minimal
      # for telescope
      fd
      ripgrep
    ];

    extraLuaPackages = luaPkgs: with luaPkgs; [
      jsregexp
    ];

    plugins = with pkgs.unstable.vimPlugins; [
      # Theme
      poimandres-nvim
      # AI
      # codecompanion-nvim
      # Autocompletion
      nvim-cmp
      cmp_luasnip
      cmp-nvim-lsp
      # Auto close parentheses
      nvim-autopairs
      # Code snippets
      luasnip
      friendly-snippets
      # File explorer
      neo-tree-nvim
      # Fuzzy finder
      telescope-nvim
      telescope-fzf-native-nvim
      # Git changes
      gitsigns-nvim
      # Integrate Direnv
      direnv-vim
      # Keymap display
      which-key-nvim
      mini-icons
      # Status line
      lualine-nvim
      lsp-progress-nvim
      nvim-web-devicons
      # Terminal
      toggleterm-nvim
      # Treesitter parsers are defined in ./nvim-queries.nix
    ];
    initLua = builtins.readFile ./init.lua;
  };
  programs.bash.historyIgnore = [ "nvim" ];
}
