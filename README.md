# How I like My NeoVim 
## Created from tutorial by ThePrimeagen

# Setup
Requires Neovim 0.12+, git, a C compiler and the `tree-sitter` CLI (`brew install tree-sitter-cli`).

Clone this repo to `~/.config/nvim` and start `nvim`. [lazy.nvim](https://github.com/folke/lazy.nvim)
bootstraps itself and installs every plugin on first launch 🎉

- `:Lazy` to update/manage plugins (versions are pinned in `lazy-lock.json`)
- `:Mason` to install language servers
