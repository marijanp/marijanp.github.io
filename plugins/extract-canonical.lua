-- extract-canonical.lua
canonical_link = HTML.select(page, "link[rel=\"canonical\"]")
if Table.length(canonical_link) > 1 then
  Plugin.fail("Found more than one canonical link")
end
canonical_link = canonical_link[1]
if canonical_link == nil then
  canonical_link = HTML.create_element("link")
  HTML.set_attribute(canonical_link, "rel", "canonical")
  local path = Regex.replace(page_url, "/$", "") .. "/"
  HTML.set_attribute(canonical_link, "href", soupault_config["custom_options"]["site_url"] .. path)
end

head = HTML.select_one(page, "head")
HTML.append_child(head, canonical_link)
