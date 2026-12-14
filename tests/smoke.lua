-- Smoke checks for the z/OS build of Neovim, run by zopen check:
--   nvim --headless -u NONE -i NONE -l tests/smoke.lua
-- Prints "OK   <name>" or "FAIL <name>: <error>" per check and "done" at
-- the end (see zopen_check_results in buildenv).

local failed = 0

-- Messages (e.g. of :write) go to stdout without a newline: start each
-- result on its own line, so that zopen_check_results finds it.
local function line(...)
  io.write('\n', ...)
  io.write('\n')
end

local function check(name, fn)
  local ok, err = pcall(fn)
  if ok then
    line('OK   ', name)
  else
    failed = failed + 1
    line('FAIL ', name, ': ', tostring(err))
  end
end

local function eq(want, got, what)
  if want ~= got then
    error(string.format('%s: expected %s, got %s', what or 'value',
      vim.inspect(want), vim.inspect(got)), 2)
  end
end

local tmp = vim.fn.tempname()
vim.fn.mkdir(tmp, 'p')

check('version', function()
  local v = vim.version()
  eq(0, v.major, 'major')
  assert(v.minor >= 13, 'minor version ' .. v.minor)
  eq(1, vim.fn.has('nvim-0.13'), 'has nvim-0.13')
end)

check('platform', function()
  eq('OS/390', vim.uv.os_uname().sysname, 'sysname')
  eq('s390x', jit.arch, 'jit.arch')
end)

check('luajit jit', function()
  assert(jit.status(), 'JIT is off')
  -- A hot loop must give the same result as the interpreter.
  local function sum(n)
    local s = 0
    for i = 1, n do s = s + i % 7 end
    return s
  end
  local want = 0
  for i = 1, 100000 do want = want + i % 7 end
  eq(want, sum(100000), 'sum')
end)

check('luajit ffi', function()
  local ffi = require('ffi')
  ffi.cdef('size_t strlen(const char *); double strtod(const char *, char **);')
  eq(5, tonumber(ffi.C.strlen('z/OS!')), 'strlen')
  eq(3.25, ffi.C.strtod('3.25', nil), 'strtod')
end)

check('lpeg', function()
  local lpeg = vim.lpeg
  eq(4, lpeg.match(lpeg.P('a') ^ 1, 'aaab'), 'match')
end)

check('vim.regex', function()
  eq(2, vim.regex([[\d\+]]):match_str('ab123'), 'match_str')
end)

check('mpack', function()
  local t = vim.mpack.decode(vim.mpack.encode({ 1, 'two', { three = 3 } }))
  eq(1, t[1], 't[1]')
  eq('two', t[2], 't[2]')
  eq(3, t[3].three, 't[3].three')
end)

check('json', function()
  eq(42, vim.json.decode(vim.json.encode({ a = 42 })).a, 'roundtrip')
end)

check('treesitter lua parser', function()
  local so = vim.api.nvim_get_runtime_file('parser/lua.so', false)[1]
  assert(so, 'parser/lua.so not in runtimepath')
  local parser = vim.treesitter.get_string_parser('local x = 1', 'lua')
  eq('chunk', parser:parse()[1]:root():type(), 'root type')
end)

check('buffer write and read', function()
  local file = tmp .. '/utf8.txt'
  local lines = { 'Grüße aus z/OS', 'Ä Ö Ü ß €' }
  vim.cmd('silent edit ' .. vim.fn.fnameescape(file))
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.cmd('silent write')
  vim.cmd.bwipeout()
  eq(table.concat(lines, '\n') .. '\n', table.concat(vim.fn.readfile(file, 'b'), '\n'), 'file content')
  vim.cmd('silent edit ' .. vim.fn.fnameescape(file))
  eq(vim.inspect(lines), vim.inspect(vim.api.nvim_buf_get_lines(0, 0, -1, false)), 'buffer lines')
  vim.cmd.bwipeout()
end)

check('vim.system', function()
  local r = vim.system({ 'echo', 'hello' }, { text = true }):wait()
  eq(0, r.code, 'exit code')
  eq('hello\n', r.stdout, 'stdout')
end)

check('jobstart', function()
  local job = vim.fn.jobstart({ 'sh', '-c', 'exit 3' })
  assert(job > 0, 'jobstart failed: ' .. job)
  eq(3, vim.fn.jobwait({ job }, 10000)[1], 'exit code')
end)

check('server socket', function()
  -- serverstart() creates the socket in a mkdtemp() directory.
  local addr = vim.fn.serverstart()
  assert(addr ~= '', 'no address')
  assert(vim.tbl_contains(vim.fn.serverlist(), addr), 'not in serverlist')
  eq(1, vim.fn.serverstop(addr) and 1 or 0, 'serverstop')
end)

vim.fn.delete(tmp, 'rf')
line('done')
os.exit(failed == 0 and 0 or 1)
