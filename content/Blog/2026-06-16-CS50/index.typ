#import "../../index.typ": template, tufted
#show: template.with(
  title: "Harvard CS50X 公开课",
  description: "哈佛计算机科学通识课总览与每周笔记目录。",
  date: datetime(year: 2026, month: 6, day: 16),
  category: "CS Courses",
  tags: ("CS50x",),
)

== 介绍
这是哈佛大学面向全校的计算机通识课，所以不需要任何的计算机基础。这门课并没有局限于某一两门语言，而是帮助所有观众塑造起对整个计算机科学大厦的一个全景

在课程内容上，Week1-Week5 都是围绕 C 语言去讲解一些计算机基础概念，Week6 接触 Python，之后就很快的切换到 SQL（数据库），HTML+CSS+JS（前端，可以理解为制作网页），Flask（后端，可以理解为跟服务器打交道），用 3 周时间迅速从前端到后端过一遍。(PS: 这是笔者第一个认真学习的公开课，正文内容将完全采用全英文写作来提高能力)

== 目录

- #link("/Blog/2026-06-16-CS50/Week0_Scratch/")[Week0_Scratch]
- #link("/Blog/2026-06-16-CS50/Week1_C/")[Week1_C]
- #link("/Blog/2026-06-16-CS50/Week2_Arrays/")[Week2_Arrays]
- #link("/Blog/2026-06-16-CS50/Week3_Algorithms/")[Week3_Algorithms]
- #link("/Blog/2026-06-16-CS50/Week4_Memory/")[Week4_Memory]
- #link("/Blog/2026-06-16-CS50/Week5_Data_Structures/")[Week5_Data_Structures]