---
layout: post
title: "FEAScript Flashback: Finite Elements in a Windows 98 Browser"
date: 2027-01-18
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, Internet Explorer, Windows 98, Fortran, HFEM, Retro]
mathjax: true
---

<script id="MathJax-script" async src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js"></script>

<!-- DRAFT, to publish after "FEAScript on a Pentium 4 from 2001".
     TODO: the link to that post. The runs on the real PC are a separate post: feascript-flashback-real-pc.markdown -->

What could your browser do in 2001?

It could show a page, send a form and, with some luck, open a menu when the mouse went over it. Finite elements were not on the list. But I think the question is more interesting than it looks, because the language was already there. So, could a browser of that time run a finite element solver, if somebody gave it one?

In the [last post](TODO-link) we ran FEAScript on a Pentium 4 from 2001. It worked, but we cheated a little: the hardware was old, and the software was not. This time we do the opposite. The computer is modern, and the software goes back: a browser that still ran on Windows 98, and a finite element program in Fortran from the same years.

We call it **FEAScript Flashback**.

---

## The Browser of 2001

Internet Explorer 6 came out in August 2001 [^1]. It ran on Windows 98, and at its peak, in 2004, it had about 90% of the market [^1]. For many people, it simply was the internet.

Its JavaScript followed a standard from December 1999, the third edition of ECMAScript. And that document has a good surprise for us. A number in JavaScript is a "double-precision 64-bit format IEEE 754" value [^2], the same kind of number that finite element codes use, and the same that JavaScript uses today.

So the numbers were ready. Most of the rest was not:

- **No typed arrays**, the blocks of plain numbers that solvers are built on.
- **No `Map`, no `class`, no arrow functions**, and not even `forEach`.
- **No canvas** to draw on. Apple introduced it in 2004 [^3], and Internet Explorer 6 never got it.

---

## Finite Elements Were Already on the Web

Here is what I did not expect. People did run finite elements from a web page at that time. They just did not use JavaScript. I found two ways of doing it.

![Three ways to put a solver on the web: on a server, in a Java applet and in JavaScript](/assets/images/2027-01-18-flashback/three-ways.svg)

_Where the solver runs in each case. The first two are from around 2000, and the third is what FEAScript does today._

### The solver on a server

The browser shows a form, and a big computer somewhere else does the work:

- **Net //ELLPACK (1997):** a group at Purdue University put its solver for partial differential equations on the network, with a Java applet as the interface. They had tried something simpler before, the whole graphical program over the internet, and they were honest about it: it was "not practically viable due to very slow response speeds" [^14].
- **Lund University (2000):** M. Eriksson and Å. Burman let designers run ANSYS from a standard browser. The input went to a server, and the answers came back as pictures and 3D files [^15].
- **B2BFEA.com (2001):** yes, that was a real name. E. Bianchini presented it at the NAFEMS World Congress in April 2001. You logged in to a website, sent your input file for Ansys, and it waited in a queue. The results came back "by e-mail or by download". It was still in testing at the time [^16].

Read the last one again. It has accounts, a queue, a pricing structure and somebody else's computer. Today we call this cloud simulation. In 2001 the paper called it the "application service provider (ASP) model".

### The solver in a Java applet

The second way is closer to us. The program travels to the user, and runs inside the page:

- **University of Oklahoma (2000):** K. Ranga and K. Gramoll put a 3D L-shaped beam on the web. A Java program made the mesh and computed the stresses, and a VRML plug-in showed them in 3D. The user, they wrote, "can perform the design and analysis from any computer with an Internet connection" [^4].
- **Virginia Tech (2006):** a Master's thesis built a Java applet for teaching the method, with trusses, beams, plates and plane elements [^5].

Does this sound familiar? It is almost what we say about FEAScript today. The idea was right, but it needed a plug-in, and the plug-ins went away. Chrome stopped supporting the one for Java in 2015 [^6]. JavaScript needed no plug-in, so it stayed.

![Timeline from 1997 to 2023: finite elements on the web, from Net //ELLPACK to FEAScript, and the browser, from Windows 98 to the end of Java applets in Chrome](/assets/images/2027-01-18-flashback/timeline.svg)

_The events of this post by year. It is a selection, not a full history, and HFEM is a program for the PC that we meet below. The sources are in the references [^21]._

Look at the pattern. Finite elements came to the web early, around 2000. The browser got its tools later, one by one. And did anyone solve finite elements in plain JavaScript back then? I could not find a source for it. (If you know one, tell me.)

---

## Not a Rewrite

It would have been easy to write a small solver in old JavaScript and call it FEAScript. We wanted the real one, so we started from the released lite build, version 0.4.3, and changed only what an old browser cannot read:

- **The syntax** is converted by Babel [^7], down to the JavaScript of 1999.
- **The missing functions** are added by a small file written for this. A typed array, for example, becomes a normal array filled with zeros.
- **The plot** is made of small colored boxes, hundreds of them, because that is what the browser can draw.

One bug needed special care. In the old Internet Explorer, the name of a function can leak out and replace another variable with the same name. The developer Juriy Zaytsev documented it in detail, and puts it politely: "JScript doesn't agree with specs on this one" [^8]. (JScript is Microsoft's JavaScript.) In a compressed library, where everything is called `e` or `t`, that is a real danger, so the build removes those names.

### The conversion, step by step

A build script of about 100 lines does the conversion, in four steps:

1. It takes the lite build from npm, as it was released.
2. Babel rewrites the syntax: 234 arrow functions, about 900 `const` and `let` statements, template strings and classes.
3. It puts the missing functions in front, about 380 lines of old JavaScript written for this.
4. It checks that nothing newer than the JavaScript of 1999 is left, and stops if it finds something.

The file grows from 147 KB to 324 KB. The equations, the elements and the solver are the same code, in the same order, and that is why we can ask for the same bits.

The same script works for newer versions too. We tried it with a development version of FEAScript 0.5.0. It needed one more missing function, three lines, and then it solved all four meshes, bit for bit.

---

## The Test

The problem is the cooling fin from our benchmarks: 4 m by 2 m, 200 °C at the bottom and on the right, and air at 20 °C on top. We use quadratic elements and up to 1,225 nodes.

The page then compares every temperature with the one from a modern PC. Not to a few digits, but bit for bit.

We ran the old browsers on a modern Linux PC with Wine [^9], which runs Windows programs.

### Firefox 2

First, Firefox 2.0.0.20, from December 2008 [^10]. It is the last Firefox that runs on a normal Windows 98 [^11]. It solved the largest mesh in 1.1 s, and all 1,225 temperatures were identical to the last bit.

![FEAScript Flashback in Firefox 2.0.0.20: the temperatures of the fin, identical to a modern PC at all 1,225 nodes](/assets/images/2027-01-18-flashback/firefox-2.png)

![The About window of Firefox, version 2.0.0.20](/assets/images/2027-01-18-flashback/firefox-2-about.png)

### Internet Explorer, almost

Then, Internet Explorer. This one is not made by Microsoft: it is the version that comes with Wine 11.0, and it has its own JScript. We set it to its oldest mode, where `forEach`, `Map` and typed arrays do not exist, as in Internet Explorer 6:

| Nodes | Time (s) | Identical? |
|---:|---:|---|
| 45 | 0.04 | Yes, bit for bit |
| 153 | 0.13 | Yes, bit for bit |
| 561 | 0.66 | Yes, bit for bit |
| 1,225 | 1.97 | Yes, bit for bit |

![FEAScript Flashback in the Internet Explorer of Wine, in its oldest mode: 1,225 nodes, identical to a modern PC](/assets/images/2027-01-18-flashback/internet-explorer-wine.png)

![The About window of the Internet Explorer of Wine, on Wine 11.0](/assets/images/2027-01-18-flashback/internet-explorer-wine-about.png)

So this shows that the code can run without anything modern. It does not show that the real Internet Explorer 6 runs it. A hint is not a proof.

### Why the same bits?

This was not guaranteed. As we saw in the last post, processors of that time had an old floating-point unit, the x87, which can keep 80 bits for a number while it works. Newer programs use a different unit, which works with 64. The same sum can then be rounded twice instead of once, and the last bit can change. D. Monniaux describes many such surprises in a paper with a good title, "The pitfalls of verifying floating-point computations" [^12].

We looked inside the JavaScript engine of Firefox 2. It has only the old floating-point instructions, and none of the newer ones for double precision. So the old arithmetic was already part of this test, and the bits were still the same.

---

## Meanwhile, in Fortran

In 2001 hardly anyone would have solved this in a browser. They would have used a program such as HFEM [^13], a finite element teaching code by Reijo Kouhia. The first version is from October 1998, the year of Windows 98, and the last source code from May 2002. It is still on the author's university page, together with an executable that should work, the page says, at least with Windows 98, 2000 and XP. That is exactly the PC of our last post.

### A look inside

HFEM is 28 files of Fortran 77, about 13,600 lines. It does a lot for a teaching code: heat transfer in one, two and three dimensions, solids, beams, trusses and plates, with direct and iterative solvers.

One file is older than the rest. `gps.f`, which renumbers the nodes to keep the matrix narrow, is Algorithm 582 of the ACM, published in 1982. Its comments explain that the sections of the file are "separated by single cards". Punched cards, that is.

And some of it looks very familiar. This is the middle node of the 9-node element in HFEM:

```fortran
F(9)=(1.-XX)*(1.-YY)
```

FEAScript has the same function, for an element that runs from 0 to 1 instead of from -1 to 1. The language changed, and the mathematics did not.

### The same fin, without a convection boundary

There was one problem. HFEM has no convection boundary, and it can only fix a temperature at zero. Our fin has walls at 200 °C and air at 20 °C. We did not want to change a program from 2002, so we changed the question instead.

First, we solve for how much colder than the wall the fin is, $$U = 200 - T$$. The walls are now at zero, as HFEM wants. With a conductivity of 1, the convection on top becomes

$$ \frac{\partial U}{\partial n} = -h\,U + 180\,h $$

The last term is a known amount of heat, so it goes in as a load on the nodes of the top edge. For the first term, we add one very thin row of elements on top of the fin, of thickness $$t$$, with zero on its far side. It conducts only across its thickness, with conductivity $$k_s = h\,t$$, so the heat that passes through it is

$$ \frac{k_s}{t}\,U = h\,U $$

![Left, the fin in FEAScript with convection on top. Right, the fin in HFEM with a thin row of elements and a load on top](/assets/images/2027-01-18-flashback/thin-row.svg)

_The same fin in the two programs, on the smallest mesh. The thin row is drawn much thicker than it is, and with a small gap, so that the load can be seen._

This is convection, made of solid elements. It is not an approximation that gets better with a thinner row: any thickness gives the same answer. We used 1 cm.

This is what HFEM reads for the smallest mesh, slightly shortened:

```text
 EXEC
 ANALYSIS = STATIC
 SOLVER = BAND CHOLESKY
 END
 ELEMENTS
 1
 HEAT
 12 9 1 3 3 0
 1 1 1 1 3 21 19 2 12 20 10 11
 ...
 MATER
 1 SET
 CONDX = 1.
 2 SET
 CONDX = 1.E-12
 CONDY = 0.01
 END
```

Material 1 is the fin and material 2 is the thin row. The line that starts with `1 1 1` is the first element, with its nine nodes.

### Is it really the same problem?

Before trusting the trick, we checked the files. We solved them with a separate small script, and compared the temperatures with FEAScript:

| Mesh | Nodes of the fin | Largest difference (°C) |
|---|---:|---:|
| 4×2 | 45 | 2 · 10⁻¹² |
| 8×4 | 153 | 2 · 10⁻¹² |
| 16×8 | 561 | 3 · 10⁻¹² |
| 24×12 | 1,225 | 4 · 10⁻¹² |

So the files describe the same fin, down to the rounding of the numbers. Then we gave them to HFEM itself, on our modern PC, again with Wine. We used the executable from the page as it is, more than twenty years after it was built, and it read all four files at the first try.

HFEM prints five digits, and at all 1,984 nodes of the four meshes they are the same five digits as in FEAScript. These are some of them, on the largest mesh:

| x (m) | y (m) | HFEM, 200 − T | FEAScript, 200 − T |
|---:|---:|---:|---:|
| 0.00 | 2.00 | 118.68 | 118.68170 |
| 0.00 | 1.00 | 58.409 | 58.409192 |
| 2.00 | 2.00 | 113.30 | 113.29703 |
| 2.00 | 1.00 | 52.155 | 52.154854 |
| 3.33 | 1.67 | 58.313 | 58.312769 |

Two programs with nothing in common, not the language, not the author and not the decade, give the same answer.

---

## What If? An Engineer in 2001

Now let us imagine. Everything in this section is a story: nobody had FEAScript in 2001. But the download times, the temperatures and the limits in it are real. The only thing I added is a small form on the page, for the size and the boundary conditions. The real page solves only this fin.

It is a Tuesday in November 2001. An engineer in a small office has to answer a simple question: how hot does the top of this fin get? The office has a PC with Windows 98 and a telephone line. The big finite element package is at another company, and it costs more than the car outside.

**9:00. The page opens, slowly.** At that time, 80% of the people who used the internet at home in the US were on a normal telephone line [^17]. Let us say that our small office is too. At 56 kbit/s, the best speed of such a modem, our page needs 53 seconds. If the server compresses it, 14. The program of HFEM would need 92.

![Download time over a 56 kbit/s modem: Flashback page compressed 14 s, Flashback page 53 s, HFEM program 92 s](/assets/images/2027-01-18-flashback/download.svg)

_The files as they are today, at the full speed of the modem. Real lines were slower._

**9:01. The telephone rings.** The line is needed, so the engineer disconnects. The page still works. The solver is already on the PC, and it never asks the server for anything again. With B2BFEA.com, this is where the work would stop.

**9:02. The model.** 4 m by 2 m, 200 °C on two sides, air on top. There is nothing to install and no input file to write, column by column. There is also no way to open a file from the disk, because a normal page could not read one. A bigger geometry would have to be pasted in a text box.

**9:03. Solve.** The page freezes. A script could not work in the background, so the window does not move until the answer comes. How long? On that PC, I do not know yet. As a hint, FEAScript 0.4.0 in Node.js needs 1.8 s for 861 nodes on our Pentium 4, and Node.js is much newer and faster than a browser of 2001.

**And then the limit.** Internet Explorer counted. After 5 million statements it stopped the script and asked: "Do you want to abort the script?" [^18] So we counted too. Our largest mesh needs about 2.6 million, half of the limit. At about 1,900 nodes, the question would appear.

![Statements that one solve executes, from 45 to 2,701 nodes, against the limit of 5 million of Internet Explorer](/assets/images/2027-01-18-flashback/statements.svg)

_Counted in Node.js, on the converted file. Internet Explorer may count in a different way, so take it as an estimate._

**9:05. The answer.** The picture is made of colored boxes, and the top left corner is at 81.3 °C. The engineer changes the convection coefficient, solves again, and prints the page. Then the best part: the address of the page goes in an e-mail to a colleague, who opens the same model, with the same solver, and gets the same numbers.

That last step is the one I like. In 2001 you could send a result. Sending the model together with its solver, in one line of text, was something else.

### So why did it not happen?

The language could do it, and the numbers were right. This is only my opinion, but I see three reasons:

- **JavaScript was not taken seriously.** It was the language of menus and forms. An engineer who wanted a program in a page took Java, as the papers above did, and in 2000 that was the sensible choice.
- **It was slow.** The browsers ran the code step by step. Fast engines came in 2008, when Chrome arrived with V8, which translates JavaScript to machine code [^19], and Firefox was working on its own answer, TraceMonkey [^20].
- **The models did not fit.** Up to 1,900 nodes is fine for a fin or for a lesson. It is not fine for a real part in 3D, and engineers already had good programs for that.

So a solver in the browser of 2001 would not have replaced anything. It would have been a small tool: for students, for a first estimate, for checking a number before a meeting. But this is also how many good tools start.

---

## So What Did We Learn?

Mostly we did this because it was fun. But I see three lessons.

**The numbers are the stable part.** The web is known for changing all the time. Yet the double precision numbers of 1999 are the ones we use today, and that is why a solver from 2026 can give the same bits in a browser from 2008.

**What was missing was convenience, not mathematics.** One script and 380 lines of missing functions were enough. Typed arrays and classes make a library faster and nicer to write, but the finite element method does not need them.

**An old code is a good judge.** HFEM knows nothing about FEAScript, and that is what makes its answer useful. If you have an old program that still runs, do not throw it away. Compare with it.

---

## Conclusions

The browser of 2001 had the right numbers, and engineers already had the right idea: finite elements in a web page, from any computer. Our engineer of 2001 is not real, but the solver on that page is. It took some more years for the two to meet.

But one thing is still missing. Everything here ran on a modern PC. So the next step is the real one: a Pentium 4, Windows 98 and the real Internet Explorer 6. Will it give the same bits? I do not know yet. That is the next post.

---

## Resources

Want to try the old version?
The page, the build and the input files for HFEM are in the [FEAScript-benchmark repository](https://github.com/FEAScript/FEAScript-benchmark/tree/main/retro/flashback). If you have an old PC in the basement, try it, and send us a photo. Just keep it off the internet.

Want to try the modern one?
Visit the [tutorials](https://feascript.com/) and run a model in your browser.

Want to support the project?
Give a star on [GitHub](https://github.com/FEAScript/FEAScript-core).

---

## References

[^1]: Wikipedia. "Internet Explorer 6." [https://en.wikipedia.org/wiki/Internet_Explorer_6](https://en.wikipedia.org/wiki/Internet_Explorer_6).
[^2]: Ecma International. "ECMAScript Language Specification." Standard ECMA-262, 3rd edition, December 1999, section 4.3.20. [https://ecma-international.org/wp-content/uploads/ECMA-262_3rd_edition_december_1999.pdf](https://ecma-international.org/wp-content/uploads/ECMA-262_3rd_edition_december_1999.pdf).
[^3]: Wikipedia. "Canvas element." [https://en.wikipedia.org/wiki/Canvas_element](https://en.wikipedia.org/wiki/Canvas_element).
[^4]: K. Ranga and K. Gramoll (The University of Oklahoma). "3-D Finite Element Analysis on the Internet using Java and VRML." ASEE Annual Conference, St. Louis, Missouri, June 2000, pages 5.7.1–5.7.9. © 2000 American Society for Engineering Education. [https://peer.asee.org/8149](https://peer.asee.org/8149).
[^5]: S. R. Sagi Venkata Naga. "Java Applet for Teaching Finite Element Analysis." Master's thesis, Virginia Tech, 2006. [https://vtechworks.lib.vt.edu/handle/10919/41002](https://vtechworks.lib.vt.edu/handle/10919/41002).
[^6]: Oracle. "Java and Google Chrome Browser." [https://www.java.com/en/download/faq/chrome.xml](https://www.java.com/en/download/faq/chrome.xml).
[^7]: Babel, a JavaScript compiler. [https://babeljs.io/](https://babeljs.io/).
[^8]: J. Zaytsev (kangax). "Named function expressions demystified." [https://kangax.github.io/nfe/](https://kangax.github.io/nfe/).
[^9]: Wine, which runs Windows programs on Linux. [https://www.winehq.org/](https://www.winehq.org/).
[^10]: Mozilla. "Firefox 2.0.0.20 Release Notes." 18 December 2008. [Copy in the Wayback Machine](https://web.archive.org/web/2008/http://www.mozilla.com/en-US/firefox/2.0.0.20/releasenotes/).
[^11]: Wikipedia. "Firefox version history." [https://en.wikipedia.org/wiki/Firefox_version_history](https://en.wikipedia.org/wiki/Firefox_version_history).
[^12]: D. Monniaux. "The pitfalls of verifying floating-point computations." ACM Transactions on Programming Languages and Systems 30(3), 2008. [https://arxiv.org/abs/cs/0701192](https://arxiv.org/abs/cs/0701192).
[^13]: R. Kouhia. "HFEM." Tampere University. [https://webpages.tuni.fi/rakmek/personnel/kouhia/progs/hfem](https://webpages.tuni.fi/rakmek/personnel/kouhia/progs/hfem/index.html).
[^14]: S. Markus, S. Weerawarana, E. N. Houstis and J. R. Rice. "Scientific Computing via the Web: The Net Pellpack PSE Server." IEEE Computational Science and Engineering 4(3), 43–51, 1997. The authors' copy has the title "Scientific Computing via the World Wide Web: The Net //ELLPACK PSE Server": [https://www.cs.purdue.edu/homes/enh/PSEbook/PARTIII/papersiii/markus.pdf](https://www.cs.purdue.edu/homes/enh/PSEbook/PARTIII/papersiii/markus.pdf).
[^15]: M. Eriksson and Å. Burman. "Predictive design analysis utilizing ANSYS in an internet environment." ANSYS 2000 Technical Conference, 2000. [https://lup.lub.lu.se/search/files/6081026/1024348.pdf](https://lup.lub.lu.se/search/files/6081026/1024348.pdf).
[^16]: E. Bianchini. "Finite Element Analysis Solutions on the Internet." NAFEMS World Congress, Lake Como, April 2001. [https://www.nafems.org/publications/resource_center/nwc01_104/](https://www.nafems.org/publications/resource_center/nwc01_104/).
[^17]: National Telecommunications and Information Administration. "A Nation Online: How Americans Are Expanding Their Use of the Internet." Chapter 4, February 2002; data from September 2001. [https://www.ntia.gov/sites/default/files/data/dn/html/Chapter4.htm](https://www.ntia.gov/sites/default/files/data/dn/html/Chapter4.htm).
[^18]: Microsoft. "Error message: 'A script on this page is causing Internet Explorer to run slowly'." Knowledge Base article 175500. It gives a default limit of 5,000,000 statements for Internet Explorer 4 and later. [Copy in the Wayback Machine](https://web.archive.org/web/20150306030503/http://support.microsoft.com/kb/175500). The question "Do you want to abort the script?" is quoted in J. Sanders, Microsoft blog archive. [https://learn.microsoft.com/en-us/archive/blogs/jpsanders/](https://learn.microsoft.com/en-us/archive/blogs/jpsanders/a-script-on-this-page-is-causing-internet-explorer-to-run-slowly-if-it-continues-to-run-your-computer-may-become-unresponsive).
[^19]: Wikipedia. "V8 (JavaScript engine)." [https://en.wikipedia.org/wiki/V8\_(JavaScript\_engine)](https://en.wikipedia.org/wiki/V8_%28JavaScript_engine%29).
[^20]: B. Eich. "TraceMonkey Update." September 2008. [https://brendaneich.com/2008/09/tracemonkey-update/](https://brendaneich.com/2008/09/tracemonkey-update/).
[^21]: For the events of the timeline that are not in the text: Wikipedia, "Windows 98" ([https://en.wikipedia.org/wiki/Windows_98](https://en.wikipedia.org/wiki/Windows_98)), "WebGL" ([https://en.wikipedia.org/wiki/WebGL](https://en.wikipedia.org/wiki/WebGL)) and "ECMAScript version history" ([https://en.wikipedia.org/wiki/ECMAScript_version_history](https://en.wikipedia.org/wiki/ECMAScript_version_history)).
