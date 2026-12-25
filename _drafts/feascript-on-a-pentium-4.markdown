---
layout: post
title: "FEAScript on a Pentium 4 from 2001"
date: 2026-12-28
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, Node.js, Benchmarks, Retro]
---

## A Fair Warning First

This post is about a computer from 2001. Nobody should run simulations on it today, and its times tell you nothing about how fast FEAScript is on the laptop you are reading this on. We ran it because we wanted to know how far back FEAScript works, and because it was fun.

---

## The Machine

<img src="/assets/images/2026-12-28-pentium-4/maeon.jpg" width="300" alt="The front of maeon: a white and grey tower with a CD-RW drive, a floppy drive and an Intel Inside Pentium 4 badge">

Our machine is called maeon. It is a desktop built around parts from 2001, the first full year of the Pentium 4:

- **CPU:** Intel Pentium 4 at 1.9 GHz (Willamette), one core, 256 KB of L2 cache
- **Memory:** 1 GB of PC133 SDRAM on an Intel 845 board, about 560 MB/s measured with STREAM
- **System:** antiX 26, a Debian-based Linux that still ships a 32-bit (i686) build
- **JavaScript:** Node.js 20 from the unofficial 32-bit x86 builds [^1], and Firefox ESR 140

The memory is the weak point. A current laptop moves data from RAM tens of times faster, and a finite element solve spends much of its time moving data.

---

## What We Ran

The same three benchmarks we run on every release [^2]. Usually we compare FEAScript with Elmer and scikit-fem, but this time we ran only FEAScript:

- **2D fin:** heat conduction on structured meshes, up to 51,681 nodes
- **2D fin, Gmsh meshes:** the same fin on triangle and quadrilateral meshes from Gmsh, up to 89,209 nodes
- **Lid-driven cavity:** Stokes flow with Taylor–Hood elements, up to 9,409 nodes

We used the released packages from npm, 0.3.1 and 0.4.0, each case in a fresh process. The times are the median of five runs, or a single run when a solve takes more than about 20 s. A run was stopped if it pushed more than 150 MB into swap or took more than 10 minutes.

---

## Same Answers, Bit for Bit

The first thing we checked: does a 32-bit CPU from 2001 get the same answer? We took every case that 0.4.0 solved in Node.js, solved it again on a 64-bit PC and compared the nodal values. The largest difference, over all 65 cases, is zero. JavaScript numbers are IEEE 754 doubles everywhere, and the Pentium 4 has SSE2, so Node.js does the same arithmetic in the same order on both.

---

## How Slow?

Here are some of the larger cases with FEAScript 0.4.0 in Node.js, next to an Intel N100, a low-power CPU from 2023:

| Case | Nodes | Pentium 4 (s) | Intel N100 (s) | Peak memory on the Pentium 4 (MB) |
|---|---:|---:|---:|---:|
| Fin, linear 160×80, frontal | 13,041 | 7.5 | 1.1 | 71 |
| Fin, linear 320×160, sparse LU | 51,681 | 41.0 | 4.7 | 165 |
| Fin, Gmsh triangles h = 0.025, quadratic, sparse LU | 59,885 | 92.8 | 8.9 | 210 |
| Cavity 48×48, sparse LU | 9,409 | 72.3 | 8.7 | 197 |

For solves that take more than 2 s, the Pentium 4 is 6 to 13 times slower than the N100. That is less than we expected from 22 years of hardware, and it says as much about the N100, which is built to save power, as about the Pentium 4.

---

## Where 0.4.0 Makes the Difference

The more interesting result is the comparison between the two releases on the same old machine:

| Case | 0.3.1 | 0.4.0 |
|---|---:|---:|
| Fin, linear 160×80, frontal | out of memory | 7.5 s |
| Fin, linear 320×160, frontal | not run | 69.6 s (193 MB) |
| Fin, linear 320×160, sparse LU | 48.0 s | 41.0 s |
| Cavity 32×32, sparse LU | over 10 minutes | 44.0 s |

With 0.3.1, the frontal solver runs out of memory on the 13,041-node fin: a 32-bit Node.js process has a much smaller heap than a 64-bit one. With 0.4.0 the same solver handles four times that mesh. The cavity went from more than 10 minutes to 44 s. On a fast machine these changes show up as shorter times; on a machine with little memory they decide whether a problem can be solved at all.

---

## And in the Browser?

FEAScript runs in the browser too, so we ran 23 of the cases in Firefox ESR 140. It works, but here the old machine shows its age. Each fresh browser takes about 50 s to start, and 17 of the 23 cases finished: the six largest did not make it in 10 minutes. The solves that finished were 3 to 25 times slower than in Node.js on the same machine. On the N100, the same cases take between 0.6 and 3.6 times the time of Node.js. A modern browser expects more memory than this machine has.

---

## Conclusions

FEAScript 0.4.0 runs on a 32-bit Pentium 4 from 2001, gives exactly the same answers as on a current PC, and solves a 50,000-node problem in under a minute. That is not a reason to use such a machine. It is a good check that the code makes no hidden assumptions about the hardware, and that the improvements of recent releases count most where memory is short.

All the numbers, the run logs and the two scripts we used are in the FEAScript-benchmark repository [^2]. When 0.5.0 is out, we will run it on the same machine.

---

[^1]: Node.js unofficial builds, linux-x86: [unofficial-builds.nodejs.org](https://unofficial-builds.nodejs.org/download/release/)
[^2]: FEAScript-benchmark, the retro machine: [github.com/FEAScript/FEAScript-benchmark/tree/main/retro](https://github.com/FEAScript/FEAScript-benchmark/tree/main/retro)
