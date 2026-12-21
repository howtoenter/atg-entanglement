
#let ink = rgb("#172932")
#let teal = rgb("#00655e")
#let soft = rgb("#eef5f3")
#let gray = rgb("#53636e")
#let accent = rgb("#9f4928")
#let label(body) = text(size: 8.4pt, weight: "bold", fill: teal, tracking: .55pt, body)
#let frame(body) = block(width: 100%, fill: soft, stroke: (left: 1.55pt + teal), inset: (x: 11pt, y: 9pt), radius: 1pt, body)
#let result(name, body) = block(width:100%, breakable:true, inset: (bottom: 1pt))[
  #text(weight: "bold", fill: teal)[#name.] #body
]
#let proof(body) = [#emph[Proof.] #body #box[$square.stroked$]]
#let paper(short, title, body, version: "1.0") = {
  set document(title: title, date: datetime(year: 2026, month: 12, day: 21))
  set page(paper: "a4",
    margin: (x: 28mm, top: 24mm, bottom: 24mm),
    header: context {
      if counter(page).get().first() > 1 [
        #set text(size:8.5pt,fill:gray)
        #short #h(1fr) #smallcaps[Research note]
        #v(-3pt)
        #line(length: 100%,stroke: .4pt + gray.lighten(50%))
      ]
    },
    footer: context [
      #set text(size: 8.5pt, fill: gray)
      #line(length: 100%,stroke: .4pt + gray.lighten(50%))
      #v(-4pt)
      21 December 2026   #h(.6em) · #h(.6em) Version #version
      #h(1fr)
      #text(fill: ink, weight: "semibold", counter(page).display("1")) / #counter(page).final().first()
    ])
  set text(font: "Libertinus Serif", size: 12.1pt, fill: ink, lang: "en")
  set par(justify: true, leading: .64em, spacing: .84em)
  set heading(numbering: "1.1")
  show heading.where(level: 1): it => block(above: 14pt, below: 8pt, sticky: true)[
    #set text(size: 16pt, weight: "bold")
    #text(fill: teal)[#counter(heading).display("1")]#h(.55em)#it.body
  ]
  show heading.where(level: 2): it => block(above: 10pt, below: 5pt, sticky:true)[
    #set text(size: 13.25pt, weight: "bold")
    #counter(heading).display("1.1")#h(.55em)#it.body
  ]
  show math.equation.where(block:true): set math.equation(numbering: "(1)")
  show math.equation.where(block:true): set block(above: 9.0pt, below: 9.0pt, breakable: false)
  show link: set text(fill: teal)
  set list(indent: 1em, body-indent: .45em)
  set enum(indent: .35em, body-indent: .45em)
  set table(inset: (x:6pt, y:5pt), stroke: (y:.42pt + gray.lighten(65%)))
  body
}
#let front(title, subtitle, body) = {
  label[QUANTUM INFORMATION  /  TENSOR GEOMETRY]
  v(10pt)
  set par(justify:false)
  block(width:100%, text(size: 23.5pt, weight: "bold", title))
  v(1pt)
  text(size: 12.6pt, fill: teal, subtitle)
  v(8pt)
  text(size: 9.5pt, fill: gray)[AI-generated manuscript #h(.45em) · #h(.45em) Open for review #h(.45em) · #h(.45em) 21 December 2026]
  v(9pt)
  block(width:100%, above:5pt, below:10pt, inset:(y:10pt),
    stroke:(top:.6pt+teal,bottom:.6pt+teal))[
    #set par(justify: true, leading:.53em)
    #set text(size:10.7pt)
    #text(weight: "bold",fill:teal)[Abstract.] #body
  ]
}
#let fid = $cal(F)$
#let price = $cal(P)$
#let ZZ = $bb(Z)$
#let RR = $bb(R)$
#let CC = $bb(C)$
#let gauss = $cal(G)$
#let id = math.op("id")
#let supp = math.op("supp")
#let rank = math.op("rank")
#let diam = math.op("diam")
#let EE = $bb(E)$
#let tr = math.op("tr")
#let cost = math.op("cost")
#let pr = math.op("Pr")
#let htwo = math.op("h")
