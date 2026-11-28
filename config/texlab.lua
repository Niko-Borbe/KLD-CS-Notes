-- Neovim (LazyVim) config for LaTeX on Termux. Installed by
-- scripts/setup-termux.sh as ~/.config/nvim/lua/plugins/texlab.lua
--
--   texlab  (Termux-native)  diagnostics, completion, formatting, chktex
--   :w      runs latexmk -lualatex ITSELF (autocmd below); texlab does not build
--
-- Install in Termux first:
--   pkg install texlab
--   which lualatex latexmk chktex latexindent   # all should resolve
--
-- Build commands:  :KldBuild  build now        :KldBuildToggle  auto-build on/off
-- Keys (tex files): <leader>cb build           <leader>cc clean build files

-- Build the current .tex file with latexmk (which drives lualatex and reruns it
-- for references and the "page of pages" count). Runs in the background, so
-- the editor never blocks, and a save during a running build restarts it.
local function kld_setup_build()
  vim.g.kld_autobuild = vim.g.kld_autobuild ~= false -- on unless set to false
  local jobs = {} -- file -> running job id

  -- only main documents are built, not \input-ed files such as course.tex
  local function is_document(buf)
    for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 80, false)) do
      if line:match("^%s*\\documentclass") then return true end
    end
    return false
  end

  -- errors from <name>.log (latexmk runs with -file-line-error) -> quickfix items
  local function log_errors(dir, name)
    local items = {}
    local ok, lines = pcall(vim.fn.readfile, dir .. "/" .. name .. ".log")
    if not ok then return items end
    for _, l in ipairs(lines) do
      local f, n, msg = l:match("^(%.?/?[^:]+%.%a+):(%d+): (.+)$")
      if f then
        if f:sub(1, 1) ~= "/" then f = dir .. "/" .. f:gsub("^%./", "") end
        table.insert(items, { filename = f, lnum = tonumber(n), text = msg })
      end
    end
    return items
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
    if vim.fn.executable("latexmk") == 0 then
      vim.notify("KldBuild: latexmk not found (pkg install texlive-bin / latexmk)", vim.log.levels.ERROR)
      return
    end

    local dir = vim.fn.fnamemodify(file, ":p:h")
    local base = vim.fn.fnamemodify(file, ":t")
    local name = vim.fn.fnamemodify(file, ":t:r")

    if jobs[file] then vim.fn.jobstop(jobs[file]) end -- restart on a newer save
    local id
    id = vim.fn.jobstart({
      "latexmk", "-lualatex", "-interaction=nonstopmode",
      "-synctex=1", "-file-line-error", base,
    }, {
      cwd = dir, -- so latexmkrc finds kld.cls and the build lands next to the note
      on_exit = function(_, code)
        if jobs[file] ~= id then return end -- superseded by a newer build
        jobs[file] = nil
        vim.schedule(function()
          if code == 0 then
            vim.fn.setqflist({}, "r", { title = "LaTeX", items = {} })
            vim.notify("Built " .. name .. ".pdf", vim.log.levels.INFO)
          else
            local items = log_errors(dir, name)
            vim.fn.setqflist({}, "r", { title = "LaTeX " .. name, items = items })
            vim.notify(
              ("Build of %s failed: %d error line(s). :copen to list, or read %s.log")
                :format(base, #items, name),
              vim.log.levels.ERROR
            )
          end
        end)
      end,
    })
    if id <= 0 then
      vim.notify("KldBuild: could not start latexmk", vim.log.levels.ERROR)
      return
    end
    jobs[file] = id
  end

  local group = vim.api.nvim_create_augroup("KldBuild", { clear = true })
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    pattern = "*.tex",
    desc = "Build the LaTeX file with latexmk (lualatex) after every save",
    callback = function(args)
      if vim.g.kld_autobuild then build(args.buf, false) end
    end,
  })
  vim.api.nvim_create_user_command("KldBuild", function() build(nil, true) end,
    { desc = "Build the current LaTeX file now" })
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
      vim.keymap.set("n", "<leader>cc", "<cmd>!latexmk -cd -C %:p:S<cr>",
        vim.tbl_extend("force", o, { desc = "LaTeX: Clean build files" }))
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
                executable = "latexmk",
                args = {
                  "-cd", -- build inside the note's own directory
                  "-lualatex",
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
