[![Automatic version updates](https://github.com/ZOSOpenTools/neovimport/actions/workflows/bump.yml/badge.svg)](https://github.com/ZOSOpenTools/neovimport/actions/workflows/bump.yml)

# neovim

Neovim is a Vim-based text editor engineered for extensibility and usability, to encourage new applications and contributions.

## Status:
* STABLE (`zopen install neovim`): built with the bundled PUC Lua.
  * Slow startup
  * Some plugins don't work because they depend on LuaJIT
* DEV (`zopen install neovim --release-line dev`): the same Neovim version built
  with LuaJIT from the [luajit port](https://github.com/zopencommunity/luajitport)
  (interpreter, JIT compiler and FFI), linked with its DLL.
  * Plugins that need LuaJIT or its FFI work, e.g. telescope with
    telescope-fzf-native, plenary, gitsigns, conform and lazy.nvim.
  * Plugins with C parts that are built at install time (for example
    telescope-fzf-native with `build = "make"`) build without changes:
    Nvim sets up the build environment for its child processes on z/OS.
    `make` runs GNU make (`gmake`, from the make port), and `CC`/`CFLAGS` select Open XL with
    ASCII strings and exported symbols, unless `CC` or `CFLAGS` are set.
  * There is no luarocks on z/OS: set `rocks = { enabled = false }` in the
    lazy.nvim setup.
