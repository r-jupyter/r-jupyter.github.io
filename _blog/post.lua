-- The header of posts, drawn by title-block.html.
--
-- A post that opens with an image shows it first, above its title: the
-- image, and the photo credit that follows it, if any, leave the body for
-- the lead-image variable.
--
-- Authors show with their avatar and a link, from the avatars and author-urls
-- of blog/posts/_metadata.yml, in the post-authors variable. An author's own
-- url, in the front matter of a post, comes first.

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

function Pandoc(doc)
  lead_image(doc)
  doc.meta["post-authors"] = authors(doc.meta)
  return doc
end
