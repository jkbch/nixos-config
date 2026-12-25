return {
  "L3MON4D3/LuaSnip",
  dependencies = {
    {
      "rafamadriz/friendly-snippets",
      config = function()
        require("luasnip.loaders.from_vscode").lazy_load({
          exclude = { "tex", "latex", "plaintex" },
        })
        require("luasnip.loaders.from_vscode").lazy_load({ paths = { vim.fn.stdpath("config") .. "/snippets" } })
      end,
    },
  },
  opts = {
    enable_autosnippets = true,
    store_selection_keys = "<Tab>",
  },
  config = function(_, opts)
    local ls = require("luasnip")
    ls.setup(opts)

    local s = ls.snippet
    local t = ls.text_node
    local i = ls.insert_node
    local d = ls.dynamic_node
    local sn = ls.snippet_node
    local c = ls.choice_node
    local postfix = require("luasnip.extras.postfix").postfix
    local l = require("luasnip.extras").lambda

    vim.keymap.set({ "i", "s" }, "<C-l>", function()
      if ls.choice_active() then
        ls.change_choice(1)
      end
    end, { desc = "LuaSnip: next choice" })
    vim.keymap.set({ "i", "s" }, "<C-h>", function()
      if ls.choice_active() then
        ls.change_choice(-1)
      end
    end, { desc = "LuaSnip: previous choice" })

    local in_math = function()
      return vim.fn["vimtex#syntax#in_mathzone"]() == 1
    end

    local in_math_no_backslash = function(line_to_cursor, matched_trigger)
      if vim.fn["vimtex#syntax#in_mathzone"]() ~= 1 then
        return false
      end
      local prefix = line_to_cursor:sub(1, -(#matched_trigger + 1))
      return not prefix:match("\\$")
    end

    local line_begin_not_math = function(line_to_cursor, matched_trigger)
      if vim.fn["vimtex#syntax#in_mathzone"]() == 1 then
        return false
      end
      local prefix = line_to_cursor:sub(1, -(#matched_trigger + 1))
      return prefix:match("^%s*$") ~= nil
    end

    local line_begin_in_list = function(line_to_cursor, matched_trigger)
      if not line_begin_not_math(line_to_cursor, matched_trigger) then
        return false
      end
      for _, env in ipairs({ "itemize", "enumerate", "description" }) do
        if vim.fn["vimtex#env#is_inside"](env)[1] > 0 then
          return true
        end
      end
      return false
    end

    local label_prefixes = {
      equation = "eq",
      align = "eq",
      gather = "eq",
      multline = "eq",
      figure = "fig",
      table = "tab",
      theorem = "thm",
      lemma = "lem",
      proposition = "prop",
      corollary = "cor",
      definition = "def",
      example = "ex",
      remark = "rem",
    }
    local label_prefix = function()
      local env = vim.fn["vimtex#env#get_inner"]()
      if env.name then
        return env.open.starred ~= 1 and label_prefixes[env.name] or nil
      end
      local near = vim.fn.getline(vim.fn.line(".") - 1) .. vim.fn.getline(".")
      if near:match("\\%a*section{") or near:match("\\chapter{") then
        return "sec"
      end
    end

    local eat_closer = function(closer)
      return {
        [-1] = {
          [require("luasnip.util.events").pre_expand] = function()
            vim.schedule(function()
              local row, col = unpack(vim.api.nvim_win_get_cursor(0))
              local line = vim.api.nvim_get_current_line()
              if line:sub(col + 1, col + 1) == closer then
                vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col + 1, { "" })
              end
            end)
          end,
        },
      }
    end

    local get_visual = function(args, parent)
      if #parent.snippet.env.LS_SELECT_RAW > 0 then
        return sn(nil, i(1, parent.snippet.env.LS_SELECT_RAW))
      else
        return sn(nil, i(1))
      end
    end

    local math_postfix = function(trigger, cmd)
      return postfix({
        trig = trigger,
        match_pattern = "(\\?[%w]+)$",
        snippetType = "autosnippet",
      }, {
        l("\\" .. cmd .. "{" .. l.POSTFIX_MATCH .. "}"),
      }, { condition = in_math_no_backslash })
    end

    ls.add_snippets("tex", {
      -- 1. Document & Environments
      s({ trig = "sec", snippetType = "autosnippet" }, { t("\\section{"), d(1, get_visual), t("}"), i(0) }, { condition = line_begin_not_math }),
      s({ trig = "ssec", snippetType = "autosnippet" }, { t("\\subsection{"), d(1, get_visual), t("}"), i(0) }, { condition = line_begin_not_math }),
      s({ trig = "sssec", snippetType = "autosnippet" }, { t("\\subsubsection{"), d(1, get_visual), t("}"), i(0) }, { condition = line_begin_not_math }),
      s({ trig = "chap", snippetType = "autosnippet" }, { t("\\chapter{"), d(1, get_visual), t("}"), i(0) }, { condition = line_begin_not_math }),
      s({ trig = "par", snippetType = "autosnippet" }, { t("\\paragraph{"), d(1, get_visual), t("}"), i(0) }, { condition = line_begin_not_math }),

      s({ trig = "beg", snippetType = "autosnippet" }, {
        t("\\begin{"), i(1), t({ "}", "\t" }), d(2, get_visual), t({ "", "\\end{" }),
        ls.function_node(function(args) return args[1][1] end, { 1 }),
        t("}"), i(0),
      }, { condition = line_begin_not_math }),

      s({ trig = "dm", snippetType = "autosnippet" }, { t({ "\\[", "\t" }), i(1), t({ "", "\\]" }), i(0) }, { condition = line_begin_not_math }),
      s({ trig = "eq", snippetType = "autosnippet" }, { t({ "\\begin{equation}", "\t" }), d(1, get_visual), t({ "", "\\end{equation}" }), i(0) }, { condition = line_begin_not_math }),
      s({ trig = "--", snippetType = "autosnippet", wordTrig = false }, { t("\\item "), i(0) }, { condition = line_begin_in_list }),

      s({ trig = "dee", snippetType = "autosnippet" }, {
        t({ "\\begin{description}", "\t\\item[" }), i(1), t("] "), d(2, get_visual), t({ "", "\\end{description}" }), i(0),
      }, { condition = line_begin_not_math }),

      s({ trig = "itt", snippetType = "autosnippet" }, {
        t({ "\\begin{itemize}", "\t\\item " }), i(1), t({ "", "\\end{itemize}" }), i(0),
      }, { condition = line_begin_not_math }),

      s({ trig = "enn", snippetType = "autosnippet" }, {
        t("\\begin{enumerate}"),
        c(1, {
          t(""),
          t("[label=(\\alph*)]"),
          t("[label=(\\roman*)]"),
          t("[label=\\alph*)]"),
          t("[label=(\\arabic*)]"),
          t("[label=\\Alph*.]"),
          t("[label=\\Roman*.]"),
          sn(nil, { t("[label="), i(1, "\\arabic*."), t("]") }),
        }),
        t({ "", "\t\\item " }), d(2, get_visual), t({ "", "\\end{enumerate}" }), i(0),
      }, { condition = line_begin_not_math }),

      s({ trig = "ali", snippetType = "autosnippet" }, { t({ "\\begin{align*}", "\t" }), d(1, get_visual), t({ "", "\\end{align*}" }), i(0) }, { condition = line_begin_not_math }),
      s({ trig = "gat", snippetType = "autosnippet" }, { t({ "\\begin{gather*}", "\t" }), d(1, get_visual), t({ "", "\\end{gather*}" }), i(0) }, { condition = line_begin_not_math }),

      s({ trig = "fig", snippetType = "autosnippet" }, {
        t({ "\\begin{figure}[htbp]", "\t\\centering", "\t\\includegraphics[width=0.8\\textwidth]{" }),
        i(1), t({ "}", "\t\\caption{" }), i(2), t({ "}", "\t\\label{fig:" }), i(3), t({ "}", "\\end{figure}" }), i(0),
      }, { condition = line_begin_not_math }),

      s({ trig = "tab", snippetType = "autosnippet" }, {
        t({ "\\begin{table}[htbp]", "\t\\centering", "\t\\caption{" }),
        i(1), t({ "}", "\t\\label{tab:" }), i(2), t({ "}", "\t\\begin{tabular}{" }), i(3, "c c"),
        t({ "}", "\t\t" }), i(4), t({ "", "\t\\end{tabular}", "\\end{table}" }), i(0),
      }, { condition = line_begin_not_math }),

      s({ trig = "lbl", snippetType = "autosnippet" }, {
        ls.function_node(function() return "\\label{" .. label_prefix() .. ":" end),
        i(1), t("}"), i(0),
      }, { condition = function() return label_prefix() ~= nil end }),

      -- 2. Math Operations & Fractions
      s({ trig = "//", snippetType = "autosnippet", wordTrig = false }, { t("\\frac{"), d(1, get_visual), t("}{"), i(2), t("}"), i(0) }, { condition = in_math }),
      s({ trig = "^^", snippetType = "autosnippet", wordTrig = false }, { t("^{"), i(1), t("}"), i(0) }, { condition = in_math }),
      s({ trig = "__", snippetType = "autosnippet", wordTrig = false }, { t("_{"), i(1), t("}"), i(0) }, { condition = in_math }),
      s({ trig = "sq", snippetType = "autosnippet" }, { t("\\sqrt{"), d(1, get_visual), t("}"), i(0) }, { condition = in_math_no_backslash }),
      s({ trig = "sum", snippetType = "autosnippet" }, { t("\\sum_{"), i(1, "i=1"), t("}^{"), i(2, "n"), t("} "), i(0) }, { condition = in_math_no_backslash }),
      s({ trig = "prod", snippetType = "autosnippet" }, { t("\\prod_{"), i(1, "i=1"), t("}^{"), i(2, "n"), t("} "), i(0) }, { condition = in_math_no_backslash }),
      s({ trig = "int", snippetType = "autosnippet" }, { t("\\int_{"), i(1, "-\\infty"), t("}^{"), i(2, "\\infty"), t("} "), d(3, get_visual), t(" \\, d"), i(4, "x"), i(0) }, { condition = in_math_no_backslash }),

      s({ trig = "lr(", snippetType = "autosnippet", wordTrig = false }, { t("\\left( "), d(1, get_visual), t(" \\right)"), i(0) }, { condition = in_math, callbacks = eat_closer(")") }),
      s({ trig = "lr[", snippetType = "autosnippet", wordTrig = false }, { t("\\left[ "), d(1, get_visual), t(" \\right]"), i(0) }, { condition = in_math, callbacks = eat_closer("]") }),
      s({ trig = "lr{", snippetType = "autosnippet", wordTrig = false }, { t("\\left\\{ "), d(1, get_visual), t(" \\right\\}"), i(0) }, { condition = in_math, callbacks = eat_closer("}") }),

      -- 3. Greek Letters
      s({ trig = ";a", snippetType = "autosnippet", wordTrig = false }, { t("\\alpha") }, { condition = in_math }),
      s({ trig = ";b", snippetType = "autosnippet", wordTrig = false }, { t("\\beta") }, { condition = in_math }),
      s({ trig = ";g", snippetType = "autosnippet", wordTrig = false }, { t("\\gamma") }, { condition = in_math }),
      s({ trig = ";d", snippetType = "autosnippet", wordTrig = false }, { t("\\delta") }, { condition = in_math }),
      s({ trig = ";e", snippetType = "autosnippet", wordTrig = false }, { t("\\epsilon") }, { condition = in_math }),
      s({ trig = ";t", snippetType = "autosnippet", wordTrig = false }, { t("\\theta") }, { condition = in_math }),
      s({ trig = ";l", snippetType = "autosnippet", wordTrig = false }, { t("\\lambda") }, { condition = in_math }),
      s({ trig = ";p", snippetType = "autosnippet", wordTrig = false }, { t("\\pi") }, { condition = in_math }),
      s({ trig = ";s", snippetType = "autosnippet", wordTrig = false }, { t("\\sigma") }, { condition = in_math }),
      s({ trig = ";w", snippetType = "autosnippet", wordTrig = false }, { t("\\omega") }, { condition = in_math }),
      s({ trig = ";G", snippetType = "autosnippet", wordTrig = false }, { t("\\Gamma") }, { condition = in_math }),
      s({ trig = ";D", snippetType = "autosnippet", wordTrig = false }, { t("\\Delta") }, { condition = in_math }),
      s({ trig = ";L", snippetType = "autosnippet", wordTrig = false }, { t("\\Lambda") }, { condition = in_math }),
      s({ trig = ";O", snippetType = "autosnippet", wordTrig = false }, { t("\\Omega") }, { condition = in_math }),

      -- 4. Math & Physics Postfixes
      math_postfix("bb", "mathbb"),
      math_postfix("cal", "mathcal"),
      math_postfix("scr", "mathscr"),
      math_postfix("frak", "mathfrak"),
      math_postfix("rm", "mathrm"),
      math_postfix("bm", "bm"),
      math_postfix("bs", "boldsymbol"),
      math_postfix("bf", "mathbf"),
      math_postfix("vec", "vec"),
      math_postfix("hat", "hat"),
      math_postfix("bar", "bar"),
      math_postfix("til", "tilde"),
      math_postfix("star", "star"),
      math_postfix("dag", "dagger"),
      math_postfix("ol", "overline"),
      math_postfix("ul", "underline"),
      math_postfix("wt", "widetilde"),
      math_postfix("wh", "widehat"),
      math_postfix("ket", "ket"),
      math_postfix("bra", "bra"),
    })
  end,
}
