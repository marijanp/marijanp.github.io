-- add-meta-description.lua
excerpts = HTML.select(page, "p#excerpt")
if Table.length(excerpts) > 1 then
  Plugin.fail("Found more than one excerpt, make sure there is not more than one excerpt")
end
excerpt = excerpts[1]
if excerpt == nil then
  Plugin.exit("No excerpt defined, nothing to do")
end

head = HTML.select_one(page, "head")
function meta(attribute, key, value)
  local tag = HTML.create_element("meta")
  HTML.set_attribute(tag, attribute, key)
  HTML.set_attribute(tag, "content", value)
  HTML.append_child(head, tag)
end

description = String.trim(HTML.strip_tags(excerpt))
title = String.trim(HTML.strip_tags(HTML.select_one(head, "title")))
meta("name", "description", description)
meta("property", "og:title", title)
meta("property", "og:description", description)
meta("property", "og:type", HTML.select_one(page, "time#post-date") and "article" or "website")
meta("property", "og:url", HTML.get_attribute(HTML.select_one(head, "link[rel='canonical']"), "href"))
meta("property", "og:image", soupault_config["custom_options"]["site_url"] .. "/images/marijan.jpg")
meta("name", "twitter:card", "summary")
meta("name", "twitter:title", title)
meta("name", "twitter:description", description)
HTML.delete(excerpt)
