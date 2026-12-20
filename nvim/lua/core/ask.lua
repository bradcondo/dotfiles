-- Quick lookups: ask Claude a one-off question from a prompt, with the visual
-- selection attached if there is one. The answer streams into a floating
-- window. Runs `claude -p` on your Claude Code login with a fast model and no
-- tools, so it never reads or changes files.
--
-- In the answer window:  a = ask a follow-up,  q or <Esc> = close.
local M = {}

M.model = "haiku" -- any alias or model id that `claude --model` accepts

local SYSTEM = table.concat({
  "You answer quick lookups for a developer working in Neovim.",
  "Be direct and brief: lead with the answer, then a short example if it helps.",
  "Use markdown, with fenced code blocks that name the language.",
  "If code is attached, the question is about that code.",
}, " ")

local state = { win = nil, buf = nil, job = nil, transcript = "" }

local function selection()
  local mode = vim.fn.mode()
  if mode ~= "v" and mode ~= "V" and mode ~= "\22" then
    return nil
  end
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
  return table.concat(lines, "\n")
end

local function close()
  if state.job then
    state.job:kill("sigterm")
    state.job = nil
  end
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end
  state.win, state.buf = nil, nil
end

local function render(text)
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    vim.bo[state.buf].modifiable = true
    vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, vim.split(text, "\n"))
    vim.bo[state.buf].modifiable = false
  end
end

local function open_window(title)
  close()
  state.buf = vim.api.nvim_create_buf(false, true)
  vim.bo[state.buf].bufhidden = "wipe"
  vim.bo[state.buf].filetype = "markdown"
  local width = math.min(100, math.floor(vim.o.columns * 0.7))
  local height = math.floor(vim.o.lines * 0.6)
  state.win = vim.api.nvim_open_win(state.buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    border = "rounded",
    style = "minimal",
    title = " " .. title .. " ",
    title_pos = "center",
    footer = " a: follow-up   q: close ",
    footer_pos = "right",
  })
  vim.wo[state.win].wrap = true
  vim.wo[state.win].linebreak = true
  vim.wo[state.win].conceallevel = 2
  local opts = { buffer = state.buf, nowait = true, silent = true }
  vim.keymap.set("n", "q", close, opts)
  vim.keymap.set("n", "<Esc>", close, opts)
  vim.keymap.set("n", "a", function()
    M.ask({ follow_up = true })
  end, opts)
end

local function run(prompt, question)
  open_window("Claude · " .. M.model)
  render("_Thinking…_")
  local answer, pending, stderr = "", "", ""
  local win = state.win

  local function on_stdout(_, data)
    if not data then
      return
    end
    pending = pending .. data
    local changed = false
    while true do
      local nl = pending:find("\n", 1, true)
      if not nl then
        break
      end
      local line = pending:sub(1, nl - 1)
      pending = pending:sub(nl + 1)
      local ok, msg = pcall(vim.json.decode, line)
      if ok and type(msg) == "table" then
        local ev = msg.event
        if msg.type == "stream_event" and ev and ev.type == "content_block_delta" and ev.delta and ev.delta.text then
          answer = answer .. ev.delta.text
          changed = true
        elseif msg.type == "result" and msg.is_error then
          stderr = stderr .. tostring(msg.result or "")
        end
      end
    end
    if changed then
      vim.schedule(function()
        if state.win == win then
          render(answer)
        end
      end)
    end
  end

  state.job = vim.system({
    "claude", "-p",
    "--model", M.model,
    "--tools", "",
    "--strict-mcp-config",
    "--disable-slash-commands",
    "--no-session-persistence",
    "--system-prompt", SYSTEM,
    "--output-format", "stream-json",
    "--include-partial-messages",
    "--verbose",
  }, {
    stdin = prompt,
    text = true,
    cwd = vim.fn.stdpath("cache"), -- a neutral folder: no project instructions are loaded
    stdout = on_stdout,
    stderr = function(_, data)
      stderr = stderr .. (data or "")
    end,
  }, function(res)
    vim.schedule(function()
      if state.win ~= win then
        return
      end
      state.job = nil
      if answer == "" then
        render("**Claude returned no answer** (exit code " .. res.code .. ")\n\n" .. vim.trim(stderr))
      else
        state.transcript = prompt .. "\n\nAnswer:\n" .. answer
      end
    end)
  end)
end

---@param opts? { follow_up?: boolean }
function M.ask(opts)
  opts = opts or {}
  local sel = not opts.follow_up and selection() or nil
  local ft = vim.bo.filetype
  local file = vim.fn.expand("%:t")

  vim.ui.input({
    prompt = opts.follow_up and "Follow-up" or (sel and "Ask Claude about selection" or "Ask Claude"),
  }, function(question)
    if not question or vim.trim(question) == "" then
      return
    end
    local prompt
    if opts.follow_up and state.transcript ~= "" then
      prompt = state.transcript .. "\n\nFollow-up question:\n" .. question
    else
      prompt = "Question:\n" .. question
      if sel and sel ~= "" then
        prompt = prompt .. ("\n\nSelected code from %s:\n```%s\n%s\n```"):format(file ~= "" and file or "the buffer", ft, sel)
      elseif ft ~= "" then
        prompt = prompt .. "\n\n(Currently editing a " .. ft .. " file.)"
      end
    end
    run(prompt, question)
  end)
end

return M
