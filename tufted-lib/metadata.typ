#let seo-tags(
  title: "",
  author: none,
  description: none,
  site-url: none,
  canonical-url: none,
  image-path: none,
  page-path: none,
  website-title: "",
) = {
  // Process Absolute image path
  let og-image = if image-path == none {
    none
  } else if image-path.starts-with("http") {
    image-path
  } else if site-url != none {
    site-url.trim("/", at: end) + "/" + image-path.trim("/", at: start)
  } else {
    none
  }

  // Process OG type
  let auto-og-type = if page-path == none or page-path == "" or page-path == "/" {
    "website"
  } else {
    "article"
  }

  let resolved-title = if (title == "" or title == "Home") and website-title != "" {
    website-title
  } else if title != "" and website-title != "" and title != website-title {
    title + " · " + website-title
  } else if title != "" {
    title
  } else {
    website-title
  }

  // Open Graph
  html.elem("meta", attrs: (property: "og:title", content: resolved-title))
  html.elem("meta", attrs: (property: "og:type", content: auto-og-type))

  if description != none {
    html.meta(name: "description", content: description)
    html.elem("meta", attrs: (property: "og:description", content: description))
  }

  if canonical-url != none {
    html.elem("meta", attrs: (property: "og:url", content: canonical-url))
  }

  if author != none {
    html.meta(name: "author", content: author)
    if auto-og-type == "article" {
      html.elem("meta", attrs: (property: "article:author", content: author))
    }
  }

  if og-image != none {
    html.elem("meta", attrs: (property: "og:image", content: og-image))
    html.meta(name: "twitter:card", content: "summary_large_image")
    html.meta(name: "twitter:image", content: og-image)
  } else {
    html.meta(name: "twitter:card", content: "summary")
  }
}

/// Generate complete page metadata, including basic meta tags, SEO tags, and RSS feed links
#let metadata(
  title: "",
  author: none,
  description: "",
  lang: "zh",
  date: none,
  website-title: "",
  website-url: none,
  image-path: none,
  feed-dir: (),
) = {
  // Basic meta tags
  html.meta(charset: "utf-8")
  html.meta(name: "viewport", content: "width=device-width, initial-scale=1")
  html.meta(name: "generator", content: "Typst")

  // Page title
  let page-title = if (title == "" or title == "Home") and website-title != "" {
    website-title
  } else if title != "" and website-title != "" and title != website-title {
    title + " · " + website-title
  } else if title != "" {
    title
  } else {
    "Untitled Page"
  }
  html.title(page-title)

  // Modern favicons & touch icon
  html.link(rel: "icon", href: "/assets/favicon.svg", type: "image/svg+xml")
  html.elem("link", attrs: (rel: "icon", href: "/assets/favicon.ico", sizes: "32x32"))
  html.elem("link", attrs: (rel: "apple-touch-icon", href: "/assets/apple-touch-icon.png"))

  // Preconnect & non-blocking webfont links
  html.elem("link", attrs: (rel: "preconnect", href: "https://cdn.jsdelivr.net", crossorigin: ""))
  html.link(rel: "stylesheet", href: "https://cdn.jsdelivr.net/npm/@fontsource/ibm-plex-sans@5/400.css")
  html.link(rel: "stylesheet", href: "https://cdn.jsdelivr.net/npm/@fontsource/ibm-plex-sans@5/600.css")
  html.link(rel: "stylesheet", href: "https://cdn.jsdelivr.net/npm/@fontsource/jetbrains-mono@5/400.css")
  html.link(rel: "stylesheet", href: "https://cdn.jsdelivr.net/npm/@fontsource/jetbrains-mono@5/500.css")

  // Date
  if type(date) == datetime {
    html.meta(name: "date", content: date.display())
  } else if type(date) == str {
    html.meta(name: "date", content: date)
  }

  // RSS feed link
  if feed-dir != none and feed-dir.len() > 0 {
    let rss-title = if website-title != "" { website-title } else { title }
    html.link(
      rel: "alternate",
      type: "application/rss+xml",
      href: "/feed.xml",
      title: rss-title + " RSS Feed",
    )
  }

  // Canonical URL
  let page-path = sys.inputs.at("page-path", default: none)

  let canonical-url = if website-url != none and page-path != none {
    let clean-site-url = website-url.trim("/", at: end)
    let clean-path = page-path.trim("/")
    if clean-path == "" {
      clean-site-url + "/"
    } else {
      clean-site-url + "/" + clean-path + "/"
    }
  } else {
    none
  }

  if canonical-url != none {
    html.link(rel: "canonical", href: canonical-url)
  }

  // SEO tags (Open Graph, Twitter Card, etc.)
  seo-tags(
    title: title,
    author: author,
    description: description,
    site-url: website-url,
    image-path: image-path,
    page-path: page-path,
    canonical-url: canonical-url,
    website-title: website-title,
  )
}
