-- Neovim (LazyVim) config for texlab: Termux-native texlab + chktex,
-- auto-build with lualatex (latexmk). Installed by scripts/setup-termux.sh as
-- ~/.config/nvim/lua/plugins/texlab.lua
--
-- Install in Termux first:
--   pkg install texlab
--   which lualatex latexmk chktex latexindent   # all should resolve

return {
  {
    "neovim/nvim-lspconfig",
    init = function()
      -- treat *.tex as LaTeX, not plain TeX
      vim.g.tex_flavor = "latex"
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
                onSave = true, -- auto-build PDF whenever you :w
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
          keys = {
            { "<leader>cb", "<cmd>LspTexlabBuild<cr>", desc = "LaTeX: Build" },
            { "<leader>cc", "<cmd>!latexmk -cd -C %:p:S<cr>", desc = "LaTeX: Clean build files" },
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
