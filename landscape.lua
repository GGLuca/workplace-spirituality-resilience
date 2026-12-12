-- landscape.lua: sets chosen tables on a landscape page in the PDF.
--
-- apaquarto (7.x) has no landscape option. It sets a table in the text flow
-- as a run of raw LaTeX blocks, from "\begingroup" to "\endgroup", with the
-- table's \label{...} inside. This filter runs after apaquarto
-- (at: post-finalize) and wraps that run in pdflscape's landscape
-- environment, so the title, caption, table and note turn together.
--
-- Tables to turn: listed by label in the YAML, e.g.
--   landscape-tables: [tbl-models]
-- Needs \usepackage{pdflscape} in header-includes. PDF only; Word is untouched.

local wanted = {}

local function is_latex(b)
  return b.t == "RawBlock" and (b.format == "latex" or b.format == "tex")
end

-- Wraps the run of blocks of one table, inside one list of blocks
local function wrap(blocks, label)
  local at = nil
  for i, b in ipairs(blocks) do
    if is_latex(b) and b.text:find("\\label{" .. label .. "}", 1, true) then at = i; break end
  end
  if not at then return false end
  local first, last = nil, nil
  for i = at, 1, -1 do
    if is_latex(blocks[i]) and blocks[i].text:find("\\begingroup", 1, true) then first = i; break end
  end
  for i = at, #blocks do
    if is_latex(blocks[i]) and blocks[i].text:find("\\endgroup", 1, true) then last = i; break end
  end
  if not (first and last) then
    io.stderr:write("landscape.lua: no \\begingroup ... \\endgroup around " .. label .. "\n")
    return false
  end
  blocks:insert(last + 1, pandoc.RawBlock("latex", "\\end{landscape}"))
  blocks:insert(first, pandoc.RawBlock("latex", "\\begin{landscape}"))
  return true
end

function Pandoc(doc)
  if not FORMAT:match("latex") then return nil end
  local list = doc.meta["landscape-tables"]
  if not list then return nil end
  for _, item in ipairs(list) do wanted[pandoc.utils.stringify(item)] = false end

  -- The table may sit inside a Div (apaquarto's float container), so every
  -- list of blocks in the document is searched, not only the top level
  doc = doc:walk({
    Blocks = function(blocks)
      for label, done in pairs(wanted) do
        if not done and wrap(blocks, label) then wanted[label] = true end
      end
      return blocks
    end
  })
  for label, done in pairs(wanted) do
    if not done then io.stderr:write("landscape.lua: no table labelled " .. label .. "\n") end
  end
  return doc
end
