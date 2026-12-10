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
  * Plugins with C parts that are built at install time need z/OS build
    steps. For example, telescope-fzf-native with lazy.nvim (needs Open XL,
    `ibm-clang64`, in `PATH`):

    ```lua
    { "nvim-telescope/telescope-fzf-native.nvim",
      build = function(plugin)
        vim.fn.mkdir(plugin.dir .. "/build", "p")
        local r = vim.system({ "ibm-clang64", "-fzos-le-char-mode=ascii",
          "-fvisibility=default", "-D_XOPEN_SOURCE=600", "-D_ALL_SOURCE",
          "-O3", "-shared", "-o", "build/libfzf.so", "src/fzf.c" },
          { cwd = plugin.dir }):wait()
        if r.code ~= 0 then error(r.stderr) end
      end },
    ```

  * There is no luarocks on z/OS: set `rocks = { enabled = false }` in the
    lazy.nvim setup.
