-- After rendering: ads are for the website, so take them out of the feeds, which
-- have the text of the articles.

local output = os.getenv("QUARTO_PROJECT_OUTPUT_DIR") or "_site"
for _, name in ipairs(pandoc.system.list_directory(output .. "/blog")) do
  if name:match("%.xml$") then
    local path = output .. "/blog/" .. name
    local file = assert(io.open(path, "rb"))
    local feed = file:read("a")
    file:close()
    feed = feed:gsub('<div class="rj%-ad".-</div>%s*<a class="rj%-ad%-body".-</div>', "")
    file = assert(io.open(path, "wb"))
    file:write(feed)
    file:close()
  end
end
