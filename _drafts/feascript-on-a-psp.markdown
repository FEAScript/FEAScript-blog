---
layout: post
title: "A Gamepad, Solved in Your Hands: FEAScript on a PSP"
date: 2027-03-15
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, PSP, Mesh Generation, Emulation, Retro]
---

<!-- DRAFT. The date is a placeholder, after the Atari Jaguar post.
     TODO: the link to the Jaguar post; publish FEAScript-retro first, because it is linked.
     The numbers are from the real PSP-3004, 30 December 2026. The raw files are in FEAScript-assets/runs/psp-3004. -->

What should a game console simulate? A game controller, of course.

In the [last post](TODO-link), we put FEAScript on an Atari Jaguar from 1993, and it solved a square plate in 37 minutes. This time, we gave the same JavaScript to a Sony PSP. The same plate takes 21 seconds. So we had time for something more interesting than a square.

And one more thing is new. The Jaguar was an emulator, a program that behaves like the console. This time, **everything ran on the real one**: my own PSP-3004.

![A black PSP on a wooden desk. Its screen shows a gamepad covered by a mesh of triangles, with red grips and a blue top](/assets/images/2027-03-15-psp/psp.jpg)

_FEAScript on my PSP. It made this mesh, and then solved it. The photo is from the second run, so its times are a little longer than those below._

---

## The Machine

The PSP came out in Japan in December 2004, and sold more than 80 million units [^1]. Inside is a MIPS processor called Allegrex, which runs at up to 333 MHz [^1].

For us, two things matter:

- **There is enough memory.** Even the first model has 32 MB [^1], and our largest test runs on a PC with 8 MB. On the Jaguar, we counted kilobytes.
- **The math unit is not for us.** The processor has one for decimal numbers, but only for the short ones, of 32 bits, which are good enough for games [^2]. FEAScript works in double precision, with 64 bits. So here too, every addition is a small program made of integer instructions.

---

## The Same Files

We did not write a new solver. The PSP runs FEAScript 0.4.3, unchanged, in Duktape [^3], the small JavaScript engine that we used on the Jaguar. Our own part is a few hundred lines of C, for the screen, the clock and the files.

I still find it a little amazing. Nobody at Sony planned for this in 2004, and the PSP does not know that it is running JavaScript.

### "The data is corrupted"

It ran in an emulator first, without a problem. Then we copied it to the memory card of the real PSP, pressed X, and got this:

> The game could not be started. The data is corrupted.

Nothing was corrupted. The PSP starts only signed programs, and ours was not signed. The emulator does not mind. The console does, and its message sends you to look for the wrong problem.

We thought that we needed custom firmware, a modified system for the console. We did not. The open-source tools for the PSP [^6] can also sign a program, with one line in the build file. After that, FEAScript started from the normal menu, on the normal firmware.

---

## The Plate

First, the plate from the last post. The exact answer is known, so every result can be checked:

| Nodes | Real PSP | Emulator | Largest error |
|---:|---:|---:|---:|
| 25 | 0.54 s | 0.22 s | 3.6 × 10⁻¹⁵ |
| 121 | 3.46 s | 1.49 s | 3.1 × 10⁻¹⁵ |
| 289 | 11.1 s | 4.79 s | 1.1 × 10⁻¹⁴ |
| 441 | 20.7 s | 8.84 s | 2.1 × 10⁻¹⁴ |
| 961 | 68.5 s | 29.4 s | 1.8 × 10⁻¹⁴ |
| 1681 | 171 s | 73.5 s | 4.3 × 10⁻¹⁴ |

_Time of one solve, with the processor set to 333 MHz. The emulator is PPSSPP [^4]. The errors are the same in both._

The 441 nodes that needed 37 minutes on the emulated Jaguar need 21 seconds here. That is about 100 times faster, eleven years later.

And next to a computer of today?

| 441 nodes | Time | Next to the PSP |
|---|---:|---:|
| **PSP** | **20.7 s** | |
| My PC, with the same Duktape | 0.055 s | About 380 times faster |
| My PC, with Node.js | 0.0015 s | About 14,000 times faster |

_The PC has an AMD Ryzen 5 9600X._

The last two rows are the same computer. Only the JavaScript engine changes, and it makes a difference of almost 40 times. Node.js compiles the busy parts of the program to machine code. Duktape does not.

So our times say more about the engine than about the PSP. If you write for the console itself, it can do much more. LlamaPSP [^7], a project by Emilio Dalla Torre, runs a small language model with 30 million parameters on a PSP, at about 4 tokens per second. It uses the vector unit that was made for 3D games, with 32-bit numbers. We wanted the opposite: the same JavaScript and the same 64-bit numbers as everywhere else.

### An emulator is not a stopwatch

Look at the two columns of times. The real console needs about 2.3 times longer than the emulator said, on almost every mesh.

The emulator is not wrong. It is made to run games well, and it only estimates the time. We did not measure where the difference comes from. Our guess is the memory: a real processor often has to wait for it, and a JavaScript engine reads a lot of it.

We ran everything twice. The second run gave the same bits, but it was 4 to 7% slower, and we do not know why.

The answers are another story. There, the emulator was right **to the last bit**.

---

## Now the Gamepad

A square plate is a good test and a boring picture. Real parts have curves and holes.

So we drew a gamepad: two grips, a cross, two sticks and four buttons, which makes seven holes. It is a 2D cut through plastic (k = 0.2 W/(m·K)). Two warm hands hold the grips at 34 °C, and the rest of the edge loses heat to a room at 20 °C.

The interesting part comes before the physics. Somebody has to cut this shape into elements, and normally this is a job for a PC. Here, **the console makes the mesh itself**. FEAScript has a triangle mesh generator, and it is JavaScript like the rest:

```javascript
var mesh = FEAScript.generateTriangleMesh(geometry, {
  size: 0.008,
  minAngle: 25,
  elementOrder: "quadratic",
});

model.setMesh(mesh);
model.addBoundaryCondition("hand", {
  type: "constantTemperature",
  temperature: 34,
});
model.addBoundaryCondition("air", {
  type: "convection",
  h: 10,
  ambientTemperature: 20,
});
model.addBoundaryCondition("hole", { type: "symmetry" });
```

![The screen of the PSP: a gamepad with a cross, two sticks and four buttons as holes, covered by a mesh of triangles. The grips are red and the top is blue](/assets/images/2027-03-15-psp/gamepad.png)

_The screen of the real PSP. Red is 34 °C, dark blue is 20.9 °C._

It needs 27 seconds for a mesh of 555 triangles with 1257 nodes, and 91 seconds for the solution. (The emulator said 10 and 38.) The heat of the hands does not travel far. Plastic is a poor conductor, and the middle of the gamepad stays close to the temperature of the room.

There is no exact answer for this shape, so we checked it in another way. We solved it again on a PC with 6,431 triangles, and the coldest point moved by 0.02 °C.

---

## The Bug That Came and Went

We found this one before the real console, in the emulator. The Jaguar taught us to expect the same bits everywhere. So the program prints a fingerprint: one number, made from all the bits of the result. For the plate, the fingerprints of the PSP and the PC were equal.

For the gamepad, they were not.

My first thought was the processor, again. But then the PC gave a different fingerprint too, from one run to the next. The same computer, the same program, the same input, and not the same mesh.

A computer that changes its mind is usually rolling dice somewhere, and this one was. To build a mesh, you have to sort things. Duktape sorts with the "quicksort" method, and picks where to split the list **at random**, which is a reasonable way to avoid bad cases. But when two items are equal, the dice decide which one comes first. The mesh generator then meets them in another order, and the triangles change a little.

Every one of these meshes was good, and every temperature was right. They were just not the same.

JavaScript has a rule about this. Since 2019, equal items must stay in the order in which they came [^5]. Duktape follows an older version of the language, which did not ask for it. We gave it a sort that keeps the order, about 25 lines, and the dice were gone. Emulator, real PSP and PC: **the same mesh and the same temperatures, to the last bit**.

---

## So What Did We Learn?

**The mesh can be made anywhere.** We often think of the mesh as something that comes from a big program. Here it comes from a 0.3 MB JavaScript file, on a console that fits in a pocket.

**"The same input" is not enough for "the same output".** If your results change a little from run to run, look for the dice. They can hide in something as innocent as a sort.

**Fingerprints are cheap.** One line of output found this, and no picture would have.

**An emulator is not the console.** Ours gave every bit correctly. But it gave less than half of the real time, and it started a program that the real PSP refused.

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
[^2]: PPSSPP. "Allegrex overview." [https://www.ppsspp.org/docs/psp-hardware/cpu/allegrex-overview/](https://www.ppsspp.org/docs/psp-hardware/cpu/allegrex-overview/). "Single precision" means numbers of 32 bits.
[^3]: Duktape. [https://duktape.org/](https://duktape.org/). We used version 2.7.0. The random choice is in its source code, in the function `duk__array_qsort`.
[^4]: PPSSPP. [https://www.ppsspp.org/](https://www.ppsspp.org/). We used version 2.0.2.
[^6]: PSPDEV, an open-source toolchain for the PSP. [https://github.com/pspdev/pspdev](https://github.com/pspdev/pspdev).
[^7]: E. Dalla Torre. "LlamaPSP." GitHub. [https://github.com/emiliodallatorre/LlamaPSP](https://github.com/emiliodallatorre/LlamaPSP).
[^5]: Ecma International. "ECMAScript 2019 Language Specification", ECMA-262, 10th edition, June 2019, `Array.prototype.sort`. [https://262.ecma-international.org/10.0/](https://262.ecma-international.org/10.0/).
