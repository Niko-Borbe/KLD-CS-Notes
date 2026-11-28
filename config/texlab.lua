-- Neovim (LazyVim) config for LaTeX on Termux. Installed by
-- scripts/setup-termux.sh as ~/.config/nvim/lua/plugins/texlab.lua
--
--   texlab  (Termux-native)  diagnostics, completion, formatting, chktex
--   :w      runs lualatex directly (autocmd below); texlab does not build
--
-- Install in Termux first:
--   pkg install texlab
--   which lualatex chktex latexindent   # all should resolve
--
-- Commands:  :KldBuild  build now    :KldClean  remove build files (keeps the PDF)
--            :KldBuildToggle  auto-build on/off
-- Keys (tex files): <leader>cb build           <leader>cc clean

-- Build the current .tex file by calling lualatex directly (no latexmk: it keeps
-- a "failed last time" state and then refuses to rebuild an unchanged file).
-- lualatex is rerun, up to 3 passes in all, while the .aux file keeps changing
-- or the log asks for a rerun, which is what fills in "page 1 of N" and
-- cross-references. The build runs in the background, so the editor never
-- blocks, and a save during a running build restarts it.
local function kld_setup_build()
  vim.g.kld_autobuild = vim.g.kld_autobuild ~= false -- on unless set to false
  local jobs = {} -- file -> running job id
  local MAX_PASSES = 3

  local function read(path)
    local ok, lines = pcall(vim.fn.readfile, path)
    return ok and table.concat(lines, "\n") or ""
  end

  -- only main documents are built, not \input-ed files such as course.tex
  local function is_document(buf)
    for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 80, false)) do
      if line:match("^%s*\\documentclass") then return true end
    end
    return false
  end

  -- errors from <name>.log (lualatex runs with -file-line-error) -> quickfix items
  local function log_errors(dir, name)
    local items = {}
    local ok, lines = pcall(vim.fn.readfile, dir .. "/" .. name .. ".log")
    if not ok then return items, {} end
    for _, l in ipairs(lines) do
      local f, n, msg = l:match("^(%.?/?[^:]+%.%a+):(%d+): (.+)$")
      if f then
        if f:sub(1, 1) ~= "/" then f = dir .. "/" .. f:gsub("^%./", "") end
        table.insert(items, { filename = f, lnum = tonumber(n), text = msg })
      end
    end
    local tail = {}
    for k = math.max(1, #lines - 5), #lines do table.insert(tail, lines[k]) end
    return items, tail
  end

  local function build(buf, manual)
    buf = (buf and buf > 0) and buf or vim.api.nvim_get_current_buf()
    local file = vim.api.nvim_buf_get_name(buf)
    if file == "" then return end
    if not is_document(buf) then
      if manual then
        vim.notify("KldBuild: no \\documentclass here, so not a main document", vim.log.levels.WARN)
      end
      return
    end
    if vim.fn.executable("lualatex") == 0 then
      vim.notify("KldBuild: lualatex not found (install TeX Live in Termux)", vim.log.levels.ERROR)
      return
    end

    local dir = vim.fn.fnamemodify(file, ":p:h")
    local base = vim.fn.fnamemodify(file, ":t")
    local name = vim.fn.fnamemodify(file, ":t:r")
    local aux, log = dir .. "/" .. name .. ".aux", dir .. "/" .. name .. ".log"

    -- Find kld.cls by walking up from the note, so the build does not depend on
    -- the ~/texmf symlink. The trailing colon keeps TeX's default search path.
    local env = {}
    local cls = vim.fs.find("kld.cls", { upward = true, path = dir, type = "file" })[1]
    if cls then
      env.TEXINPUTS = vim.fn.fnamemodify(cls, ":h") .. ":" .. (vim.env.TEXINPUTS or "")
    end

    if jobs[file] then vim.fn.jobstop(jobs[file]) end -- restart on a newer save
    local pass = 0

    local function report_failure(code)
      local items, tail = log_errors(dir, name)
      vim.fn.setqflist({}, "r", { title = "LaTeX " .. name, items = items })
      local msg = ("Build of %s failed (lualatex exit %d): %d error line(s). :copen to list, or read %s.log")
        :format(base, code, #items, name)
      if #items == 0 and #tail > 0 then msg = msg .. "\n" .. table.concat(tail, "\n") end
      vim.notify(msg, vim.log.levels.ERROR)
    end

    local function run()
      pass = pass + 1
      local before = read(aux)
      local id
      id = vim.fn.jobstart({
        "lualatex", "-interaction=nonstopmode", "-synctex=1", "-file-line-error", base,
      }, {
        cwd = dir, -- the build lands next to the note
        env = env,
        on_exit = function(_, code)
          if jobs[file] ~= id then return end -- superseded by a newer build
          jobs[file] = nil
          vim.schedule(function()
            if code ~= 0 then return report_failure(code) end
            local needs_rerun = read(aux) ~= before
              or read(log):find("Rerun to get", 1, true) ~= nil
              or read(log):find("may have changed", 1, true) ~= nil
            if needs_rerun and pass < MAX_PASSES then
              run()
            else
              vim.fn.setqflist({}, "r", { title = "LaTeX", items = {} })
              vim.notify(("Built %s.pdf (%d pass%s)"):format(name, pass, pass == 1 and "" or "es"))
            end
          end)
        end,
      })
      if id <= 0 then
        vim.notify("KldBuild: could not start lualatex", vim.log.levels.ERROR)
        return
      end
      jobs[file] = id
    end
    run()
  end

  -- remove build files next to the note (the PDF is kept)
  local function clean(buf)
    buf = (buf and buf > 0) and buf or vim.api.nvim_get_current_buf()
    local file = vim.api.nvim_buf_get_name(buf)
    if file == "" then return end
    local dir = vim.fn.fnamemodify(file, ":p:h")
    local name = vim.fn.fnamemodify(file, ":t:r")
    local n = 0
    for _, ext in ipairs({ "aux", "log", "out", "toc", "lof", "lot", "fls", "fdb_latexmk",
      "synctex.gz", "bbl", "blg", "nav", "snm", "vrb" }) do
      local f = dir .. "/" .. name .. "." .. ext
      if vim.fn.filereadable(f) == 1 and vim.fn.delete(f) == 0 then n = n + 1 end
    end
    vim.notify(("Removed %d build file(s) for %s"):format(n, name))
  end

  local group = vim.api.nvim_create_augroup("KldBuild", { clear = true })
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    pattern = "*.tex",
    desc = "Build the LaTeX file with lualatex after every save",
    callback = function(args)
      if vim.g.kld_autobuild then build(args.buf, false) end
    end,
  })
  vim.api.nvim_create_user_command("KldBuild", function() build(nil, true) end,
    { desc = "Build the current LaTeX file now" })
  vim.api.nvim_create_user_command("KldClean", function() clean() end,
    { desc = "Remove the build files of the current LaTeX file (keeps the PDF)" })
  vim.api.nvim_create_user_command("KldBuildToggle", function()
    vim.g.kld_autobuild = not vim.g.kld_autobuild
    vim.notify("Auto-build on save: " .. (vim.g.kld_autobuild and "on" or "off"))
  end, { desc = "Toggle building on every save" })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "tex",
    callback = function(args)
      local o = { buffer = args.buf }
      vim.keymap.set("n", "<leader>cb", "<cmd>KldBuild<cr>", vim.tbl_extend("force", o, { desc = "LaTeX: Build" }))
      vim.keymap.set("n", "<leader>cc", "<cmd>KldClean<cr>", vim.tbl_extend("force", o, { desc = "LaTeX: Clean build files" }))
    end,
  })
end

return {
  {
    "neovim/nvim-lspconfig",
    init = function()
      -- treat *.tex as LaTeX, not plain TeX
      vim.g.tex_flavor = "latex"
      kld_setup_build()
    end,
    opts = {
      servers = {
        texlab = {
          -- use the binary from `pkg install texlab` (Mason can't run on Android)
          mason = false,
          cmd = { "texlab" },
          settings = {
            texlab = {
              build = {
                executable = "lualatex", -- only used by :LspTexlabBuild; :w uses kld_setup_build()
                args = {
                  "-interaction=nonstopmode",
                  "-synctex=1",
                  "-file-line-error",
                  "%f",
                },
                onSave = false, -- building on :w is done by kld_setup_build() above
                forwardSearchAfter = false, -- no PDF viewer on the phone
              },
              chktex = {
                onOpenAndSave = true,
                onEdit = false,
              },
              diagnosticsDelay = 300,
              latexFormatter = "latexindent",
              latexindent = { modifyLineBreaks = false },
              bibtexFormatter = "texlab",
              formatterLineLength = 80,
            },
          },
        },
      },
    },
  },

  -- make sure Mason never tries to install texlab/chktex on Termux
  {
    "mason-org/mason.nvim",
    optional = true,
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(t)
        return t ~= "texlab" and t ~= "chktex" and t ~= "latexindent"
      end, opts.ensure_installed or {})
    end,
  },
}
