-- Writes cv/_articles.md, cv/_chapters.md and cv/_other.md from publications/publications.yml,
-- so the website and the CV always show the same list. Runs automatically on render.
local f = assert(io.open("publications/publications.yml", "r"))
local yml = f:read("*a"); f:close()
local doc = pandoc.read("---\npubs:\n" .. yml .. "\n---\n", "markdown")
local function txt(x)
  if x == nil then return "" end
  if type(x) == "string" then return x end
  if pandoc.utils.type(x) == "Blocks" then x = pandoc.utils.blocks_to_inlines(x) end
  return (pandoc.write(pandoc.Pandoc({ pandoc.Plain(x) }), "markdown", { wrap_text = "none" }):gsub("\n+$", ""))
end
local groups = { article = {}, chapter = {}, other = {} }
for _, p in ipairs(doc.meta.pubs) do
  local date = pandoc.utils.stringify(p.date)
  local line = txt(p.authors):gsub("Anholeto LA", "**Anholeto LA**") .. ". " .. txt(p.title) .. ". *" .. txt(p.journal) .. "*"
  if txt(p.details) ~= "" then line = line .. ", " .. txt(p.details) end
  line = line .. ", " .. date:sub(1, 4) .. "."
  if p.doi then
    local d = pandoc.utils.stringify(p.doi)
    line = line .. " [doi:" .. d:gsub("_", "\\_") .. "](https://doi.org/" .. d .. ")"
  end
  table.insert(groups[pandoc.utils.stringify(p.kind)], { date = date, line = line })
end
local names = { article = "_articles.md", chapter = "_chapters.md", other = "_other.md" }
for kind, list in pairs(groups) do
  table.sort(list, function(a, b) if a.date == b.date then return a.line < b.line end return a.date > b.date end)
  local out = {}
  for i, e in ipairs(list) do out[#out + 1] = i .. ". " .. e.line .. "\n" end
  local new = table.concat(out, "\n")
  local path = "cv/" .. names[kind]
  local old = io.open(path, "r"); local cur = old and old:read("*a"); if old then old:close() end
  if cur ~= new then local o = assert(io.open(path, "w")); o:write(new); o:close() end
end
