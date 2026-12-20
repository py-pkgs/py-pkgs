-- PDF fallback for `emphasize-lines`.
--
-- In HTML, emphasised lines are tinted by html/emphasize-lines.html, which
-- reads each code block's data-emphasize-lines attribute. LaTeX has no such
-- hook yet, so for PDF output we re-insert the "<--------" markers that used
-- to live in the .qmd source. Keeping them out of the source means the HTML
-- copy button yields clean, runnable code.
if not FORMAT:match("latex") then
  return {}
end

local function parse_spec(spec)
  local wanted = {}
  for part in spec:gmatch("[^,]+") do
    part = part:match("^%s*(.-)%s*$")
    local first, last = part:match("^(%d+)%s*%-%s*(%d+)$")
    if first then
      for i = tonumber(first), tonumber(last) do
        wanted[i] = true
      end
    elseif part:match("^%d+$") then
      wanted[tonumber(part)] = true
    end
  end
  return wanted
end

function CodeBlock(el)
  local spec = el.attributes["emphasize-lines"]
  if not spec then
    return nil
  end
  local wanted = parse_spec(spec)
  local lines, n = {}, 0
  for line in (el.text .. "\n"):gmatch("([^\n]*)\n") do
    n = n + 1
    if wanted[n] then
      line = line .. "  <--------"
    end
    table.insert(lines, line)
  end
  el.text = table.concat(lines, "\n")
  return el
end
