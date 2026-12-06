#import "tufted-lib/tufted.typ" as tufted

#let template = tufted.tufted-web.with(
  header-links: (
    "/": "Home",
    "/Blog/": "Blog",
    "/Entry/": "Entry",
    "/CV/": "CV",
  ),

  website-title: "Mind_Controlll的博客",
  author: "Mind_Controlll",
  description: "Mind_Controlll 的个人博客。",
  website-url: "https://mind-controlll.github.io",
  lang: "zh",
  image-path: "/assets/images/og-image.png",
  feed-dir: ("/Blog/",),

  header-elements: (
    [Mind_Controlll],
  ),
  footer-elements: (
    [© 2026 Mind_Controlll · #link("/feed.xml")[RSS]],
    [Powered by #link("https://github.com/Yousa-Mirage/Tufted-Blog-Template")[Tufted-Blog-Template]],
  ),
)
