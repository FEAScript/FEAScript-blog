---
layout: post
title: "Do the Math: FEAScript on an Atari Jaguar"
date: 2027-03-01
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, Atari Jaguar, Motorola 68000, Emulation, Retro]
---

<!-- DRAFT. The date is a placeholder, after "FEAScript Flashback, part 2".
     TODO: the links to the earlier posts; a photo of the console; publish FEAScript-retro before this post, because it is linked.
     The real console is a separate step: every result here is from an emulator, and the text says so. -->

Can a game console from 1993 run a finite element solver written in JavaScript?

I have an Atari Jaguar. It has 2 MB of memory, a processor designed in the 1970s, and no way at all to do math with decimals. In the United States, Atari sold it with the slogan "Do the math!" [^1].

So we did.

The short answer is yes. FEAScript, the same JavaScript file that we ran in the browsers of the [Flashback post](TODO-link), solves a heated plate of 441 nodes on it, and the temperatures are the same as on a modern PC, bit for bit. The long answer has a manager who does all the work, a mistake in a multiplication, and a coffee break of 37 minutes.

One thing before we start: **everything here ran in an emulator**, a program that behaves like the console. It has not run on my real Jaguar yet. I will come back to this at the end.

---

## The Machine

The Jaguar came out in the United States on 23 November 1993, for $249.95 [^1]. It did not go well. By the end of 1995, Atari had sold about 125,000 of them [^2].

On paper, it was a strong machine:

| Part | What it is |
|---|---|
| Tom | A chip for the graphics, with a fast processor (the GPU) at 26.6 MHz |
| Jerry | A chip for the sound, with a second fast processor (the DSP) at 26.6 MHz |
| 68000 | An ordinary processor from Motorola, at 13.3 MHz |
| Memory | 2 MB, for everything |

_The clocks and the memory are from [^1]._

The last processor is an old friend. The Motorola 68000 came out in 1979 [^3], and it was in the first Macintosh, the Amiga and the Atari ST. In the Jaguar, it was not supposed to do the heavy work. The technical manual of the console says so: "The CPU is used as a manager" [^4]. John Mathieson, one of the designers, was less polite: "The 68000 is like a manager who does no real work, but tells everybody else what to do" [^5].

We gave the manager all the work.

This was not a joke at his expense. Tom and Jerry are fast, but each one runs its programs from a few kilobytes of its own memory (4 KB for the GPU, 8 KB for the DSP), and the manual says that the GPU is meant to be programmed "in assembly language, and not in a compiled language" [^4]. The 68000 is the only one of the three that can run a large, ordinary program. And a JavaScript engine is a large, ordinary program.

---

## Is It Crazy?

A little. But people have done stranger things with small computers, and useful ones too.

**Finite elements on tiny machines are not new.** In 1980, Y. Yamada, H. Okumura and T. Sakurai described a finite element system on a microcomputer with an 8-bit Z80 processor and 64 KB of memory. They were already testing it with nonlinear materials. Their reason was a good one: engineers wanted to do their work on inexpensive computers, "and thus be freed from being slave to the large systems" [^6]. Next to that machine, the Jaguar is rich. It has 32 times more memory.

**Science on game consoles is not new either.** By 2003, the National Center for Supercomputing Applications in the United States had built a cluster of PlayStation 2 consoles [^7]. In 2010, the US Air Force connected 1,760 processors of the PlayStation 3 kind into a supercomputer, the "Condor Cluster" [^7]. Those consoles had a weak point that we will meet here too. Games do not need double precision, the 64-bit numbers of engineering software. The PlayStation 3 could use them, but its peak speed fell from about 154 to 11 billion operations per second [^8].

The Jaguar is in a simpler position. It has no floating-point numbers at all, of any size.

**And building your own cartridge is allowed.** In May 1999, Hasbro, which then owned Atari's games business, announced that it "released all rights that it may have" to the Jaguar, and that developers could publish software for it without a license [^9]. People have been writing games for it ever since. I do not know of another finite element solver for it. (If you do, tell me. I would like to meet the author.)

---

## How Do You Put JavaScript in a Cartridge?

The Jaguar has no operating system, no files and no browser. When it starts, it jumps to the program in the cartridge, and that is all the help you get.

So our cartridge brings everything:

1. **FEAScript**, version 0.4.3, converted to the JavaScript of 1999. It is the file from the Flashback post, unchanged.
2. **Duktape**, a small JavaScript engine by S. Vaarala and others. It is made for small devices, and can run with "160kB flash and 64kB RAM" [^10]. It is written in C, so we could compile it for the 68000.
3. **About 1,100 lines of our own**, for the things that an operating system normally does: the screen, the clock and the memory.
4. **Arithmetic.** Every addition and multiplication of two decimal numbers is a small program, made of integer instructions.

Everything together takes 0.8 MB. The JavaScript is really JavaScript. This is the model that the console runs:

```javascript
var model = new FEAScript.FEAScriptModel();
model.setModelConfig("heatConductionScript");
model.setGeometry({ rectangle: [1, 1] });
model.setMeshConfig({ elements: "quadrilaterals", elementOrder: "quadratic", divisions: [n, n] });
model.addBoundaryCondition("bottom", ["constantTemperature", 0]);
model.addBoundaryCondition("top", ["constantTemperature", 5]);
model.addBoundaryCondition("left", ["symmetry"]);
model.addBoundaryCondition("right", ["symmetry"]);
model.setSolverMethod("frontal");
```

It is a square plate, cold at the bottom and warm at the top. We know the exact answer, a straight line from 0 to 5, so every run can be checked.

### Reading takes longer than you think

Before a JavaScript engine can run a program, it has to read it. On a modern PC, you never notice. Here, reading the 324 KB of FEAScript took **almost six minutes**.

Duktape has a way around this. It can do the reading in advance, on the PC, and save the result in its own compact format, called bytecode [^10]. With bytecode in the cartridge, FEAScript loads in 22 seconds. It is the same program with the same results, only already read.

---

## Two Megabytes

Memory was my biggest worry, and it was a close call.

After the program, the screen and a few other things take their part, 1,912 KB are free. FEAScript and Duktape need 1,078 KB of them before the first element exists. That leaves about 830 KB for the mesh, the matrix and the solution.

Now some math on paper. With 441 nodes, a full matrix has 441 × 441 numbers of 8 bytes, or about 1,500 KB. It does not fit. It is not even close.

What saves us is the same idea that saved us on the [Pentium 4](TODO-link). FEAScript used its frontal solver, and this method, published by Bruce Irons in 1970 [^11], never builds the whole matrix. It keeps only the narrow line between the part of the mesh that is finished and the part that has not started. It was made for computers with very little memory, and in 2027 it still does its job.

At the highest point, the 441 nodes used 1,883 of the 1,912 KB. That is 29 KB to spare. When we solved the smaller meshes first, in the same run, even that was gone, and the large one stopped with an "alloc failed".

---

## The Results

![The screen of the emulated Jaguar: FEAScript loads in 22 seconds, solves 441 nodes in 2223.7 seconds with a largest error of 2.1E-14, and shows the plate as horizontal bands from blue to red](/assets/images/2027-03-01-jaguar/screen-441.png)

_The picture that the console sends to the TV, in the emulator. The colors are the temperatures of the plate._

We used Virtual Jaguar, an open-source emulator [^12]. It can run in two ways. The default one is simpler. The other also counts the time that a processor waits for the memory, which it shares with the other chips. We ran both:

| Nodes | Default | With the waits for the memory | Largest error |
|---:|---:|---:|---:|
| 25 | 59 s | 115 s | 3.6 × 10⁻¹⁵ |
| 121 | 6 min 21 s | 12 min 22 s | 3.1 × 10⁻¹⁵ |
| 289 | 20 min 8 s | 39 min 15 s | 1.1 × 10⁻¹⁴ |
| 441 | 37 min 4 s | 72 min 16 s | 2.1 × 10⁻¹⁴ |

![Line chart of the time for one solve on the emulated Jaguar against the number of nodes: 1, 6, 20 and 37 minutes by default, and 2, 12, 39 and 72 minutes with the waits for the memory](/assets/images/2027-03-01-jaguar/times.svg)

_One solve of the plate, with 9-node elements and the frontal solver, in double precision._

Which column is right? I would expect a real Jaguar to be closer to the slower one, because real memory does make you wait. But this is a guess, and an emulator is not a stopwatch.

For comparison, my PC (an AMD Ryzen 5 9600X) solves the 441 nodes in 0.055 s with the same Duktape. That makes the Jaguar about 40,000 times slower, in its faster column. With Node.js, the PC needs 0.0015 s. I will let you do that math.

---

## Where Does the Time Go?

This is where an old computer is a good teacher, because everything is slow enough to watch. 60 times per second, when the picture starts again, we wrote down what the 68000 was doing at that moment. After one solve we had 133,715 of these notes.

![Bar chart of what the 68000 does during the solve: arithmetic with doubles 34%, finding variables and properties 30%, the interpreter loop 17%, the rest of the engine 13%, memory and other 6%](/assets/images/2027-03-01-jaguar/profile.svg)

_The solve with 441 nodes, in the default mode of the emulator._

I expected the arithmetic to take almost everything. It takes a third. Most of the rest is the price of JavaScript in a simple engine. When the program says `mesh.nodes`, the engine has to look for something called "nodes" inside something called "mesh", every time. That search alone costs almost as much as the math.

A modern browser does the same search, but it is much smarter about it: it watches the program run, and compiles the busy parts to machine code. Duktape does not do this. It is small because it is simple.

So this is not a fair test of JavaScript, and not of the 68000 either. It is a good picture of what a modern JavaScript engine does for you, every day, without telling you.

---

## A Wrong Multiplication

This is the part that I did not plan.

In the last posts, FEAScript gave the same bits everywhere: on a Pentium 4, and in old browsers. Here, it did not. The answers were correct, with an error of about 10⁻¹⁴, but at many nodes the last digit or two were different from those of the PC.

It is tempting to say "well, it is a console" and move on. But the rules for these numbers, the IEEE 754 standard, leave no room for this. The result of a multiplication must be the closest number that exists. There is only one right answer, on every computer.

So we tested the arithmetic by itself, with 6,000 pairs of numbers, against the results of the PC. Additions, subtractions and divisions: all correct. Multiplications: **51 wrong**, always in the last bit.

The 68000 cannot multiply such numbers, so the compiler adds a small program that does it, from its own library. We used GCC, one of the most used compilers in the world, and its multiplication for the 68000 rounds in the wrong direction now and then. In one of the wrong cases, the exact answer was a quarter of a step away from one number and three quarters from another, and it chose the second.

We were not the first to notice. While looking for an explanation, I found that the people who keep GCC alive for the Amiga, another computer with a 68000, had reported it in November 2026, and had already replaced this code in their own version [^13]. They found that it was slow, too: it multiplies one bit at a time.

We wrote a new multiplication, about 100 lines of C. We compared it with a modern processor on 200 million pairs of numbers, and found no difference. It takes half the time of the old one (which makes the whole solve 5% faster, because of all the searching above).

And then we ran the plate again. With 25 nodes and with 441 nodes, **every temperature is identical to the PC, to the last bit**.

I like this result more than the times. The wrong bit was harmless here. No engineer would ever have seen it. But we found it only because we expected the same bits, and refused to accept "almost". If you have a test that compares numbers exactly, do not relax it too quickly.

---

## Could It Be Faster?

Yes, probably by a lot. Remember that Tom and Jerry were asleep all this time.

The manual has a surprising sentence about the GPU. It has no instructions for floating-point numbers, but a small library could give it "in excess of 1 MegaFlop", a million operations per second. There is a catch: it says "limited precision" [^4]. That means less than the 64 bits that we use, and then the answers would no longer be the same.

There are other ways, like letting the fast chips do our exact multiplication. But they are not easy to program. John Carmack, who worked on *Doom* for the Jaguar, remembered "sweating over lots of overlayed parallel asm chunks" to make it fast [^5].

Maybe one day. For now, the manager works alone.

---

## And on the Real Console?

This is the next step, and it is not only a formality. An emulator forgives things that a console does not.

We already found one. Our first version changed a setting that tells the console how wide the cartridge is, in bits. The emulator ignored it, and everything worked. On a real Jaguar, the console would have read the cartridge incorrectly, and the program would have crashed at its first steps. We found it by reading the manual, not by running the program. There may be more.

To try it, we need a cartridge that can be written:

- **A cartridge with a memory card**, the Jaguar GameDrive. It is the easy way, and costs about £170 [^14].
- **A homemade cartridge**, with one memory chip on a small board. The design is public [^15], and the parts are cheap, if you can solder and have a way to write the chip.

The console also checks a signature before it starts a cartridge. Atari kept the key secret, but it became public years later, and there are free tools for this step [^16].

When it runs, or when it does not, you will read it here.

---

## So What Did We Learn?

**A finite element solver needs less than we think.** 2 MB of memory and a processor from 1979 are enough for a small, real problem, in double precision. The waiting is long, but the answer is right.

**The old methods were made for this.** The frontal solver of 1970 is the reason that the largest mesh fits at all.

**The same bits are a good test.** They led us to a mistake in a compiler library that no picture and no error norm would have shown.

**JavaScript goes almost anywhere.** We did not change FEAScript for the Jaguar. All the work was in the things around it. Where there is an engine, there is FEAScript, even if it takes 37 minutes.

Atari was right, in the end. The Jaguar can do the math. You only have to give it time.

---

## Resources

Want to see how it works, or build the cartridge?
The code and the results are in the [FEAScript-retro repository](https://github.com/FEAScript/FEAScript-retro/tree/main/consoles/jaguar).

Want to try FEAScript on something faster?
Visit the [tutorials](https://feascript.com/) and run a model in your browser.

Want to support the project?
Give a star on [GitHub](https://github.com/FEAScript/FEAScript-core).

_FEAScript is not affiliated with Atari. Atari and Jaguar are trademarks of their owners._

---

## References

[^1]: Wikipedia. "Atari Jaguar." [https://en.wikipedia.org/wiki/Atari_Jaguar](https://en.wikipedia.org/wiki/Atari_Jaguar).
[^2]: Atari Corporation. Annual report for 1995 (form 10-K405), filed on 12 April 1996, as quoted by the Wikipedia article above: "From the introduction of Jaguar in late 1993 through the end of 1995, Atari sold approximately 125,000 units of Jaguar."
[^3]: Wikipedia. "Motorola 68000." [https://en.wikipedia.org/wiki/Motorola_68000](https://en.wikipedia.org/wiki/Motorola_68000).
[^4]: M. Brennan, T. Dunn and J. Mathieson. "Technical Reference Manual: Tom & Jerry", revision 8, 28 February 2001. Page 5 for the roles of the processors and their memory, and page 33 for the GPU. [https://www.hillsoftware.com/files/atari/jaguar/jag_v8.pdf](https://www.hillsoftware.com/files/atari/jaguar/jag_v8.pdf).
[^5]: F. Sanglard. "The polygons of Another World: Atari Jaguar." 13 March 2020. It quotes both J. Mathieson and J. Carmack. [https://fabiensanglard.net/another_world_polygons_Jaguar/](https://fabiensanglard.net/another_world_polygons_Jaguar/).
[^6]: Y. Yamada, H. Okumura and T. Sakurai. "Microcomputer system for medium-sized and experimental finite element analysis." 1980, pages 277–289. [NASA Technical Reports Server](https://ntrs.nasa.gov/archive/nasa/casi.ntrs.nasa.gov/19800024268.pdf).
[^7]: Wikipedia. "PlayStation 3 cluster." [https://en.wikipedia.org/wiki/PlayStation_3_cluster](https://en.wikipedia.org/wiki/PlayStation_3_cluster).
[^8]: A. Buttari, P. Luszczek, J. Kurzak, J. Dongarra and G. Bosilca. "SCOP3: A Rough Guide to Scientific Computing On the PlayStation 3." Technical report UT-CS-07-595, University of Tennessee Knoxville, 11 May 2007, section 2.1. [https://icl.utk.edu/projectsfiles/sans/pubs/scop3.pdf](https://icl.utk.edu/projectsfiles/sans/pubs/scop3.pdf).
[^9]: Hasbro Interactive. "Hasbro Interactive Releases Rights to the Atari Jaguar Hardware Platform." Press release, 14 May 1999. [Copy at Atari Gaming Headquarters](http://www.atarihq.com/news/1999/990514.html).
[^10]: Duktape. [https://duktape.org/](https://duktape.org/). For the bytecode, see "Bytecode dump/load" in the [Duktape Programmer's Guide](https://duktape.org/guide.html). We used version 2.7.0.
[^11]: B. M. Irons. "A frontal solution program for finite element analysis." International Journal for Numerical Methods in Engineering 2(1), 5–32, 1970. [https://doi.org/10.1002/nme.1620020104](https://doi.org/10.1002/nme.1620020104).
[^12]: libretro. "virtualjaguar-libretro." GitHub. [https://github.com/libretro/virtualjaguar-libretro](https://github.com/libretro/virtualjaguar-libretro). We used the version of 26 December 2026, with the option `dram_timing` off and set to `measured`.
[^13]: AmigaPorts. "libgcc: the soft-float arithmetic is 1.5 to 2.75 times slower than mathieeedoubbas.library." Issue 448, GitHub, 30 November 2026. The comment below it lists the wrong results. [https://github.com/AmigaPorts/m68k-amigaos-gcc/issues/448](https://github.com/AmigaPorts/m68k-amigaos-gcc/issues/448). The code that we tested is `lb1sf68.S` from GCC 13.2.
[^14]: RetroHQ. "Jaguar GameDrive." [https://www.retrohq.co.uk/products/atari-jaguar-gd-flash-cartridge](https://www.retrohq.co.uk/products/atari-jaguar-gd-flash-cartridge). The recommended price in the UK was £169.99 on 26 December 2026.
[^15]: Tursilion. "jaguar_cart: Atari Jaguar cartridge layout." GitHub. [https://github.com/tursilion/jaguar_cart](https://github.com/tursilion/jaguar_cart).
[^16]: Tursilion. "makefastboot." GitHub. [https://github.com/tursilion/makefastboot](https://github.com/tursilion/makefastboot). For the story of the key, see the article by F. Sanglard above.
