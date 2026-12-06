#import "math.typ": template-math
#import "refs.typ": template-refs
#import "notes.typ": template-notes
#import "figures.typ": template-figures
#import "blog-entry.typ": blog-entry
#import "layout.typ": full-width, margin-note
#import "links.typ": template-links
#import "metadata.typ": metadata
#import "byline.typ": template-byline

/// Inline static SVG brand mark matching the 3D Tensor-Octahedron Hero sculpture
#let brand-mark-svg() = {
  html.elem(
    "svg",
    attrs: (
      class: "site-brand-mark",
      viewBox: "0 0 64 64",
      fill: "none",
      "aria-hidden": "true",
    ),
    {
      html.elem("polygon", attrs: (class: "bm-top", points: "32,6 54,19 46,23.5 32,15.5 18,23.5 10,19"))
      html.elem("polygon", attrs: (class: "bm-left", points: "10,19 18,23.5 18,40.5 32,48.5 32,58 10,45"))
      html.elem("polygon", attrs: (class: "bm-right", points: "54,19 54,45 32,58 32,48.5 46,40.5 46,23.5"))
      html.elem("polygon", attrs: (class: "bm-core", points: "32,19 43,32 32,45 21,32"))
      html.elem("polygon", attrs: (class: "bm-glint", points: "32,19 43,32 32,32"))
    },
  )
}

/// The main wrapper function of Tufted Blog Template.
#let tufted-web(
  header-links: (:),

  // Meta data
  title: "",
  author: none,
  description: "",
  lang: "zh",
  date: none,
  category: none,
  tags: (),
  extra-info: none,
  website-title: "",
  website-url: none,

  // For SEO
  image-path: none,

  // For RSS
  feed-dir: (),

  // Custom header and footer
  header-elements: (),
  footer-elements: (),

  // Custom CSS and JS Scripts
  css: ("/assets/custom.css",),
  js-scripts: (),

  content,
) = {
  // Apply styling
  show: template-math
  show: template-refs
  show: template-notes
  show: template-figures
  show: template-links
  show: template-byline.with(author: author, date: date, extra-info: extra-info)

  set text(lang: lang)

  let asset-version = str(sys.inputs.at("asset-version", default: ""))
  let versioned-asset(path) = {
    if asset-version != "" and path.starts-with("/assets/") {
      let separator = if path.contains("?") { "&" } else { "?" }
      path + separator + "v=" + asset-version
    } else {
      path
    }
  }

  let page-path = sys.inputs.at("page-path", default: "")

  html.html(
    lang: lang,
    {
      // Head
      html.head({
        metadata(
          title: title,
          author: author,
          description: description,
          lang: lang,
          date: date,
          website-title: website-title,
          website-url: website-url,
          image-path: image-path,
          feed-dir: feed-dir,
        )

        // load CSS
        let base-css = (
          "https://cdnjs.cloudflare.com/ajax/libs/tufte-css/1.8.0/tufte.min.css",
          "/assets/tufted.css",
          "/assets/theme.css",
        )
        for (css-link) in (base-css + css).dedup() {
          html.link(rel: "stylesheet", href: versioned-asset(css-link))
        }

        // Theme script runs early to prevent FOUC
        html.script(src: versioned-asset("/assets/theme-toggle.js"))

        // Non-blocking deferred scripts
        let deferred-js = (
          "/assets/code-blocks.js",
          "/assets/format-headings.js",
          "/assets/marginnote-toggle.js",
          "/assets/toc.js",
          "/assets/back-to-top.js",
        )
        for (js-src) in (deferred-js + js-scripts).dedup() {
          html.elem("script", attrs: (src: versioned-asset(js-src), defer: ""))
        }
      })

      // Body
      html.body({
        // Site header and navigation
        html.header(
          class: "site-header site-masthead",
          {
            html.div(
              class: "site-masthead-inner",
              {
                html.div(
                  class: "site-brand-wrap",
                  {
                    html.a(
                      class: "site-brand",
                      href: "/",
                      {
                        html.div(class: "site-brand-icon", brand-mark-svg())
                        if header-elements.len() > 0 {
                          html.div(
                            class: "site-brand-name",
                            {
                              for (i, element) in header-elements.enumerate() {
                                element
                                if i < header-elements.len() - 1 {
                                  " "
                                }
                              }
                            },
                          )
                        } else if website-title != "" {
                          html.div(class: "site-brand-name", website-title)
                        }
                      },
                    )
                  },
                )

                if header-links != none {
                  html.nav(
                    class: "site-nav",
                    {
                      for (href, nav-title) in header-links {
                        let clean-nav = href.trim("/")
                        let is-active = if clean-nav == "" {
                          page-path == "" or page-path == "/"
                        } else {
                          page-path == clean-nav or page-path.starts-with(clean-nav + "/")
                        }
                        if is-active {
                          html.a(href: href, class: "is-active", nav-title)
                        } else {
                          html.a(href: href, nav-title)
                        }
                      }
                      html.elem(
                        "button",
                        attrs: (
                          id: "theme-toggle",
                          class: "theme-toggle-btn",
                          type: "button",
                          "aria-label": "切换主题",
                        ),
                        "",
                      )
                    },
                  )
                }
              },
            )
          },
        )

        // Main content
        html.article(
          html.section(content),
        )

        // Custom footer elements
        html.footer(
          html.div(
            class: "site-footer-inner",
            {
              for (i, element) in footer-elements.enumerate() {
                html.span(class: "site-footer-item", element)
              }
            },
          ),
        )
      })
    },
  )
}
