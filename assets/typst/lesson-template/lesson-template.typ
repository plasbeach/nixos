// ============================================================
//  HEIA-FR / HES-SO — Lecture Notes Template
//  Purple-themed template for course notes
//
//  USAGE
//  -----
//  #import "lesson-template.typ": *
//
//  #show: lesson.with(
//    title:      "Systèmes numériques",
//    subtitle:   "Bascules, registres et compteurs",  // optional
//    course:     "TE3 — VHDL",                        // optional
//    professor:  "Prof. J. Dupont",                   // optional
//    semester:   "Automne 2026",                      // optional
//    date:       datetime(year: 2026, month: 9, day: 15),
//  )
//
//  = Introduction
//  Body content starts here, using normal Typst markup.
//
//  AVAILABLE BLOCKS
//  -----------------
//  #definition(title: "...")[...]   purple, numbered "Définition N"
//  #theorem(title: "...")[...]      dark purple, numbered "Théorème N"
//  #property(title: "...")[...]     purple, numbered "Propriété N"
//  #example(title: "...")[...]      light purple, numbered "Exemple N"
//  #remark[...]                     light purple, "Remarque"
//  #important[...]                  magenta, "Important"
//  #warning[...]                    red, "Attention"
//  #callout(title: ..., color: ..., tint: ...)[...]  build a custom box
//  #hl[...]                         purple text highlighter
//
//  FILES NEEDED IN THE SAME FOLDER
//  --------------------------------
//  lesson-template.typ, logo-heiafr.svg, logo-hesso.svg
//
//  CUSTOMIZING
//  -----------
//  - Colors: edit the c-purple-* variables below.
//  - Fonts: edit font-sans / font-serif / font-mono below. Defaults use
//    fonts embedded in Typst or very commonly available on Linux
//    (DejaVu / Liberation); swap in "Inter", "Archivo" etc. if installed.
//  - Metadata labels ("Cours", "Enseignant·e"...) are in French — edit
//    the `meta` block inside lesson() to translate or reorder them.
// ============================================================

// ---------------- Palette ----------------
#let c-purple-900 = rgb("#3b0764")
#let c-purple-800 = rgb("#4c1d95")
#let c-purple-700 = rgb("#6d28d9")
#let c-purple-600 = rgb("#7c3aed")
#let c-purple-400 = rgb("#a78bfa")
#let c-purple-200 = rgb("#ddd6fe")
#let c-purple-100 = rgb("#ede9fe")
#let c-purple-50  = rgb("#f5f3ff")
#let c-ink        = rgb("#211a2e")
#let c-ink-light  = rgb("#5b5468")
#let c-paper-line = rgb("#e4defa")

// ---------------- Fonts ----------------
#let font-sans  = ("DejaVu Sans", "Liberation Sans", "Arial")
#let font-serif = ("Libertinus Serif", "New Computer Modern")
#let font-mono  = ("DejaVu Sans Mono", "Liberation Mono")

// ---------------- Logos ----------------
#let logo-heiafr = "logo-heiafr.svg"
#let logo-hesso  = "logo-hesso.svg"

// ---------------- Main template ----------------
#let lesson(
  title: "Titre du cours",
  subtitle: none,
  course: none,
  professor: none,
  author: "Arnaud Nager",
  semester: none,
  date: datetime.today(),
  lang: "fr",
  body,
) = {
  set document(title: title, author: if author != none { author })
  set text(font: font-serif, size: 10.5pt, lang: lang, fill: c-ink)

  // ---- running header (pages 2+) / footer (all pages) ----
  set page(
    paper: "a4",
    margin: (top: 2.6cm, bottom: 2.4cm, x: 2.2cm),
    header: context {
      let p = counter(page).get().first()
      if p > 1 {
        set text(font: font-sans, size: 8pt, fill: c-ink-light)
        grid(
          columns: (1fr, auto),
          align(horizon)[
            #if course != none [#text(fill: c-purple-700, weight: "bold")[#course] #text(fill: c-purple-200)[—] ]#title
          ],
          align(horizon + right)[
            #if author != none [#author#text(fill: c-purple-200)[ · ]]#text(fill: c-purple-600, weight: "bold", tracking: 1pt)[HEIA-FR]
          ]
        )
        v(-6pt)
        line(length: 100%, stroke: 0.5pt + c-paper-line)
      }
    },
    footer: context {
      let p = counter(page).get().first()
      if p > 1 {
        line(length: 100%, stroke: 0.5pt + c-paper-line)
        v(5pt)
        set text(font: font-sans, size: 8pt, fill: c-ink-light)
        grid(
          columns: (1fr, auto, 1fr),
          align(horizon + left)[HES-SO — HEIA-FR],
          align(horizon + center)[
            #text(fill: c-purple-600, weight: "bold")[#counter(page).display("1 / 1", both: true)]
          ],
          align(horizon + right)[#date.display("[day].[month].[year]")]
        )
      }
    },
  )

  // ---- full-page title page ----
  {
    set align(center)

    image(logo-heiafr, width: 100%)

    v(1fr)

    block(width: 100%, fill: c-purple-700, inset: (x: 24pt, y: 32pt), radius: 6pt)[
      #text(font: font-sans, size: 32pt, weight: "bold", fill: white)[#title]
      #if subtitle != none [
        #v(0.6cm)
        #text(font: font-sans, size: 19pt, weight: "regular", fill: c-purple-100)[#subtitle]
      ]
    ]

    v(0.9cm)
    line(length: 55%, stroke: 1.2pt + c-purple-400)
    v(0.9cm)

    {
      let meta = ()
      if course != none { meta.push([#text(weight: "bold", fill: c-purple-800)[Cours]\ #course]) }
      if professor != none { meta.push([#text(weight: "bold", fill: c-purple-800)[Enseignant·e]\ #professor]) }
      if semester != none { meta.push([#text(weight: "bold", fill: c-purple-800)[Semestre]\ #semester]) }
      set text(font: font-sans, size: 10.5pt, fill: c-ink-light)
      if meta.len() > 0 {
        grid(
          columns: (1fr,) * meta.len(),
          column-gutter: 18pt,
          align: center + horizon,
          ..meta
        )
      }
    }

    v(1fr)
    image(logo-hesso, width: 6.5cm)
    v(1fr)

    line(length: 100%, stroke: 0.5pt + c-paper-line)
    v(0.35cm)
    {
      set text(font: font-sans, size: 9.5pt, fill: c-ink-light)
      grid(
        columns: (1fr, 1fr, 1fr),
        align: horizon,
        align(left)[
          #if author != none [#text(weight: "bold", fill: c-purple-800)[Auteur·e]\ #author]
        ],
        align(center)[
          #text(weight: "bold", fill: c-purple-600, tracking: 1pt)[HES-SO — HEIA-FR]
        ],
        align(right)[
          #text(weight: "bold", fill: c-purple-800)[Date]\ #date.display("[day].[month].[year]")
        ],
      )
    }

    pagebreak()
  }

  // ---- headings ----
  set heading(numbering: "1.1")

  show heading.where(level: 1): it => {
    v(1.3em, weak: true)
    block(width: 100%, fill: c-purple-700, inset: (x: 10pt, y: 7pt), radius: 3pt, below: 0.6em)[
      #text(font: font-sans, size: 14.5pt, weight: "bold", fill: white)[
        #if it.numbering != none [#counter(heading).display() #h(7pt)]
        #it.body
      ]
    ]
  }

  show heading.where(level: 2): it => {
    v(1.1em, weak: true)
    block(below: 0.5em)[
      #text(font: font-sans, size: 12pt, weight: "bold", fill: c-purple-700)[
        #if it.numbering != none [#counter(heading).display() #h(6pt)]
        #it.body
      ]
      #v(-0.35em)
      #line(length: 100%, stroke: 0.6pt + c-purple-200)
    ]
  }

  show heading.where(level: 3): it => {
    v(0.9em, weak: true)
    text(font: font-sans, size: 10.5pt, weight: "bold", fill: c-purple-900)[
      #if it.numbering != none [#counter(heading).display() #h(6pt)]
      #it.body
    ]
  }

  show heading.where(level: 4): it => {
    v(0.7em, weak: true)
    text(font: font-sans, size: 10pt, weight: "bold", style: "italic", fill: c-ink)[#it.body]
  }

  // ---- lists ----
  set list(marker: ([#text(fill: c-purple-600)[▪]], [#text(fill: c-purple-400)[–]]), indent: 6pt, body-indent: 6pt)
  set enum(indent: 6pt, body-indent: 6pt, numbering: n => text(fill: c-purple-700, weight: "bold")[#n.])

  // ---- links ----
  show link: it => text(fill: c-purple-700, it)
  show link: underline

  // ---- strong / emphasis tuning ----
  show strong: set text(fill: c-purple-900)

  // ---- code blocks ----
  show raw.where(block: true): it => block(
    width: 100%,
    fill: c-purple-50,
    stroke: (left: 2.5pt + c-purple-600),
    inset: (x: 10pt, y: 8pt),
    radius: (top-right: 3pt, bottom-right: 3pt),
    breakable: true,
  )[#set text(font: font-mono, size: 8.8pt); #it]

  show raw.where(block: false): it => box(
    fill: c-purple-100,
    inset: (x: 3pt, y: 0pt),
    outset: (y: 2.5pt),
    radius: 2pt,
  )[#set text(font: font-mono, size: 0.92em, fill: c-purple-900); #it]

  // ---- tables ----
  set table(
    stroke: 0.5pt + c-purple-200,
    inset: 6pt,
  )
  show table.cell.where(y: 0): set text(fill: white, weight: "bold", font: font-sans, size: 9pt)
  show table.cell.where(y: 0): set align(horizon)
  show table: it => {
    show table.cell.where(y: 0): set block(fill: c-purple-700)
    it
  }

  // ---- outline (table of contents) ----
  show outline.entry.where(level: 1): it => {
    v(0.6em, weak: true)
    strong(text(fill: c-purple-800, it))
  }

  body
}

// ============================================================
//  Callout boxes
// ============================================================

#let callout(title: none, color: c-purple-600, tint: c-purple-50, body) = block(
  width: 100%,
  fill: tint,
  stroke: (left: 2.5pt + color),
  inset: (x: 10pt, y: 8pt),
  radius: (top-right: 3pt, bottom-right: 3pt),
  above: 0.9em,
  below: 0.9em,
  breakable: true,
)[
  #if title != none [
    #text(font: font-sans, weight: "bold", size: 9.5pt, fill: color)[#title]
    #v(0.25em)
  ]
  #body
]

#let counter-def = counter("heia-definition")
#let counter-thm = counter("heia-theorem")
#let counter-ex  = counter("heia-example")
#let counter-prop = counter("heia-property")

#let definition(title: none, body) = {
  counter-def.step()
  let label = context [Définition #counter-def.display()]
  callout(
    title: context [#label#if title != none [ — #title]],
    color: c-purple-700,
    tint: c-purple-50,
    body,
  )
}

#let theorem(title: none, body) = {
  counter-thm.step()
  let label = context [Théorème #counter-thm.display()]
  callout(
    title: context [#label#if title != none [ — #title]],
    color: c-purple-900,
    tint: c-purple-100,
    body,
  )
}

#let property(title: none, body) = {
  counter-prop.step()
  let label = context [Propriété #counter-prop.display()]
  callout(
    title: context [#label#if title != none [ — #title]],
    color: c-purple-800,
    tint: c-purple-50,
    body,
  )
}

#let example(title: none, body) = {
  counter-ex.step()
  let label = context [Exemple #counter-ex.display()]
  callout(
    title: context [#label#if title != none [ — #title]],
    color: c-purple-400,
    tint: white,
    body,
  )
}

#let remark(title: "Remarque", body) = callout(
  title: title,
  color: c-purple-400,
  tint: c-purple-50,
  body,
)

#let important(title: "Important", body) = callout(
  title: title,
  color: rgb("#c026d3"),
  tint: rgb("#fdf4ff"),
  body,
)

#let warning(title: "Attention", body) = callout(
  title: title,
  color: rgb("#e11d48"),
  tint: rgb("#fff1f2"),
  body,
)

// ---------------- Inline highlight ----------------
#let hl(body) = highlight(fill: c-purple-200, body)
