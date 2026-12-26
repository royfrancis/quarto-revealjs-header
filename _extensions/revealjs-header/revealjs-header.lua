-- quarto revealjs-header extension

--- Register JavaScript and CSS assets for this extension.
--- This is safe to call once for revealjs documents.
local function ensure_html_dependencies()
  quarto.doc.add_html_dependency({
    name = "revealjs-header",
    scripts = {
      { path = "revealjs-header.js", attribs = { defer = "true" } }
    },
    stylesheets = { "revealjs-header.css" }
  })
end

--- Convert a metadata value to a non-empty string.
--- @param value any Metadata value.
--- @return string|nil
local function to_non_empty_string(value)
  if value == nil then
    return nil
  end

  local as_string = pandoc.utils.stringify(value)
  if as_string == nil then
    return nil
  end

  if as_string:match("^%s*$") then
    return nil
  end

  return as_string
end

-- Typographic characters that Pandoc puts in metadata text, and what was typed.
local typed_characters = {
  ["\u{2013}"] = "--",
  ["\u{2014}"] = "---",
  ["\u{2026}"] = "...",
  ["\u{2019}"] = "'"
}

--- Convert a metadata value to a non-empty string, as it was typed. Used for
--- paths, links and CSS, where typographic characters give another value.
--- @param value any Metadata value.
--- @return string|nil
local function to_typed_string(value)
  if pandoc.utils.type(value) ~= "Inlines" then
    return to_non_empty_string(value)
  end

  return to_non_empty_string(value:walk({
    Str = function(el)
      return pandoc.Str((el.text:gsub(utf8.charpattern, typed_characters)))
    end,
    Quoted = function(el)
      local mark = el.quotetype == "SingleQuote" and "'" or '"'
      return pandoc.Inlines({ pandoc.Str(mark) }) .. el.content .. { pandoc.Str(mark) }
    end
  }))
end

--- Check if a path or link points to a local file.
--- @param path string
--- @return boolean
local function is_file(path)
  local file = io.open((path:gsub("[?#].*$", "")), "r")
  if file == nil then
    return false
  end

  file:close()
  return true
end

--- Make a path from the root of the project relative to the document. Quarto does
--- this for images and links in the document, but not for added HTML.
--- @param path string|nil
--- @return string|nil
local function from_project_root(path)
  local offset = quarto.project.offset
  if path ~= nil and offset ~= nil and path:match("^/[^/]") then
    return offset .. path
  end

  return path
end

--- Convert a metadata value to a path or link. A file can have a typographic
--- character in its name, and is then used with that name.
--- @param value any Metadata value.
--- @return string|nil
local function to_path(value)
  local typed = from_project_root(to_typed_string(value))
  local as_read = from_project_root(to_non_empty_string(value))
  if typed ~= as_read and is_file(as_read) and not is_file(typed) then
    return as_read
  end

  return typed
end

--- Convert a metadata value to a CSS length. Plain numbers are read as pixels.
--- @param value any Metadata value.
--- @return string|nil
local function to_css_length(value)
  local as_string = to_typed_string(value)
  if as_string ~= nil and tonumber(as_string) ~= nil then
    return as_string .. "px"
  end

  return as_string
end

--- Build the inline style that passes the logo sizes to the stylesheet.
--- @param logo table Logo options.
--- @return string
local function make_style(logo)
  local properties = {
    { "--qrh-logo-height", logo.height },
    { "--qrh-logo-padding-top", logo.padding_top },
    { "--qrh-logo-padding-side", logo.padding_side }
  }

  local style = ""
  for _, property in ipairs(properties) do
    local name, value = property[1], property[2]
    if value ~= nil then
      style = style .. name .. ":" .. value .. ";"
    end
  end

  return style
end

--- Create a logo image inline.
--- @param logo table Logo options.
--- @param path string Image path.
--- @param class_name string|nil Optional CSS class to apply to the image.
--- @return Inline
local function make_image(logo, path, class_name)
  local classes = {}
  if class_name ~= nil then
    classes = { class_name }
  end

  local attributes = {}
  local style = make_style(logo)
  if style ~= "" then
    attributes = { { "style", style } }
  end

  local image_attr = pandoc.Attr("", classes, attributes)
  return pandoc.Image(logo.alt or "Logo", path, "", image_attr)
end

--- Create the images of one logo.
--- With a dark variant, both images are added and the stylesheet shows one.
--- @param logo table Logo options.
--- @return table List of inlines.
local function make_images(logo)
  if logo.path_dark == nil then
    return { make_image(logo, logo.path) }
  end

  return {
    make_image(logo, logo.path, "qrh-logo-default"),
    make_image(logo, logo.path_dark, "qrh-logo-dark")
  }
end

--- Wrap inlines in a link when URL exists.
--- @param inlines table The list of inlines to wrap.
--- @param url string|nil URL target.
--- @return table List of inlines.
local function with_optional_link(inlines, url)
  if url == nil then
    return inlines
  end

  return { pandoc.Link(inlines, url) }
end

--- Build one logo container as a Div block.
--- @param logo table Logo options.
--- @param class_name string CSS class to apply to the container.
--- @return Block
local function make_logo_div(logo, class_name)
  if logo.path == nil then
    -- Keep an empty placeholder so the two-column layout remains stable.
    return pandoc.Div({}, { class = class_name })
  end

  local content = with_optional_link(make_images(logo), logo.url)
  return pandoc.Div({ pandoc.Plain(content) }, { class = class_name })
end

--- Read the options of one logo from document metadata. A plain value is the path.
--- @param meta Meta
--- @param side string Side of the header, "left" or "right".
--- @return table
local function read_logo(meta, side)
  local options = meta["logo-" .. side]
  if options == nil or pandoc.utils.type(options) == "boolean" then
    return {}
  end

  if pandoc.utils.type(options) ~= "table" then
    options = { path = options }
  end

  return {
    path = to_path(options["path"]),
    path_dark = to_path(options["path-dark"]),
    alt = to_non_empty_string(options["alt"]),
    height = to_css_length(options["height"]),
    url = to_path(options["url"]),
    padding_top = to_css_length(options["padding-top"]),
    padding_side = to_css_length(options["padding-" .. side])
  }
end

--- Pandoc document filter entrypoint.
--- @param doc Pandoc
--- @return Pandoc
function Pandoc(doc)
  if not quarto.doc.is_format("revealjs") then
    return doc
  end

  local left = read_logo(doc.meta, "left")
  local right = read_logo(doc.meta, "right")
  if left.path == nil and right.path == nil then
    return doc
  end

  ensure_html_dependencies()

  local header = pandoc.Div(
    {
      make_logo_div(left, "header-logo-left"),
      make_logo_div(right, "header-logo-right")
    },
    { class = "reveal-header" }
  )

  -- The header is added after the slides. Inside a slide, it would be removed with
  -- a hidden slide and change how the images of the slide are laid out.
  quarto.doc.include_text("after-body", pandoc.write(pandoc.Pandoc({ header }), "html"))
  return doc
end
