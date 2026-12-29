---
layout: post
title: "FEAScript on a Pentium 4 from 2001"
date: 2027-01-05
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, Node.js, Benchmarks, Retro]
---

What is the oldest computer that can still run FEAScript in Node.js? If this is your first time here, FEAScript is a finite element simulation library written in JavaScript.

Our best candidate was a desktop with a Pentium 4, one core and 1 GB of memory. When its processor came out, in August 2001, FEAScript was 22 years away (and I was playing Tomb Raider Chronicles, without a clue what finite elements were!). So we installed a current Linux on it, downloaded FEAScript from npm like everybody else, and ran our benchmarks.

A fair warning first. Nobody should run simulations on this computer today, and its times tell you nothing about how fast FEAScript is on the laptop you are reading this on. We did it because we wanted to know how far back FEAScript works in Node.js, and because it was fun. But an old computer is also an honest one: it shows you things that a fast one hides.

---

## The Machine

<img src="/assets/images/2026-12-28-pentium-4/maeon.jpg" width="450" alt="maeon on a wooden desk, seen from the front corner: a white and gray tower with a CD-RW drive, a floppy drive and an Intel Inside Pentium 4 badge">

Our machine is called maeon. It is a desktop built around parts from 2001, the first full year of the Pentium 4:

- **CPU:** Intel Pentium 4 at 1.9 GHz (Willamette), one core, 256 KB of L2 cache. Intel launched it on 27 August 2001, at a wholesale price of $375 [^1]
- **Memory:** 1 GB of PC133 SDRAM, on a board with the Intel 845 chipset
- **System:** antiX 26, 32-bit, with Linux 5.10
- **JavaScript:** Node.js 20.20.2 and Firefox ESR 140.13, both 32-bit

The processor is not the weak point. The memory is. STREAM, the standard test for memory bandwidth [^2], gives about 620 MB/s. At that speed, the processor needs more than a second and a half just to read its own 1 GB once.

Even for 2001, this was a slow combination. The Pentium 4 was designed for a bus of 3.2 GB/s and expensive RDRAM memory [^1], but our PC has the cheaper 845 chipset with ordinary PC133 SDRAM. In 2001, Tom's Hardware measured 659 MB/s with this pair, and 1,588 MB/s with RDRAM [^20].

This is an old problem with a good name. In 1995, W. Wulf and S. McKee warned that processors were improving much faster than memory, and that one day programs would mostly wait for it. They called it "hitting the memory wall" [^3]. A finite element solver, which moves a lot of numbers and does little with each one, is a good way to hit it.

---

## The Oldest PC That Can

So why a Pentium 4, and not something even older? Because for a normal build of today's Node.js, the first Pentium 4s are the oldest Intel processors that work.

Node.js runs JavaScript with V8, the engine of Chrome. In 2014, V8 dropped the Intel processors without SSE2 [^4], a set of instructions for double precision numbers. The first processor with SSE2 was the Pentium 4 [^5]. So a Pentium III, only a little older, cannot run a normal build of today's Node.js. Ours can, just.

And time is running out for these too. While we were looking for software for this PC, we kept finding doors that had just closed:

| When | What ended for 32-bit PCs with Linux                                           |
| ---- | ------------------------------------------------------------------------------ |
| 2016 | Chrome [^6]                                                                    |
| 2018 | The official builds of Node.js, from version 10 [^7]                           |
| 2025 | The Debian installer and kernel, from Debian 13 [^8]                           |
| 2025 | Firefox, after version 144. Only the long-term version, ESR 140, was left [^9] |
| 2026 | The unofficial builds of Node.js. Version 20 was the last one [^10]            |

So what is still open? antiX, a small distribution, is based on Debian 13, but it brings its own kernel and still offers a 32-bit version [^11]. And the unofficial builds of Node.js 20 are still there to download [^10].

It will not last. At the Open Source Summit Europe in 2025, Arnd Bergmann, who looks after the processor architectures in the Linux kernel, said that 32-bit systems are obsolete for any new product, and that the only reason to work on them is the hardware that already exists [^12]. That is us.

I like one detail here. FEAScript itself needed nothing. No special build, no compiler, no flags. The package on npm is the same file for a new laptop and for this PC. All the difficulty was in finding something to run it on.

---

## What We Ran

We used the same three benchmarks that we run on every release [^13]. Usually we compare FEAScript with Elmer and scikit-fem, but this time we ran only FEAScript:

- **2D fin:** heat conduction on structured meshes, up to 51,681 nodes
- **2D fin, Gmsh meshes:** the same fin on triangles and quadrilaterals from Gmsh, up to 89,209 nodes
- **Lid-driven cavity:** Stokes flow with Taylor–Hood elements, up to 9,409 nodes

We took versions 0.3.1 and 0.4.0 from npm, and ran each case in a fresh process. (0.4.0 is not the latest release: 0.4.3 came out on 2 December.) The times are the median of five runs, or a single run when a solve takes more than about 20 s. We stopped a run if it pushed more than 150 MB into swap, or if it took more than 10 minutes.

The whole thing took a bit more than six hours.

---

## Same Answers, Bit for Bit

The first question was not about speed. Does a 32-bit processor from 2001 get the same answer?

We took every case that 0.4.0 solved in Node.js, solved it again on a 64-bit PC, and compared the values at all the nodes. The largest difference, over all 65 cases, is zero. Not small. Zero.

### Is that a surprise?

It would have been, for many programs of that time. Their answers were not wrong, but the last digits could change from one computer or compiler to another. These processors also have an older math unit, the x87. It takes its name from the 8087, the separate math chip that you could buy for the first x86 PCs. The Pentium 4 has both the x87 and SSE2, and each program chooses which one to use. The x87 can calculate with 80 bits, but the result is stored with 64. So a number can be rounded twice, and this can change it. For example, 2.46 rounds to 2. But if you round it first to 2.5 and then again, you get 3. In the x87 the same thing happens, only in the last bit. D. Monniaux wrote a whole paper on surprises like this one, where the same program gives different results with another compiler, another option or another processor [^14].

Two things save us here:

- **The language.** The JavaScript standard (ECMA-262) says that every number is a 64-bit double, and that the basic operations follow the IEEE 754 rules [^15].
- **The processor.** SSE2 works directly with 64-bit doubles, so there is no second rounding [^14]. This is the same SSE2 that V8 asks for.

So "32-bit" is a bit misleading. It is the size of the memory addresses, not of the numbers. The numbers were 64-bit all along.

The rules of JavaScript have one exception. For functions such as `Math.sin`, the standard does not say exactly how to calculate them [^15], so two engines can give different last digits. Our cases do not need these functions, and both PCs ran the same engine, V8.

---

## How Slow?

Now the times. These are some of the larger cases with FEAScript 0.4.0 in Node.js, next to an Intel N100, a low-power processor from 2023:

| Case                                                    |  Nodes | Pentium 4 (s) | Intel N100 (s) | Peak memory on the Pentium 4 (MB) |
| ------------------------------------------------------- | -----: | ------------: | -------------: | --------------------------------: |
| Fin, linear 160×80, frontal                             | 13,041 |           7.5 |            1.1 |                                71 |
| Fin, linear 320×160, sparse LU                          | 51,681 |          41.0 |            4.7 |                               165 |
| Fin, Gmsh triangles h = 0.025, quadratic, sparse LU     | 59,885 |          92.8 |            8.9 |                               210 |
| Fin, Gmsh quadrilaterals h = 0.05, quadratic, sparse LU | 89,209 |          70.8 |            7.2 |                               246 |
| Cavity 48×48, sparse LU                                 |  9,409 |          72.3 |            8.7 |                               197 |

And this is every case that both computers solved:

![Scatter chart of how many times slower the Pentium 4 is than the Intel N100, for meshes from 231 to 89,209 nodes: most cases are between 6 and 13 times slower, with no change for sparse LU as the mesh grows, and a small rise for the frontal solver](/assets/images/2026-12-28-pentium-4/ratio.svg)

_Solve time on the Pentium 4 divided by the time on the N100, one point for each case and solver. FEAScript 0.4.0 in Node.js, on one core._

For the solves that take more than 2 s, the Pentium 4 is 6 to 13 times slower. Is this a lot? I expected more. The N100 runs at up to 3.4 GHz [^16], so the clock alone explains a factor of about 1.8. The rest, a factor of 3 to 7, is what 22 years of better cores, caches and memory give to a single thread of JavaScript. To be fair to the Pentium 4, the N100 is built to save power, not to win races. To be fair to the N100, it has three more cores that we did not use.

The size of the mesh makes no difference for the sparse LU solver: the Pentium 4 is about 9 times slower on small and on large meshes. For the frontal solver, it goes from about 8 times below 10,000 nodes to about 11 above.

(A small note: the N100 ran Node.js 18, and the Pentium 4 ran Node.js 20. The comparison is good for a feeling, not for the second digit.)

### The first solve is the slow one

One effect is much easier to see on a slow computer. A JavaScript engine does not start at full speed. It begins by running the code step by step, and it compiles to fast machine code only the parts that are used a lot [^17]. For a small mesh, the solve is over before this pays off:

| Case                                           |  Nodes | First solve (s) | Repeated solve (s) |
| ---------------------------------------------- | -----: | --------------: | -----------------: |
| Fin, linear 20×10, sparse LU                   |    231 |            1.42 |               0.39 |
| Fin, quadratic Gmsh triangles h = 0.2, frontal |  1,033 |            2.20 |               0.17 |
| Fin, linear 160×80, sparse LU                  | 13,041 |            10.6 |               10.8 |

With 1,033 nodes, the second solve is 13 times faster than the first. With 13,041 nodes, there is no difference. On a modern PC the same thing happens, but it lasts a fraction of a second, so nobody notices.

I wrote about this compiler, TurboFan, in 2025, when I asked if JavaScript is fast enough for scientific computing. The measurements I cited there show it close to C++ for tasks like matrix operations [^22]. That is still true, but there is a condition I did not mention: the code has to warm up first.

---

## Two Releases, One Old PC

The most interesting result is not between two computers. It is between two versions of FEAScript, on the same computer.

![Bar chart of solve times on the Pentium 4 with FEAScript 0.3.1 and 0.4.0: fin 80×40 frontal 10.9 s and 3.5 s, quadratic fin 20×10 frontal 12.9 s and 1.8 s, fin 320×160 sparse LU 48.0 s and 41.0 s, cavity 16×16 15.4 s and 7.4 s, cavity 24×24 39.5 s and 12.6 s](/assets/images/2026-12-28-pentium-4/releases.svg)

_Solve time in Node.js for five of the cases that both releases can solve._

We picked these five because they show what changed. The frontal solver is faster in every case that both can solve, from 2.6 to 14 times. The sparse LU solver gains the most on the cavity and on the larger Gmsh meshes, and on most small fin meshes it takes the same time as before. The Jacobi solver did not gain anything: in most cases it is about 15% slower.

Then there are the cases that only the newer one can solve. Here are three of them:

| Case                         |           0.3.1 |           0.4.0 |
| ---------------------------- | --------------: | --------------: |
| Fin, linear 160×80, frontal  |   out of memory |           7.5 s |
| Fin, linear 320×160, frontal |         not run | 69.6 s (193 MB) |
| Cavity 32×32, sparse LU      | over 10 minutes |          44.0 s |

### The front that was too wide

The first row has a nice story behind it. The frontal method was published by Bruce Irons in 1970 [^18], for computers with very little memory. The idea is to never build the whole matrix. You add the elements one by one, and as soon as a node will get no more contributions, you eliminate it and forget it. What stays in memory is only the "front", the narrow line between the part that is finished and the part that has not started.

Our solver in 0.3.1 did the elimination, but it set aside space for a front as wide as the whole problem. (Sorry about that! I only realized it later, and fixed it in 0.4.0.) For 13,041 nodes, this is a table of 13,041 by 13,041 numbers, or 1.36 GB. The PC has 1 GB in total, and a 32-bit Node.js gives up at about 700 MB. It never had a chance.

In 0.4.0, the solver first checks how wide the front will really be [^19]. For this mesh, the answer is 83. A table of 83 by 83 numbers takes 55 KB.

From 1.36 GB to 55 KB for the front, for the same problem. (The whole process, with Node.js itself, now peaks at 71 MB.) On a big computer, the old version simply worked, only slowly: the N100 needed 30 s, and nobody would have called it broken. On this PC it was the difference between a result and no result. Irons had solved this in 1970: his program also goes through the elements once before the real work, to follow which unknowns are active. We only had to follow the instructions.

### The order matters

The cavity is a different story. There, the sparse LU solver now eliminates the unknowns in a better order, chosen for the kind of matrix that a flow problem gives, and this halves the extra entries that appear during the factorization [^19]. Fewer entries mean less memory to go through, and we have seen what the memory of this PC is like.

There is still a limit. The next cavity mesh, 64×64, ran out of memory with 0.4.0 too. The N100 solves it in 22 s.

---

## What Could You Do With It?

Let us forget the comparisons for a moment, and look at it as an engineer would. The fin has an exact solution, so we can ask how much accuracy the waiting buys:

| Mesh             |  Nodes | Solve (s) | Typical error (°C) |
| ---------------- | -----: | --------: | -----------------: |
| Quadratic 10×5   |    231 |       0.3 |               0.07 |
| Quadratic 20×10  |    861 |       1.8 |               0.02 |
| Quadratic 40×20  |  3,321 |       2.9 |              0.004 |
| Quadratic 80×40  | 13,041 |       7.1 |              0.001 |
| Quadratic 160×80 | 51,681 |      51.7 |             0.0003 |

_The frontal solver of FEAScript 0.4.0. The error is the root mean square over the nodes, against the exact solution. The temperatures go up to 200 °C._

After three seconds, the typical error is a few thousandths of a degree. No thermometer in the workshop would see it. (At the worst node it is 0.2 °C, still small next to 200 °C.) For a problem like this one, the PC of 2001 is not too slow. It is fast enough, and everything after that is only for the benchmark.

This is worth remembering with a modern computer too. Choose the mesh by the accuracy you need, not by how much memory you have.

---

## And in the Browser?

FEAScript also lives in the browser, so we had to try. We ran 23 of the cases in Firefox, and here the old machine shows its age.

![Bar chart of the first solve on the Pentium 4 in Node.js and in Firefox ESR 140: fin with 3,321 nodes 3.5 s and 15.1 s, fin with 13,041 nodes and sparse LU 10.6 s and 104.2 s, the same with the frontal solver 7.5 s and 186.1 s, cavity with 1,089 nodes 7.4 s and 55.3 s, cavity with 4,225 nodes 44.0 s and 511.3 s](/assets/images/2026-12-28-pentium-4/firefox.svg)

_The first solve in a fresh process. The scale is logarithmic: each step is ten times longer._

- **The start:** a fresh Firefox needs more than 50 s before it does anything.
- **The solves:** 17 of the 23 cases finished, 3 to 25 times slower than in Node.js on the same PC. The six largest did not finish in 10 minutes.
- **The answers:** still right. In 16 of the 17 cases they are the same bits as in Node.js, and in the last one the largest difference is about 10⁻¹³ °C.

Why so slow? I do not know. It is not simply Firefox, because on the N100 the same cases take between 0.6 and 3.6 times the time of Node.js. Something in a modern browser does not get along with this processor, or with this little memory, and we did not measure which one. If you know how Firefox works on 32-bit PCs, tell me.

---

## So What Did We Learn?

**Portable really means portable.** The same file from npm runs on a processor from 2001 and on a new one, and gives the same bits. Most of the credit, however, goes to the language.

**An old PC is a good test.** On a fast computer, wasted memory is only a slower run. On a small one, it is an error message. The frontal solver of 0.3.1 gave the right answers on our modern PCs, and here it could not finish a mesh of 13,041 nodes.

**Sometimes the algorithm beats the hardware.** Going from the Pentium 4 to the N100 gives about a factor of ten. Going from 0.3.1 to 0.4.0 made the frontal solver up to 14 times faster on small meshes, and on a larger one it turned "out of memory" into seven seconds. The second one is free, and everybody gets it, also those with an old laptop.

**The software disappears before the hardware does.** The PC works as well as it did in 2001. What is running out is the software that still agrees to run on it. Here FEAScript has an advantage: it is plain JavaScript, so there is no 32-bit version of it that somebody has to build, and one day stops building. It needs only a JavaScript engine that is recent enough. As long as this PC has one, it can run FEAScript. And how recent is "recent enough"? Maybe less than you think. Keep this question for the end.

---

## Conclusions

FEAScript 0.4.0 runs on a 32-bit Pentium 4 from 2001, gives exactly the same answers as on a modern PC, and solves a problem of 50,000 nodes in under a minute. This is not a reason to buy one (unless you also want to play Tomb Raider Chronicles on a real Windows 98, with no emulation). It is a good sign that the code makes no hidden assumptions about the computer, and a reminder that the best improvements are the ones that also help the slowest machine.

When 0.5.0 is out, we will run it on the same PC. And there is one more thing to try. The hardware here was old, but the software was not. What if the software goes back too? That is the next post.

---

## Resources

Want to see all the numbers?
The results, the run logs and the two scripts we used are in the [FEAScript-benchmark repository](https://github.com/FEAScript/FEAScript-benchmark/tree/main/retro). If you have an old PC in the basement, try it, and send us your times.

Want to try FEAScript on something newer?
Visit the [tutorials](https://feascript.com/) and run a model in your browser.

Want to support the project?
Give a star on [GitHub](https://github.com/FEAScript/FEAScript-core).

---

## References

[^1]: Intel. "Intel Pentium 4 processor at 2 GHz." Press release, 27 August 2001. The price is per processor, in orders of 1,000. [Copy in the Wayback Machine](https://web.archive.org/web/20250708151503/https://www.intel.com/pressroom/archive/releases/2001/20010827comp.htm).

[^2]: J. D. McCalpin. "STREAM: Sustainable Memory Bandwidth in High Performance Computers." University of Virginia. [https://www.cs.virginia.edu/stream/](https://www.cs.virginia.edu/stream/).

[^3]: W. A. Wulf and S. A. McKee. "Hitting the memory wall: implications of the obvious." ACM SIGARCH Computer Architecture News 23(1), 20–24, 1995. [https://doi.org/10.1145/216585.216588](https://doi.org/10.1145/216585.216588).

[^4]: Y. Guo. "Discontinuation of V8 support for Intel chips without SSE2/CMOV." v8-users mailing list, 9 May 2014. [https://groups.google.com/g/v8-users/c/cIVgTxcDrNI](https://groups.google.com/g/v8-users/c/cIVgTxcDrNI).

[^5]: Wikipedia. "SSE2." [https://en.wikipedia.org/wiki/SSE2](https://en.wikipedia.org/wiki/SSE2).

[^6]: F. Rieseberg. "Discontinuing support for 32-bit Linux." Electron blog, 4 March 2019. [https://www.electronjs.org/blog/linux-32bit-support](https://www.electronjs.org/blog/linux-32bit-support). It gives March 2016 for Chrome.

[^7]: Node.js. "Building Node.js", version 20: x86 Linux is listed as "Experimental", "Downgraded as of Node.js 10". [https://github.com/nodejs/node/blob/v20.x/BUILDING.md](https://github.com/nodejs/node/blob/v20.x/BUILDING.md).

[^8]: Debian. "Release Notes for Debian 13 (trixie)", section 5.1.2, "Reduced support for i386". [https://www.debian.org/releases/trixie/release-notes/issues.en.html](https://www.debian.org/releases/trixie/release-notes/issues.en.html).

[^9]: Mozilla. "Firefox 32-bit Linux Support to End in 2026." 5 September 2025. [https://blog.mozilla.org/futurereleases/2025/09/05/firefox-32-bit-linux-support-to-end-in-2026/](https://blog.mozilla.org/futurereleases/2025/09/05/firefox-32-bit-linux-support-to-end-in-2026/). It promised security updates for ESR 140 until at least September 2026.

[^10]: Node.js. "unofficial-builds." GitHub. The recipe `linux-x86` is in the list of archived recipes, with the note "v20 was the last eligible line". [https://github.com/nodejs/unofficial-builds](https://github.com/nodejs/unofficial-builds). The builds: [https://unofficial-builds.nodejs.org/download/release/](https://unofficial-builds.nodejs.org/download/release/). Both checked on 25 December 2026.

[^11]: antiX Linux. "antiX-26 released." 21 March 2026. [https://antixlinux.com/antix-26-released/](https://antixlinux.com/antix-26-released/).

[^12]: J. Corbet. "The future of 32-bit support in the kernel." LWN.net, 1 September 2025. [https://lwn.net/Articles/1035727/](https://lwn.net/Articles/1035727/).

[^13]: FEAScript. "FEAScript-benchmark: retro machines." GitHub. [https://github.com/FEAScript/FEAScript-benchmark/tree/main/retro](https://github.com/FEAScript/FEAScript-benchmark/tree/main/retro).

[^14]: D. Monniaux. "The pitfalls of verifying floating-point computations." ACM Transactions on Programming Languages and Systems 30(3), 2008. [https://arxiv.org/abs/cs/0701192](https://arxiv.org/abs/cs/0701192).

[^15]: Ecma International. "ECMAScript Language Specification." Standard ECMA-262, the Number type and the Math object. [https://tc39.es/ecma262/](https://tc39.es/ecma262/).

[^16]: Intel. "Intel Processor N100 (6M Cache, up to 3.40 GHz)." Launched in the first quarter of 2023. [https://www.intel.com/content/www/us/en/products/sku/231803/intel-processor-n100-6m-cache-up-to-3-40-ghz.html](https://www.intel.com/content/www/us/en/products/sku/231803/intel-processor-n100-6m-cache-up-to-3-40-ghz.html).

[^17]: V8. "Launching Ignition and TurboFan." 15 May 2017. [https://v8.dev/blog/launching-ignition-and-turbofan](https://v8.dev/blog/launching-ignition-and-turbofan).

[^18]: B. M. Irons. "A frontal solution program for finite element analysis." International Journal for Numerical Methods in Engineering 2(1), 5–32, 1970. [https://doi.org/10.1002/nme.1620020104](https://doi.org/10.1002/nme.1620020104). For the method and its use on computers with little memory: Wikipedia. "Frontal solver." [https://en.wikipedia.org/wiki/Frontal_solver](https://en.wikipedia.org/wiki/Frontal_solver).

[^19]: FEAScript. "Changelog", version 0.4.0, 13 November 2026. [https://github.com/FEAScript/FEAScript-core/blob/main/CHANGELOG.md](https://github.com/FEAScript/FEAScript-core/blob/main/CHANGELOG.md).

[^22]: N. Chamakos. "JavaScript for Scientific Computations: Oxymoron or a Real Possibility?" FEAScript blog, 4 April 2025. [https://blog.feascript.com/opinion/2025/04/04/javascript-for-scientific-computations.html](/opinion/2025/04/04/javascript-for-scientific-computations.html).

[^20]: P. Schmid. "Intel Goes DDR - Do We Really Care?" Tom's Hardware, 17 December 2001. [https://www.tomshardware.com/reviews/intel-ddr,403-9.html](https://www.tomshardware.com/reviews/intel-ddr,403-9.html). They used SiSoft Sandra 2001 and we used STREAM, so the two numbers are not exactly the same test.
