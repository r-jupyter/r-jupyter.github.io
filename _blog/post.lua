-- The header of posts, drawn by title-block.html.
--
-- A post that opens with an image shows it first, above its title: the
-- image, and the photo credit that follows it, if any, leave the body for
-- the lead-image variable.
--
-- Authors show with their avatar and a link, from the avatars and author-urls
-- of blog/posts/_metadata.yml, in the post-authors variable. An author's own
-- url, in the front matter of a post, comes first.
--
-- The posts listed in related, by the names of their folders, show as cards at
-- the end, with the title, description and image of their own front matter.

local str = pandoc.utils.stringify

local function escape(text)
  return (text:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function image_of(block)
  if block == nil then return nil end
  if block.t == "Figure" then
    local images = {}
    block:walk({ Image = function(image) table.insert(images, image) end })
    return #images == 1 and images[1] or nil
  end
  if (block.t == "Para" or block.t == "Plain") and #block.content == 1
      and block.content[1].t == "Image" then
    return block.content[1]
  end
  return nil
end

local function lead_image(doc)
  local image = image_of(doc.blocks[1])
  if image == nil then return end

  local alt = image.attributes["fig-alt"] or str(image.caption)
  local html = '<img src="' .. escape(image.src) .. '" alt="' .. escape(alt) .. '">'
  doc.blocks:remove(1)

  local credit = doc.blocks[1]
  if credit and credit.t == "Div" and credit.classes:includes("photo-credit") then
    html = html .. "\n" .. pandoc.write(pandoc.Pandoc({ credit }), "html")
    doc.blocks:remove(1)
  end
  doc.meta["lead-image"] = pandoc.MetaBlocks({ pandoc.RawBlock("html", html) })
end

local function authors(meta)
  local avatars = {}
  for name, path in pairs(meta.avatars or {}) do avatars[name] = str(path) end
  local urls = {}
  for name, url in pairs(meta["author-urls"] or {}) do urls[name] = str(url) end

  local list = meta.author or {}
  -- One author, as a name or with fields, is a list of one.
  if pandoc.utils.type(list) ~= "List" then list = { list } end

  local result = {}
  for i, author in ipairs(list) do
    local name = str(author.name or author)
    local entry = { name = pandoc.MetaString(name) }
    if avatars[name] then entry.avatar = pandoc.MetaString(avatars[name]) end
    -- Quarto leaves names in author, and the other fields in by-author.
    local fields = (meta["by-author"] or {})[i] or {}
    local url = fields.url and str(fields.url) or urls[name]
    if url then entry.url = pandoc.MetaString(url) end
    -- A, B and C.
    if i < #list - 1 then entry.comma = true end
    if i == #list - 1 then entry["and"] = true end
    table.insert(result, pandoc.MetaMap(entry))
  end
  return pandoc.MetaList(result)
end

-- The front matter of another post.
local function front_matter(folder)
  local path = pandoc.path.join({ quarto.project.directory, "blog", "posts", folder, "index.qmd" })
  local file = io.open(path, "r")
  if file == nil then error("related: there is no post in blog/posts/" .. folder) end
  local text = file:read("a")
  file:close()
  return pandoc.read(text, "markdown").meta
end

local function related(doc)
  local folders = doc.meta.related
  if folders == nil then return end
  if pandoc.utils.type(folders) ~= "List" then folders = { folders } end

  local cards = pandoc.List()
  for _, folder in ipairs(folders) do
    folder = str(folder)
    local meta = front_matter(folder)
    local card = pandoc.List()
    if meta.image then
      local src = str(meta.image)
      if not src:match("^%a+://") and not src:match("^/") then
        src = "/blog/posts/" .. folder .. "/" .. src
      end
      -- The title says what the link is: the image is decorative.
      card:insert(pandoc.RawInline("html", '<img src="' .. escape(src) .. '" alt="" loading="lazy">'))
    end
    card:insert(pandoc.Span(pandoc.Inlines(str(meta.title)), { class = "rj-related-title" }))
    if meta.description then
      card:insert(pandoc.Span(pandoc.Inlines(str(meta.description)), { class = "rj-related-description" }))
    end
    cards:insert(pandoc.Plain({
      pandoc.Link(card, "/blog/posts/" .. folder .. "/index.qmd", "", { class = "rj-related-card" })
    }))
  end

  doc.blocks:insert(pandoc.Header(2, "Related articles", { id = "related-articles" }))
  doc.blocks:insert(pandoc.Div(cards, { class = "rj-related" }))
end

function Pandoc(doc)
  lead_image(doc)
  doc.meta["post-authors"] = authors(doc.meta)
  related(doc)
  return doc
end
