# apa_tbl(): APA tables for apaquarto 7.x
#
# PDF:  papaja's own LaTeX table (booktabs, column spanners); apaquarto adds the
#       "Table N" label, the caption and the note.
# Word: flextable, because papaja drops column spanners in .docx.
#
# Use in a chunk with `label: tbl-...`, `tbl-cap: "..."` and, if needed, `apa-note: "..."`.
# Cite in the text as @tbl-... (works in PDF and Word).
# Write cells and column names as plain text (%, ×, σ are fine).
# The PDF needs these LaTeX packages in the YAML (header-includes):
#   \usepackage{threeparttable} \usepackage{threeparttablex} \usepackage{booktabs} \usepackage{multirow}
#
# col_spanners: papaja style, e.g. list("Model 1" = c(2, 3), "Model 2" = c(4, 5))
# align:        papaja style, e.g. c("l", rep("c", 6))

apa_tbl <- function(x, col.names = names(x), col_spanners = NULL, align = NULL, ...) {
  if (knitr::is_latex_output()) {
    # papaja escapes the cells but not the column names or spanner labels
    esc <- function(s) gsub("([%&_#$])", "\\\\\\1", s)
    if (!is.null(col_spanners)) names(col_spanners) <- esc(names(col_spanners))
    # R-hat written as "R\u0302" (R + combining circumflex) prints badly in
    # LaTeX; set it as math instead
    hat <- function(s) gsub("R\u0302", "$\\widehat{R}$", s, fixed = TRUE)
    tex <- papaja::apa_table(x, col.names = hat(esc(col.names)), col_spanners = col_spanners,
                             align = align, placement = NULL, escape = TRUE, ...)
    body <- regmatches(tex, regexpr("\\\\begin\\{tabular\\}.*\\\\end\\{tabular\\}", tex))
    if (length(body) != 1) stop("apa_tbl(): papaja output has no tabular; papaja may have changed")
    # \noindent directly before the tabular: otherwise it gets a paragraph indent
    # One raw LaTeX block, so pandoc passes it through as written (otherwise it
    # splits \noindent from the tabular into paragraphs of their own)
    return(knitr::asis_output(paste0("```{=latex}\n\\vspace{0.75\\baselineskip}\n\\noindent", body,
                                     "\n\\vspace{0.5\\baselineskip}\n```")))
  }
  ft <- flextable::flextable(x)
  ft <- flextable::set_header_labels(ft, values = stats::setNames(as.list(col.names), names(x)))
  if (!is.null(col_spanners)) {
    labels <- character(0); widths <- integer(0); col <- 1
    for (s in names(col_spanners)) {
      from <- col_spanners[[s]][1]; to <- col_spanners[[s]][2]
      if (from > col) { labels <- c(labels, ""); widths <- c(widths, from - col) }
      labels <- c(labels, s); widths <- c(widths, to - from + 1); col <- to + 1
    }
    if (col <= ncol(x)) { labels <- c(labels, ""); widths <- c(widths, ncol(x) - col + 1) }
    ft <- flextable::add_header_row(ft, values = labels, colwidths = widths)
  }
  ft <- flextable::theme_apa(ft)
  if (!is.null(align)) {
    for (j in seq_along(align)) {
      ft <- flextable::align(ft, j = j, part = "all",
                             align = c(l = "left", c = "center", r = "right")[[align[j]]])
    }
  }
  flextable::autofit(ft)
}
