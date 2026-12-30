---
layout: post
title: "Just Open the Page: FEAScript on a PlayStation 3"
date: 2027-04-12
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, PlayStation 3, Web Browser, Retro]
---

<!-- DRAFT, NOT READY. There is no result from a PlayStation 3 yet: do not publish before the run, and do not fill in a TODO without a measurement.
     The date is a placeholder, after the PlayStation 2 post. -->

For the last three consoles, we had to bring everything with us: a JavaScript engine, a screen, a clock, even multiplication. The PlayStation 3 has a web browser. This time, we only open a page.

TODO: one sentence with the result.

---

## A Supercomputer with an Old Browser

The PlayStation 3 has a famous processor, the Cell, at 3.2 GHz [^1]. In 2010, the US Air Force connected 1,760 processors of this kind into a supercomputer [^2].

Its browser is less famous. It calls itself WebKit 531 [^3], an engine from around 2009. My console is a "Super Slim", a model of 2012 [^1], and since then the web has moved on.

One missing part matters a lot to us. The browser is said to have no typed arrays [^4], the compact lists of numbers that every scientific program in JavaScript uses today. TODO: check this on the console.

---

## An Old Friend Helps

We have been here before. For the [Flashback post](TODO-link), we converted FEAScript for browsers as old as Internet Explorer 6. That version brings its own replacement for typed arrays, and for everything else that was missing in 2001.

So there was nothing to port. The page has the same two tests as the PSP and the PlayStation 2: the plate, and the gamepad that the console meshes by itself.

Before the console, we tried the page in a new browser, after removing typed arrays and other new parts of JavaScript from it. All six plates passed, and the gamepad went from 20.93 to 34.00 °C, as on the other consoles. That tells us that the program does not need them. It tells us nothing about the PlayStation 3.

---

## The Results

TODO: a photo of the TV.

| Nodes | PlayStation 3, its browser | PlayStation 2, Duktape (emulator) | PSP, Duktape (real console) |
|---:|---:|---:|---:|
| 25 | TODO | 0.36 s | 0.54 s |
| 121 | TODO | 2.34 s | 3.46 s |
| 289 | TODO | 7.34 s | 11.1 s |
| 441 | TODO | 13.4 s | 20.7 s |
| 961 | TODO | 43.7 s | 68.5 s |
| 1681 | TODO | 107 s | 171 s |
| Gamepad, mesh | TODO | 17.5 s | 26.8 s |
| Gamepad, solution | TODO | 57.9 s | 91.3 s |

_This is not a fair race: the PlayStation 3 uses another JavaScript engine, and the times of the PlayStation 2 are from an emulator._

TODO: did it finish, did it run out of memory, did the browser complain about a slow script?

---

## So What Did We Learn?

TODO, after the run. Possible points, if the results support them:

- The web is the easiest way to bring a program to a machine: no cartridge, no card, no installation.
- Code written for the oldest browser also runs in the ones that everybody forgot.

---

## Resources

Do you have a PlayStation 3? You can try it too.
The page and the instructions are in the [FEAScript-retro repository](https://github.com/FEAScript/FEAScript-retro/tree/main/consoles/ps3).

Want to try FEAScript on something newer?
Visit the [tutorials](https://feascript.com/) and run a model in your browser.

Want to support the project?
Give a star on [GitHub](https://github.com/FEAScript/FEAScript-core).

_FEAScript is not affiliated with Sony. PlayStation is a trademark of its owner._

---

## References

[^1]: Wikipedia. "PlayStation 3." [https://en.wikipedia.org/wiki/PlayStation_3](https://en.wikipedia.org/wiki/PlayStation_3).
[^2]: Wikipedia. "PlayStation 3 cluster." [https://en.wikipedia.org/wiki/PlayStation_3_cluster](https://en.wikipedia.org/wiki/PlayStation_3_cluster).
[^3]: useragents.io. The user agent of a PlayStation 3 with system software 4.60. [Link](https://useragents.io/uas/mozilla-5-0-playstation-3-4-60-applewebkit-531-22-8-khtml-like-gecko_82bb9ffecca3b7d19774a13fdc3aad4d).
[^4]: PSX-Place. "The Power Supply (Vol. 04)", an interview with esc0rtd3w. [Link](https://www.psx-place.com/threads/the-power-supply-vol-04-our-guest-today-ps3-xploit-developer-esc0rtd3w.28157/).
