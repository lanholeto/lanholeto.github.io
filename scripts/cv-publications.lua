-- Writes cv/_articles.md, cv/_chapters.md and cv/_other.md from publications/publications.yml,
-- so the website and the CV always show the same list. Runs automatically on render.
-- It also writes cv/_training.md (courses marked `cv: true`) and data/_stats.md (the counts on the home page).
local function load(path)
  local f = assert(io.open(path, "r"))
  local yml = f:read("*a"); f:close()
  return pandoc.read("---\nitems:\n" .. yml .. "\n---\n", "markdown").meta.items
end
local function save(path, new)   -- only touch the file when something changed
  local old = io.open(path, "r"); local cur = old and old:read("*a"); if old then old:close() end
  if cur ~= new then local o = assert(io.open(path, "w")); o:write(new); o:close() end
end
local pubs = load("publications/publications.yml")
local function txt(x)
  if x == nil then return "" end
  if type(x) == "string" then return x end
  if pandoc.utils.type(x) == "Blocks" then x = pandoc.utils.blocks_to_inlines(x) end
  return (pandoc.write(pandoc.Pandoc({ pandoc.Plain(x) }), "markdown", { wrap_text = "none" }):gsub("\n+$", ""))
end
local groups = { article = {}, chapter = {}, other = {} }   -- theses and preprints stay on the Publications page
for _, p in ipairs(pubs) do
  local date = pandoc.utils.stringify(p.date)
  local line = txt(p.authors):gsub("Anholeto LA", "**Anholeto LA**") .. ". " .. txt(p.title) .. ". *" .. txt(p.journal) .. "*"
  if txt(p.details) ~= "" then line = line .. ", " .. txt(p.details) end
  line = line .. ", " .. date:sub(1, 4) .. "."
  if p.doi then
    local d = pandoc.utils.stringify(p.doi)
    line = line .. " [doi:" .. d:gsub("_", "\\_") .. "](https://doi.org/" .. d .. ")"
  end
  local group = groups[pandoc.utils.stringify(p.kind)]
  if group then table.insert(group, { date = date, line = line }) end
end
local names = { article = "_articles.md", chapter = "_chapters.md", other = "_other.md" }
for kind, list in pairs(groups) do
  table.sort(list, function(a, b) if a.date == b.date then return a.line < b.line end return a.date > b.date end)
  local out = {}
  for i, e in ipairs(list) do out[#out + 1] = i .. ". " .. e.line .. "\n" end
  save("cv/" .. names[kind], table.concat(out, "\n"))
end

local str = pandoc.utils.stringify
local rows = {}
for _, c in ipairs(load("data/courses.yml")) do
  if c.cv then
    rows[#rows + 1] = "- " .. txt(c.title) .. ". " .. txt(c.institution) .. ", " .. str(c.year) .. (c.hours and " (" .. str(c.hours) .. " hours)" or "") .. ".\n"
  end
end
save("cv/_training.md", table.concat(rows))

local function stat(n, label, href) return '<li><a href="' .. href .. '"><strong>' .. n .. "</strong><span>" .. label .. "</span></a></li>\n" end
save("data/_stats.md", '```{=html}\n<ul class="stats">\n'
  .. stat(#groups.article, "journal articles", "publications/publications.html")
  .. stat(#groups.chapter, "book chapters", "publications/publications.html")
  .. stat(#load("data/talks.yml"), "conference presentations and talks", "training/training.html")
  .. stat(#load("data/courses.yml"), "courses and certificates", "training/training.html#courses-and-certificates")
  .. "</ul>\n```\n")
