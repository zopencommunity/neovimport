# Patches

`stable-patches/` holds the patches for the Neovim sources; `zopen build` applies them. Some of them make the bundled dependencies apply the patches in `deps_patches/` (`PATCH_COMMAND` in `cmake.deps/cmake/Build*.cmake`).

Each patch has one of these labels:

- **Upstream**: a fix or feature that belongs in the upstream project; we want to send it there.
- **Port**: needed only for this z/OS port (zopen build, zoslib, packaging); it stays here.
- **z/OS 2.5**: needed while the port is built for z/OS 2.5 (`-mzos-target=zosv2r5`); the z/OS 3.1 headers have the missing definitions (with `-mzos-target=zosv3r1` and `_XPLATFORM_SOURCE`). Drop it when the port targets z/OS 3.1.
- **Compiler**: a workaround for IBM Open XL C/C++ 2.1 (clang 18), the compiler on our development LPAR, which has no C/C++ for Open Enterprise Languages 3 (OEL 3) yet. Check it with OEL 3 and drop it if it is no longer needed.
- **Check**: the reason is not documented or may be gone; check whether it is still needed.

## stable-patches

| Patch | Label | What and why |
|---|---|---|
| `cmake.deps.cmake.BuildLua.cmake.patch` | Check | Builds the bundled PUC Lua for z/OS and applies `deps_patches/lua.patch`. Since Neovim is built with LuaJIT (luajitport), the bundled Lua is not built; this patch and `lua.patch` can probably be removed. |
| `cmake.deps.cmake.BuildLuv.cmake.patch` | Port | luv: link with the external LuaJIT (side deck) and libuv, pass the z/OS compiler and link flags, apply `deps_patches/luv.patch`. |
| `cmake.deps.cmake.BuildTreesitter.cmake.patch` | Port | Applies `deps_patches/treesitter.patch`. |
| `cmake.deps.cmake.BuildTreesitterParsers.cmake.patch` | Port | Passes the standard libraries of the z/OS build to the bundled parsers. |
| `src.nvim.CMakeLists.txt.patch` | Upstream | On z/OS a DLL resolves symbols only through a side deck, not from the program that loads it: link nlua0 and nvim with the side deck of the LuaJIT DLL, as on Windows and Cygwin; no `-Wl,--no-undefined`. |
| `src.nvim.buffer_defs.h.patch`, `src.nvim.fileio.c.patch`, `src.nvim.bufwrite.c.patch` | Port | File tags: `readfile()` remembers whether an untagged file needs conversion (`__file_needs_conversion()` from zoslib); `:write` tags new files, keeps the tag of tagged files and writes untagged EBCDIC files back as untagged EBCDIC (issue #21). Upstream would need it without zoslib. `bufwrite.c` also drops `O_NOFOLLOW` (see below). |
| `src.nvim.bufwrite.c.patch`, `src.nvim.undo.c.patch`, `src.nvim.memfile.c.patch` (`O_NOFOLLOW`) | z/OS 2.5 | Open backup, undo and swap files without `O_NOFOLLOW`, which the z/OS 2.5 headers do not define. |
| `src.nvim.channel.c.patch` | Upstream | `F_DUPFD_CLOEXEC` is missing on z/OS: duplicate the descriptor with `F_DUPFD` and set `FD_CLOEXEC`. |
| `src.nvim.os.env.c.patch`, `src.nvim.os.pty_proc_unix.c.patch` (`environ`) | Upstream | Do not declare `extern char **environ` when `environ` is a macro (as on z/OS). |
| `src.nvim.os.pty_proc_unix.c.patch` (termios) | Check | The terminal of `:terminal` jobs does not set `VEOL`, `VEOL2`, `VREPRINT`, `VWERASE` and `VLNEXT` on z/OS. The reason is not documented. |
| `src.nvim.tui.termkey.termkey.c.patch` | Check | The TUI does not disable `VQUIT` and `VSUSP` on z/OS. The reason is not documented. |
| `runtime.lua.vim._core.defaults.lua.patch` | Port | Build environment for plugins with C parts and parser downloads: `CC`, `CFLAGS` for Open XL, `make` -> `gmake` and `tar` -> `gtar` for child processes of Nvim. |

## deps_patches

| Patch | Label | What and why |
|---|---|---|
| `lua.patch` | Check | z/OS target for the bundled PUC Lua; see `cmake.deps.cmake.BuildLua.cmake.patch`. |
| `luv.patch` | Upstream | `malloc(0)` returns NULL on z/OS: allocate at least one byte for empty buffers and strings. `uv_thread_t` is a struct on z/OS (`pthread_t`): compare and reset `handle.__`. No `uv_tcp_keepalive_ex()` on z/OS. |
| `treesitter.patch` | Upstream | Endianness macros (`le16toh()`, `be16toh()`, ...) for z/OS in `endian.h`. |

No patch here is a workaround for the compiler on the development LPAR.
