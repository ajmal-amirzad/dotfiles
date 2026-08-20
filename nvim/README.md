# NeoVim Setup Using LazyVim

## Requirements

- Neovim >= 0.11.2 (needs to be built with LuaJIT)
- Git >= 2.19.0 (for partial clones support)
- tree-sitter
- a C compiler for nvim-treesitter.
- curl for blink.cmp (completion engine)
- a [Nerd Font](https://www.nerdfonts.com/) **_(optional)_**
- wget
- lazygit (optional)
- for fzf-lua (optional)
  - fzf: fzf (v0.25.1 or greater)
  - live grep: ripgrep
  - find files: fd
- fot dotnet
  - dotnet tool update --global EasyDotnet
  - export /.dotnet/tools
  - export DOTNET_ROOT="$(brew --prefix dotnet)/libexec"
  - export DOTNET_ROOT_ARM64="$DOTNET_ROOT"
