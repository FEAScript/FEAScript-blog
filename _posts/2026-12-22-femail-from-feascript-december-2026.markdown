---
layout: post
title: "FEMail from FEAScript (J̶u̶l̶y̶ December 2026)"
date: 2026-12-22
categories: [News]
tags: [FEAScript, Tri's Lab, kidvo, OpenCAD, Contributors, Newsletter]
mathjax: false
---

_Yes, the mail said July in its subject. It was December. This is the second issue of the FEAScript mailing list. [Subscribe at the end of this post](#maillist) to get future updates directly in your inbox._

---

Hi **FEAScript-ers**!

It has been five months since the first FEMail. In my defense, I was busy, and a lot happened. So this one is a bit longer: grab a coffee!

**Two releases (and a small one)**

In October came FEAScript [0.3](https://github.com/FEAScript/FEAScript-core/releases/tag/0.3.0): triangular elements, sparse assembly, many new tests, and a solver for Euler-Bernoulli beams, written by Felipe Ferrari de Oliveira. In November came [0.4](https://github.com/FEAScript/FEAScript-core/releases/tag/0.4.0), the biggest release so far. A model now reads like the problem you have in mind: a boundary has a name, such as "bottom", and a condition says what it is, such as a temperature of 200 degrees, instead of number codes. You give the geometry as a shape, a rectangle or a polygon with holes, and FEAScript meshes it with its own triangle mesh generator, right in the browser, with nothing to install. Finally, in December, a [lite build](https://github.com/FEAScript/FEAScript-core/releases/tag/0.4.2): the same API in 144 KB, with no dependencies. It runs inside a game. Yes, a game: more below.

**Tri's Lab by FEAScript**

In November we opened Tri's Lab ([lab.feascript.com](https://lab.feascript.com/)). It is a place where finite elements are for fun: real simulations, as games. There are two so far, Critical Mesh and FEM Blocks. You will also meet Tri, the triangle robot of FEAScript. Until early January he is dressed as Santa (Santri?). Try it, and tell me what you think!

**FEAScript on other people's pages**

This is the news I like the most. For the first time, FEAScript runs on pages that we did not build:

- **OpenCAD x FEAScript**: Hassaan Maqsood's CAD kernel sends a part to FEAScript and shows the temperatures, CAD and FEM in [one browser page](https://hassaanmaqsood.github.io/opencad/feascript-demo.html).
- **Heat Scan Maze on kidvo**: Alpár Kacsó makes free games that teach children when to trust an AI. In this one, a finite element heat scan finds the way through a maze, and the AI only guesses. The lite build was made for it. [Play Heat Scan Maze on kidvo](https://kidvo.eu/#heat-scan-maze) (a short gameplay clip is below).

![Heat Scan Maze on kidvo: a finite element heat scan finds the way through the maze](/assets/images/2026-12-22-femail/heat-scan-maze.gif)

**New contributors**

In early December I opened a batch of "good first issues", and new people came. Since July, these people had code merged into the core: [Felipe Ferrari de Oliveira](https://github.com/ferrari212), [Edoardo R](https://github.com/Ed6003), [Omar Elshamy](https://github.com/omarelshamy25x), [Manit Roy](https://github.com/manit2004) (who moved our WebGPU solver to his wgblas library), [pranjalthebhatia](https://github.com/pranjalbhatia710), [Muhammad Haris](https://github.com/headlessNode), [Enea Cortese](https://github.com/breachato), [Kiran Sinha](https://github.com/KiranSinha872), [Sahith](https://github.com/chandrasahith) (a new reader for older Gmsh files), [Mehmet Ali Kaner](https://github.com/mehmetalikaner), [Unity2003](https://github.com/Unity2003) and [Victor Hugo Oliveira](https://github.com/victorhobdev). Thank you all. Most of this work goes into 0.5.0, together with the new iterative solvers (PCG with three preconditioners), multi-block meshes and physical units.

**FEAScript Studio**

The [Studio](https://feascript.com/studio.html) got a new design in November: a project canvas where you connect blocks, and an analysis editor for each simulation. It is not public yet, and I prefer to show it when it is ready rather than early. You will read it here first.

**FEAScript and AI**

The documentation now has an [llms.txt](https://docs.feascript.com/llms.txt) file, so AI assistants can learn the FEAScript API, and an MCP server (feascript-mcp) is on the way, so assistants can set up and solve models directly. Which made me wonder: which languages wrote finite element software over the years, and what changes now that AI agents write code? I wrote it up in a new blog post, "[From Fortran to Prompts: The Languages Behind FEM Software](/opinion/2026/12/21/from-fortran-to-prompts.html)".

PS 1: Remember the ceramic tile from the [last FEMail](/news/2026/07/07/femail-from-feascript-july-2026.html)? I think the good luck charm works!

PS 2: If you want to help, the [good first issues](https://github.com/FEAScript/FEAScript-core/issues?q=is%3Aopen+label%3A%22good+first+issue%22) are a nice place to start. And if you just want to say hi, reply to this mail, or join us on [Discord](https://discord.gg/3DVjNcuW4f).

Happy holidays and all the best,
Nikos
