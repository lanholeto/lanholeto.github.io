-- Builds the lists of the CV page and its PDF from the data files. Runs automatically on render.
--   publications/publications.yml -> cv/_articles.md, _chapters.md, _other.md, _thesis.md
--   data/talks.yml    -> cv/_talks.md        data/teaching.yml -> cv/_teaching.md
--   data/courses.yml  -> cv/_training.md     data/events.yml   -> cv/_organized.md, _attended.md
--   data/media.yml    -> cv/_media.md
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
local groups = { article = {}, chapter = {}, other = {}, thesis = {} }   -- preprints stay on the Publications page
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
local names = { article = "_articles.md", chapter = "_chapters.md", other = "_other.md", thesis = "_thesis.md" }
for kind, list in pairs(groups) do
  table.sort(list, function(a, b) if a.date == b.date then return a.line < b.line end return a.date > b.date end)
  local out = {}
  for i, e in ipairs(list) do out[#out + 1] = i .. ". " .. e.line .. "\n" end
  save("cv/" .. names[kind], table.concat(out, "\n"))
end

local str = pandoc.utils.stringify
local function has(x) return x ~= nil and txt(x) ~= "" end
local function hours(x)
  if not x.hours then return "" end
  local h = str(x.hours)
  return " (" .. h:gsub(" each$", "") .. " hours" .. (h:match(" each$") or "") .. ")"
end
-- Writes `items` under ### headings. `sections` = { {heading, value}, ... }, `field` is compared with value.
local function sections_md(items, sections, pick, line, numbered)
  local out = {}
  for _, s in ipairs(sections) do
    local n = 0
    for _, it in ipairs(items) do
      if pick(it) == s[2] then
        if n == 0 then out[#out + 1] = (#out > 0 and not numbered and "\n" or "") .. "### " .. s[1] .. "\n" end
        n = n + 1
        out[#out + 1] = (numbered and (n .. ". ") or "- ") .. line(it) .. (numbered and "\n" or "")
      end
    end
  end
  return table.concat(out, "\n") .. "\n"
end

save("cv/_talks.md", sections_md(load("data/talks.yml"), {
  { "Oral presentations", "oral" }, { "Posters", "poster" }, { "Invited talks and seminars", "talk" },
  { "Presentations and abstracts as co-author", "coauthor" },
}, function(t)
  local f = str(t.format)
  if f == "Invited talk" or f == "Seminar" then return "talk" end
  if str(t.role) == "co-author" then return "coauthor" end
  return f:match("^Oral") and "oral" or "poster"
end, function(t)
  local a = has(t.authors) and txt(t.authors):gsub("Anholeto LA", "**Anholeto LA**") .. ". " or ""
  return a .. txt(t.title) .. ". " .. txt(t.event) .. ", " .. str(t.year) .. "." .. (has(t.note) and " " .. txt(t.note) .. "." or "")
end, true))

save("cv/_teaching.md", sections_md(load("data/teaching.yml"), {
  { "Course taught", "Course" }, { "Guest lectures", "Lecture" }, { "Workshops and short courses", "Workshop" },
  { "Teaching assistantships and internships", "Assistant" },
}, function(t) return str(t.kind) end, function(t)
  return "**" .. str(t.year) .. "** " .. txt(t.title) .. ". " .. (has(t.course) and "Course: " .. txt(t.course) .. ". " or "")
    .. (has(t.level) and txt(t.level) .. ". " or "") .. txt(t.institution) .. hours(t) .. "."
end))

save("cv/_training.md", sections_md(load("data/courses.yml"), {
  { "Research methods", "Research methods" }, { "Parasitology and control", "Parasitology and control" },
  { "Professional skills", "Professional skills" }, { "General", "General" },
}, function(c) return str(c.area) end, function(c)
  return "**" .. str(c.year) .. "** " .. txt(c.title) .. ". " .. txt(c.institution) .. hours(c) .. "."
end))

for file, role in pairs({ _organized = "Organizer", _attended = "Attendee" }) do
  local rows = {}
  for _, e in ipairs(load("data/events.yml")) do
    if str(e.role) == role then
      rows[#rows + 1] = "- **" .. str(e.year) .. "** " .. txt(e.title) .. "." .. (has(e.place) and " " .. txt(e.place) or "")
        .. hours(e) .. ((has(e.place) or e.hours) and "." or "") .. "\n"
    end
  end
  save("cv/" .. file .. ".md", table.concat(rows))
end

local media = {}
for _, m in ipairs(load("data/media.yml")) do
  local title = has(m.url) and "[" .. txt(m.title) .. "](" .. str(m.url) .. ")" or txt(m.title)
  media[#media + 1] = "- **" .. str(m.when) .. "** " .. title .. ". " .. txt(m.outlet) .. ".\n"
end
save("cv/_media.md", table.concat(media))
