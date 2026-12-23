-- reqlog.lua - browse the browser requests logged by the `reqlog` daemon (~/.local/bin/reqlog)
-- :ReqLog opens the list; <CR> body, p payload, c curl, yb/yp/yc copy, r refresh, q quit
local M = {}

local list_buf
local seqs = {}

local help = "reqlog  <CR> body  p payload  c curl  yb/yp/yc copy  r refresh  q close"

local function reqlog(args, cb)
  vim.system(vim.list_extend({ "reqlog" }, args), { text = true }, vim.schedule_wrap(function(r)
    if r.code ~= 0 then
      local err = vim.trim(r.stderr or "")
      vim.notify("reqlog: " .. (err ~= "" and err or "failed"), vim.log.levels.ERROR)
      return
    end
    cb(r.stdout or "")
  end))
end

local function seq_at_cursor()
  local seq = seqs[vim.api.nvim_win_get_cursor(0)[1]]
  if not seq then
    vim.notify("reqlog: no request on this line", vim.log.levels.WARN)
  end
  return seq
end

local function fetch(kind, cb)
  local seq = seq_at_cursor()
  if not seq then
    return
  end
  reqlog({ "get", seq, kind }, function(out)
    if out == "" then
      vim.notify("reqlog: no " .. kind .. " captured for #" .. seq, vim.log.levels.WARN)
      return
    end
    cb(seq, out)
  end)
end

local function show(name, text, ft)
  vim.cmd("belowright vnew")
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.api.nvim_buf_set_name(buf, name)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, "\n", { plain = true }))
  vim.bo[buf].filetype = ft
  vim.bo[buf].modified = false
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf })
end

-- pretty-print json bodies with jq when it is available, otherwise show them as they are
local function view(kind, ft)
  fetch(kind, function(seq, out)
    local name = ("reqlog://%s/%s"):format(seq, kind)
    local looks_json = ft == "json" and out:match("^%s*[%[{]") and vim.fn.executable("jq") == 1
    if not looks_json then
      return show(name, out, ft == "json" and "text" or ft)
    end
    vim.system({ "jq", "." }, { text = true, stdin = out }, vim.schedule_wrap(function(r)
      show(name, r.code == 0 and r.stdout or out, "json")
    end))
  end)
end

local function copy(kind)
  fetch(kind, function(seq, out)
    vim.fn.setreg("+", out)
    vim.notify(("reqlog: copied %s of #%s"):format(kind, seq))
  end)
end

local function render(out)
  local lines = {}
  seqs = {}
  for line in out:gmatch("[^\n]+") do
    local seq, method, status, url = line:match("^(%d+) (%S+) (%S+) (.*)$")
    if seq then
      lines[#lines + 1] = ("%-4s %-7s %-4s %s"):format(seq, method, status, url)
      seqs[#lines] = seq
    end
  end
  if #lines == 0 then
    lines = { "no requests logged yet" }
  end
  vim.bo[list_buf].modifiable = true
  vim.api.nvim_buf_set_lines(list_buf, 0, -1, false, lines)
  vim.bo[list_buf].modifiable = false
  vim.bo[list_buf].modified = false
end

function M.refresh()
  if list_buf and vim.api.nvim_buf_is_valid(list_buf) then
    reqlog({ "list" }, render)
  end
end

function M.open()
  if list_buf and vim.api.nvim_buf_is_valid(list_buf) then
    local win = vim.fn.bufwinid(list_buf)
    if win ~= -1 then
      vim.api.nvim_set_current_win(win)
      return M.refresh()
    end
    vim.cmd("botright 15split")
    vim.api.nvim_win_set_buf(0, list_buf)
    return M.refresh()
  end

  vim.cmd("botright 15new")
  list_buf = vim.api.nvim_get_current_buf()
  vim.bo[list_buf].buftype = "nofile"
  vim.bo[list_buf].bufhidden = "wipe"
  vim.bo[list_buf].swapfile = false
  vim.bo[list_buf].modifiable = false
  vim.api.nvim_buf_set_name(list_buf, "reqlog://list")
  vim.wo.winbar = help
  vim.wo.cursorline = true
  vim.wo.wrap = false

  local map = function(lhs, fn)
    vim.keymap.set("n", lhs, fn, { buffer = list_buf, nowait = true })
  end
  map("<cr>", function() view("body", "json") end)
  map("p", function() view("post", "json") end)
  map("c", function() view("curl", "sh") end)
  map("yb", function() copy("body") end)
  map("yp", function() copy("post") end)
  map("yc", function() copy("curl") end)
  map("r", M.refresh)
  map("q", "<cmd>close<cr>")

  M.refresh()
end

function M.setup()
  vim.api.nvim_create_user_command("ReqLog", M.open, { desc = "Browse logged browser requests" })
  vim.keymap.set("n", "<leader>rl", M.open, { desc = "Request log" })
end

return M
