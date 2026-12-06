#import "../config.typ": template, tufted
#import "_generated/recent-posts.typ": homepage-categories, recent-posts

#let render-post-row(post) = {
  let tags = post.at("tags", default: ())
  let tags-attr = tags.join("|")
  let tag-label = if tags.len() > 0 { tags.join(" · ") } else { "" }
  let category = post.at("category", default: "")

  html.elem(
    "div",
    attrs: (
      class: "post-row",
      "data-post-url": post.at("url"),
      "data-category": category,
      "data-tags": tags-attr,
    ),
    {
      html.div(class: "post-row-main", {
        html.a(class: "post-row-title", href: post.at("url"), post.at("title"))
        if post.at("description", default: "") != "" {
          html.div(class: "post-row-desc", post.at("description"))
        }
      })

      html.div(class: "post-row-meta", {
        if tag-label != "" {
          html.span(class: "post-row-tag", tag-label)
          html.span(class: "post-row-sep", "/")
        }
        html.span(class: "post-row-date", post.at("date_display"))
      })
    },
  )
}

#show: template.with(
  title: "Home",
  description: "Mind_Controlll 的个人博客。",
  js-scripts: ("/assets/hero-3d.js", "/assets/post-card-click.js"),
)

#let visible-count = calc.min(20, recent-posts.len())
#let visible-posts = recent-posts.slice(0, visible-count)

#html.div(class: "homepage-root", {
  // Full-viewport interactive 3D Tensor-Octahedron Hero stage (pure, zero overlay clutter)
  html.elem(
    "section",
    attrs: (class: "hero-stage-wrap", id: "hero-section"),
    {
      html.div(class: "hero-stage-sticky", {
        html.elem(
          "canvas",
          attrs: (
            id: "hero3d",
            class: "hero-3d-canvas",
            "aria-label": "Mind_Controlll 3D Tensor-Octahedron interactive graphic",
          ),
          "",
        )
      })
    },
  )

  // Below the fold: minimal Route A editorial stream
  html.div(class: "home-stream", {
    html.div(class: "home-stream-inner", {
      html.elem("section", attrs: (class: "home-title-band"), {
        html.elem("h1", attrs: (class: "home-main-title"), "Mind_Controlll的博客")
      })

      html.elem("section", attrs: (class: "home-archive-section", id: "archive-list"), {
        html.div(class: "archive-section-head", {
          html.div(class: "archive-heading-group", {
            html.elem("h2", attrs: (class: "archive-section-title"), "最近更新")
            html.elem(
              "span",
              attrs: (
                class: "archive-section-count",
                id: "posts-filter-status",
                "aria-live": "polite",
              ),
              str(visible-count) + " 篇",
            )
          })

          if homepage-categories.len() > 0 {
            html.elem(
              "div",
              attrs: (
                class: "posts-filter-tabs",
                role: "group",
                "aria-label": "按分类筛选",
              ),
              {
                html.elem(
                  "button",
                  attrs: (
                    type: "button",
                    class: "filter-tab is-active",
                    "data-filter-category": "",
                    "aria-pressed": "true",
                  ),
                  "All",
                )

                for cat in homepage-categories {
                  html.elem(
                    "button",
                    attrs: (
                      type: "button",
                      class: "filter-tab",
                      "data-filter-category": cat,
                      "aria-pressed": "false",
                    ),
                    cat,
                  )
                }
              },
            )
          }
        })

        if visible-count == 0 {
          html.div(class: "post-row-empty", "暂无文章")
        } else {
          html.div(class: "posts-list", {
            for post in visible-posts {
              render-post-row(post)
            }
            html.elem(
              "div",
              attrs: (
                class: "post-row-empty",
                id: "posts-empty-state",
                hidden: "",
              ),
              "该分类下暂无文章",
            )
          })
        }

        html.div(class: "archive-footer-row", {
          html.a(
            class: "archive-all-link",
            href: "/Blog/",
            if recent-posts.len() > visible-count {
              "查看全部归档（共 " + str(recent-posts.len()) + " 篇）→"
            } else {
              "查看全部归档 →"
            },
          )
        })
      })
    })
  })
})
