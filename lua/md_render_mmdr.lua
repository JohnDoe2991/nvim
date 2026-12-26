local M = {}
local uv = vim.uv

local function mmdr_path()
  return vim.fn.stdpath 'config' .. '/tools/mmdr'
end

local function theme()
  return vim.o.background == 'dark' and 'dark' or 'default'
end

local function cache_path(source, preset)
  local dir = vim.fn.stdpath 'cache' .. '/md-render/mmdr-v0.3.1'
  return dir .. '/' .. vim.fn.sha256(preset .. '\n' .. source) .. '.png', dir
end

local function is_png(path)
  local file = io.open(path, 'rb')
  if not file then
    return false
  end
  local signature = file:read(8)
  file:close()
  return signature == '\137PNG\r\n\26\n'
end

local function render(source, callback)
  local function complete(path)
    if callback then
      callback(path)
      return
    end
    return path
  end

  local binary = mmdr_path()
  if vim.fn.executable(binary) ~= 1 then
    return complete(nil)
  end

  local preset = theme()
  local path, dir = cache_path(source, preset)
  if is_png(path) then
    return complete(path)
  end

  local ok = pcall(vim.fn.mkdir, dir, 'p', 448)
  local tmp = ok and uv.fs_mkdtemp(dir .. '/render-XXXXXX')
  if not tmp then
    return complete(nil)
  end
  local output = tmp .. '/diagram.png'

  local function finish(result)
    local success = result and result.code == 0 and is_png(output) and uv.fs_rename(output, path)
    uv.fs_unlink(output)
    uv.fs_rmdir(tmp)
    return success and path or nil
  end

  local cmd = { binary, '-i', '-', '-o', output, '-e', 'png', '-t', preset }
  local opts = { stdin = source, timeout = 10000 }
  if callback then
    local started = pcall(vim.system, cmd, opts, function(result)
      vim.schedule(function()
        callback(finish(result))
      end)
    end)
    if not started then
      callback(finish(nil))
    end
    return
  end

  local started, process = pcall(vim.system, cmd, opts)
  return finish(started and process:wait() or nil)
end

--- Replace only the Mermaid backend. Does not install or activate md-render.
function M.setup()
  local image = require 'md-render.image'
  image.has_mmdc = function()
    return vim.fn.executable(mmdr_path()) == 1
  end
  image.get_mermaid_cached = function(source)
    local path = cache_path(source, theme())
    return is_png(path) and path or nil
  end
  image.render_mermaid = function(source)
    return render(source)
  end
  -- mmdr has no equivalent of mmdc's scale flag; zoom uses the native PNG.
  image.render_mermaid_async = function(source, callback)
    render(source, callback)
  end
end

return M
