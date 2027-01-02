-- One ad at the end of each article, from ads.yml, chosen when the site is
-- made, from the categories of the article. Nothing about the reader is used,
-- and nothing is loaded from elsewhere. ads-feed.lua takes it out of the feed.

local str = pandoc.utils.stringify

local function escape(text)
  return (text:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function settings()
  local path = pandoc.path.join({ quarto.project.directory, "_blog", "ads.yml" })
  local file = assert(io.open(path, "r"))
  local text = file:read("a")
  file:close()
  -- Pandoc reads YAML as the metadata of a document.
  return pandoc.read("---\n" .. text .. "\n---\n", "markdown").meta
end

local function about(ad, categories)
  for _, topic in ipairs(ad.topics or {}) do
    if categories[str(topic)] then return true end
  end
  return false
end

-- Sponsors first, then ours; in each, the ads about the article come first.
local function choose(ads, categories)
  for _, sponsored in ipairs({ true, false }) do
    local fallback = nil
    for _, ad in ipairs(ads) do
      if (ad.sponsor ~= nil) == sponsored then
        if about(ad, categories) then return ad end
        if ad.topics == nil then fallback = fallback or ad end
      end
    end
    if fallback then return fallback end
  end
  return nil
end

local function html(ad)
  local external = ad.sponsor and ' rel="sponsored noopener"' or ""
  return '<div class="rj-ad" role="complementary" aria-label="Advertisement">\n'
    .. '<div class="rj-ad-label"><span>Ad · ' .. escape(ad.sponsor and str(ad.sponsor) or "r-jupyter")
    .. '</span><a href="/advertising.html">Why ads?</a></div>\n'
    .. '<a class="rj-ad-body" href="' .. escape(str(ad.link)) .. '"' .. external .. '><strong>'
    .. escape(str(ad.title)) .. "</strong> <span>" .. escape(str(ad.text))
    .. '</span> <span class="rj-ad-action">' .. escape(str(ad.action)) .. " →</span></a>\n"
    .. '<a class="rj-ad-yours" href="/sponsor.html">Your ad here?</a>\n'
    .. "</div>"
end

function Pandoc(doc)
  local config = settings()
  if str(config.mode) ~= "on" then return nil end
  local categories = {}
  for _, category in ipairs(doc.meta.categories or {}) do categories[str(category)] = true end
  local ad = choose(config.ads, categories)
  if ad == nil then return nil end
  doc.blocks:insert(pandoc.RawBlock("html", html(ad)))
  return doc
end
