-- Personal LaTeX snippets (loaded by LuaSnip's lua loader)
-- luasnip-latex-snippets already provides: beg, ali, mk, dm, //, sr, td, __, RR, ->, ...
local ls = require("luasnip")
local s, i, t, c, f = ls.snippet, ls.insert_node, ls.text_node, ls.choice_node, ls.function_node
local fmta = require("luasnip.extras.fmt").fmta

local function in_math()
	return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end
local function in_text()
	return not in_math()
end
local function line_begin(line_to_cursor, matched_trigger)
	return line_to_cursor:sub(1, -(#matched_trigger + 1)):match("^%s*$") ~= nil
end

-- Turn a caption/title into a label: "Mein Bild 1" -> "mein-bild-1"
local function slug(args)
	local text = (args[1][1] or ""):lower()
	text = text:gsub("ä", "ae"):gsub("ö", "oe"):gsub("ü", "ue"):gsub("ß", "ss")
	return (text:gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", ""))
end

local snippets = {
	-- Environments ----------------------------------------------------------
	s(
		{ trig = "fig", dscr = "figure" },
		fmta(
			[[
\begin{figure}[<>]
  \centering
  \includegraphics[width=<>\textwidth]{<>}
  \caption{<>}
  \label{fig:<>}
\end{figure}
]],
			{ i(1, "htbp"), i(2, "0.8"), i(3, "path"), i(4, "Caption"), f(slug, { 4 }) }
		),
		{ condition = line_begin }
	),
	s(
		{ trig = "tab", dscr = "table" },
		fmta(
			[[
\begin{table}[<>]
  \centering
  \caption{<>}
  \label{tab:<>}
  \begin{tabular}{<>}
    <>
  \end{tabular}
\end{table}
]],
			{ i(1, "htbp"), i(2, "Caption"), f(slug, { 2 }), i(3, "ll"), i(0) }
		),
		{ condition = line_begin }
	),
	s(
		{ trig = "item", dscr = "itemize" },
		fmta("\\begin{itemize}\n  \\item <>\n\\end{itemize}", { i(0) }),
		{ condition = line_begin }
	),
	s(
		{ trig = "enum", dscr = "enumerate" },
		fmta("\\begin{enumerate}\n  \\item <>\n\\end{enumerate}", { i(0) }),
		{ condition = line_begin }
	),
	s(
		{ trig = "eq", dscr = "equation with label" },
		fmta("\\begin{equation}\n  <>\n  \\label{eq:<>}\n\\end{equation}", { i(1), i(2) }),
		{ condition = line_begin }
	),

	-- Sections (label generated from the title) -------------------------------
	s(
		{ trig = "sec", dscr = "section" },
		fmta("\\section{<>}\n\\label{sec:<>}\n", { i(1), f(slug, { 1 }) }),
		{ condition = line_begin }
	),
	s(
		{ trig = "ssec", dscr = "subsection" },
		fmta("\\subsection{<>}\n\\label{sec:<>}\n", { i(1), f(slug, { 1 }) }),
		{ condition = line_begin }
	),
	s(
		{ trig = "sssec", dscr = "subsubsection" },
		fmta("\\subsubsection{<>}\n\\label{sec:<>}\n", { i(1), f(slug, { 1 }) }),
		{ condition = line_begin }
	),

	-- Beamer ------------------------------------------------------------------
	s(
		{ trig = "frame", dscr = "beamer frame" },
		fmta("\\begin{frame}{<>}\n  <>\n\\end{frame}", { i(1, "Title"), i(0) }),
		{ condition = line_begin }
	),
	s(
		{ trig = "cols", dscr = "beamer two columns" },
		fmta(
			[[
\begin{columns}[T]
  \begin{column}{<>\textwidth}
    <>
  \end{column}
  \begin{column}{<>\textwidth}
    <>
  \end{column}
\end{columns}
]],
			{ i(1, "0.5"), i(2), i(3, "0.5"), i(0) }
		),
		{ condition = line_begin }
	),

	-- Preamble (LuaLaTeX, German) -----------------------------------------------
	s(
		{ trig = "pre", dscr = "LuaLaTeX preamble (German)" },
		fmta(
			[[
\documentclass[<>]{<>}

\usepackage{fontspec}
\usepackage[ngerman]{babel}
\usepackage[autostyle]{csquotes}
\usepackage{amsmath, amssymb}
\usepackage{graphicx}
\usepackage{microtype}
\usepackage[backend=biber, style=<>]{biblatex}
\addbibresource{<>.bib}
\usepackage{hyperref}
\usepackage[ngerman, capitalise]{cleveref}

\title{<>}
\author{<>}
\date{\today}

\begin{document}
\maketitle

<>

\printbibliography
\end{document}
]],
			{
				i(1, "a4paper, 11pt"),
				c(2, { t("article"), t("scrartcl"), t("beamer"), t("report") }),
				i(3, "authoryear"),
				i(4, "references"),
				i(5, "Titel"),
				i(6, "Autor"),
				i(0),
			}
		),
		{ condition = line_begin }
	),

	-- Text helpers ------------------------------------------------------------
	s({ trig = "enq", dscr = "\\enquote{}" }, fmta("\\enquote{<>}<>", { i(1), i(0) }), { condition = in_text }),
	s({ trig = "cref", dscr = "\\cref{}" }, fmta("\\cref{<>}<>", { i(1), i(0) }), { condition = in_text }),
	s({ trig = "emph", dscr = "\\emph{}" }, fmta("\\emph{<>}<>", { i(1), i(0) }), { condition = in_text }),
}

-- Math autosnippets (only inside math, expand without Tab) ----------------------
local autosnippets = {
	s({ trig = "tx", wordTrig = false }, fmta("\\text{<>}<>", { i(1), i(0) }), { condition = in_math }),
	s({ trig = "mbf", wordTrig = false }, fmta("\\mathbf{<>}<>", { i(1), i(0) }), { condition = in_math }),
	s({ trig = "mrm", wordTrig = false }, fmta("\\mathrm{<>}<>", { i(1), i(0) }), { condition = in_math }),
	s({ trig = "vv", wordTrig = false }, fmta("\\vec{<>}<>", { i(1), i(0) }), { condition = in_math }),
	s({ trig = "''", wordTrig = false }, t("^\\prime"), { condition = in_math }),
}

return snippets, autosnippets
