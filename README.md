[![Automatic version updates](https://github.com/ZOSOpenTools/neovimport/actions/workflows/bump.yml/badge.svg)](https://github.com/ZOSOpenTools/neovimport/actions/workflows/bump.yml)

# neovim

Neovim is a Vim-based text editor engineered for extensibility and usability, to encourage new applications and contributions.

## Status:
* Built with LuaJIT from the [luajit port](https://github.com/zopencommunity/luajitport)
  (interpreter, JIT compiler and FFI), linked with its DLL.
  * Plugins that need LuaJIT or its FFI work, e.g. telescope with
    telescope-fzf-native, plenary, gitsigns, conform and lazy.nvim.
  * Plugins with C parts that are built at install time (for example
    telescope-fzf-native with `build = "make"`) build without changes:
    Nvim sets up the build environment for its child processes on z/OS.
    `make` runs GNU make (`gmake`, from the make port), and `CC`/`CFLAGS` select Open XL with
    ASCII strings and exported symbols, unless `CC` or `CFLAGS` are set.
  * nvim-treesitter can download and unpack parsers: `tar` runs GNU tar
    (`gtar`, from the tar port), because the z/OS tar converts the
    downloaded archives, which are tagged as text. Compiling parsers needs
    the `tree-sitter` CLI, which is not available on z/OS.
  * There is no luarocks on z/OS: set `rocks = { enabled = false }` in the
    lazy.nvim setup.
