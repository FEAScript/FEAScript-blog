---
layout: post
title: "A Gamepad, Solved in Your Hands: FEAScript on a PSP"
date: 2027-03-15
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, PSP, Mesh Generation, Emulation, Retro]
---

<!-- DRAFT. The date is a placeholder, after the Atari Jaguar post.
     TODO: the link to the Jaguar post; run it on the real PSP and replace the emulator numbers, or keep the text that says "emulator"; a photo of the console; publish FEAScript-retro first, because it is linked. -->

What should a game console simulate? A game controller, of course.

In the [last post](TODO-link), we put FEAScript on an Atari Jaguar from 1993, and it solved a square plate in 37 minutes. This time, we gave the same JavaScript to a Sony PSP. The same plate takes 9 seconds. So we had time for something more interesting than a square.

One thing before we start: **everything here ran in an emulator**. The real console is the next step.

---

## The Machine

The PSP came out in Japan in December 2004, and sold more than 80 million units [^1]. Inside is a MIPS processor that runs at up to 333 MHz [^1].

For us, two things matter:

- **There is enough memory.** Even the first model has 32 MB [^1], and our largest test runs on a PC with 8 MB. On the Jaguar, we counted kilobytes.
- **The math unit is not for us.** The processor has one for decimal numbers [^2], but only for the short ones, of 32 bits, which are good enough for games. FEAScript works in double precision, with 64 bits. So here too, every addition is a small program made of integer instructions.

---

## The Same Files

We did not write a new solver. The PSP runs FEAScript 0.4.3, unchanged, in Duktape [^3], the small JavaScript engine that we used on the Jaguar. Our own part is a few hundred lines of C, for the screen, the clock and the files.

First, the plate from the last post. The exact answer is known, so every result can be checked:

| Nodes | Time | Largest error |
|---:|---:|---:|
| 25 | 0.22 s | 3.6 × 10⁻¹⁵ |
| 121 | 1.49 s | 3.1 × 10⁻¹⁵ |
| 289 | 4.79 s | 1.1 × 10⁻¹⁴ |
| 441 | 8.84 s | 2.1 × 10⁻¹⁴ |
| 961 | 29.4 s | 1.8 × 10⁻¹⁴ |
| 1681 | 73.5 s | 4.3 × 10⁻¹⁴ |

_One solve, in the PPSSPP emulator [^4], with the processor at 333 MHz._

The 441 nodes that needed 37 minutes on the emulated Jaguar need 9 seconds here. That is 250 times faster, eleven years later.

---

## Now the Gamepad

A square plate is a good test and a boring picture. Real parts have curves and holes.

So we drew a gamepad: two grips, a cross, two sticks and four buttons, which makes seven holes. It is a 2D cut through plastic (k = 0.2 W/(m·K)). Two warm hands hold the grips at 34 °C, and the rest of the edge loses heat to a room at 20 °C.

The interesting part comes before the physics. Somebody has to cut this shape into elements, and normally this is a job for a PC. Here, **the console makes the mesh itself**. FEAScript has a triangle mesh generator, and it is JavaScript like the rest:

```javascript
var mesh = FEAScript.generateTriangleMesh(geometry, { size: 0.008, minAngle: 25, elementOrder: "quadratic" });

model.setMesh(mesh);
model.addBoundaryCondition("hand", { type: "constantTemperature", temperature: 34 });
model.addBoundaryCondition("air", { type: "convection", h: 10, ambientTemperature: 20 });
model.addBoundaryCondition("hole", { type: "symmetry" });
```

![The screen of the emulated PSP: a gamepad with a cross, two sticks and four buttons as holes, covered by a mesh of triangles. The grips are red and the top is blue](/assets/images/2027-03-15-psp/gamepad.png)

_The screen of the PSP, in the emulator. Red is 34 °C, dark blue is 20.9 °C._

It needs 10 seconds for a mesh of 555 triangles with 1257 nodes, and 38 seconds for the solution. The heat of the hands does not travel far. Plastic is a poor conductor, and the middle of the gamepad stays close to the temperature of the room.

There is no exact answer for this shape, so we checked it in another way. We solved it again on a PC with 6,431 triangles, and the coldest point moved by 0.02 °C.

---

## The Bug That Came and Went

The Jaguar taught us to expect the same bits everywhere. So the program prints a fingerprint: one number, made from all the bits of the result. For the plate, the fingerprints of the PSP and the PC were equal.

For the gamepad, they were not.

My first thought was the processor, again. But then the PC gave a different fingerprint too, from one run to the next. The same computer, the same program, the same input, and not the same mesh.

A computer that changes its mind is usually rolling dice somewhere, and this one was. To build a mesh, you have to sort things. Duktape sorts with the "quicksort" method, and picks where to split the list **at random**, which is a reasonable way to avoid bad cases. But when two items are equal, the dice decide which one comes first. The mesh generator then meets them in another order, and the triangles change a little.

Every one of these meshes was good, and every temperature was right. They were just not the same.

JavaScript has a rule about this. Since 2019, equal items must stay in the order in which they came [^5]. Duktape follows an older version of the language, which did not ask for it. We gave it a sort that keeps the order, about 25 lines, and the dice were gone. PSP and PC: **the same mesh and the same temperatures, to the last bit**.

---

## So What Did We Learn?

**The mesh can be made anywhere.** We often think of the mesh as something that comes from a big program. Here it comes from a 0.3 MB JavaScript file, on a console that fits in a pocket.

**"The same input" is not enough for "the same output".** If your results change a little from run to run, look for the dice. They can hide in something as innocent as a sort.

**Fingerprints are cheap.** One line of output found this, and no picture would have.

Next: the best-selling console of all time.

---

## Resources

Want to see how it works, or run it?
The code and the results are in the [FEAScript-retro repository](https://github.com/FEAScript/FEAScript-retro/tree/main/consoles/psp).

Want to try FEAScript on something faster?
Visit the [tutorials](https://feascript.com/) and run a model in your browser.

Want to support the project?
Give a star on [GitHub](https://github.com/FEAScript/FEAScript-core).

_FEAScript is not affiliated with Sony. PSP is a trademark of its owner._

---

## References

[^1]: Wikipedia. "PlayStation Portable." [https://en.wikipedia.org/wiki/PlayStation_Portable](https://en.wikipedia.org/wiki/PlayStation_Portable).
[^2]: Wikipedia. "PlayStation Portable hardware." [https://en.wikipedia.org/wiki/PlayStation_Portable_hardware](https://en.wikipedia.org/wiki/PlayStation_Portable_hardware). TODO: a source for "32 bits only".
[^3]: Duktape. [https://duktape.org/](https://duktape.org/). We used version 2.7.0. The random choice is in its source code, in the function `duk__array_qsort`.
[^4]: PPSSPP. [https://www.ppsspp.org/](https://www.ppsspp.org/). We used version 2.0.2.
[^5]: Ecma International. "ECMAScript 2019 Language Specification", ECMA-262, 10th edition, June 2019, `Array.prototype.sort`. [https://262.ecma-international.org/10.0/](https://262.ecma-international.org/10.0/).
