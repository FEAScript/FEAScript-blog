---
layout: post
title: "No Infinity Here: FEAScript on a PlayStation 2"
date: 2027-03-29
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, PlayStation 2, Floating Point, Emulation, Retro]
---

<!-- DRAFT. The date is a placeholder, after the PSP post.
     TODO: the links to the Jaguar and PSP posts; run it on the real PlayStation 2 (SCPH-90004) and replace the emulator numbers, or keep the text that says "emulator"; a photo of the console; publish FEAScript-retro first, because it is linked. -->

The PlayStation 2 is the best-selling game console of all time, with 160 million units [^1]. There is a good chance that you had one, or that your neighbor did.

It is also a computer where infinity does not exist.

After the [Atari Jaguar](TODO-link) and the [PSP](TODO-link), this is our third console. FEAScript is still the same JavaScript file. The PSP was a real one. This time, as with the Jaguar, **everything ran in an emulator**. My own PlayStation 2 is waiting for its turn.

---

## The Machine

The heart of the PlayStation 2 is a processor with a wonderful name, the Emotion Engine. It runs at 294.912 MHz, or 299 MHz in the later models [^2], and has 32 MB of memory next to it.

It was made to move triangles, and it does this in single precision, with numbers of 32 bits. To be faster, it also leaves out some of the rules that other computers follow [^3]:

- There is **no infinity**, and no "not a number". The patterns of bits that mean these things elsewhere are just very large numbers here.
- Results are always **rounded towards zero**, not to the closest number.

For a game, this is fine. If a car is a millionth of a pixel out of place, nobody will complain. For us, it is a problem. JavaScript needs infinity: `1 / 0` must give `Infinity`, and a solver in double precision needs 64 bits.

So we did not use this part of the Emotion Engine for the solver at all. As on the other consoles, the compiler does the math with integer instructions. It is slower, but it follows the rules.

---

## The Results

![The screen of the emulated PlayStation 2: a table with six meshes, from 25 to 1681 nodes, all with PASS, and the plate in colors from blue to red](/assets/images/2027-03-29-ps2/table.png)

_The screen of the PlayStation 2, in the emulator PCSX2 [^4]._

All six meshes pass. Next to the other two consoles, with the same JavaScript engine (Duktape [^5]):

| | Atari Jaguar (1993), emulator | PlayStation 2 (2000), emulator | PSP (2004), real console |
|---|---:|---:|---:|
| Plate, 441 nodes | 2224 s | 13.4 s | 20.7 s |
| Plate, 1681 nodes | Does not fit | 107 s | 171 s |
| Gamepad, mesh | Not tried | 17.5 s | 26.8 s |
| Gamepad, solution | Not tried | 57.9 s | 91.3 s |

The big PlayStation 2 is ahead of the small PSP. I would not read too much into this. In its own emulator, the PSP needed only 8.8 s for the 441 nodes, and it would have won. Then the real one took 2.3 times longer.

We do not know yet how far from the truth the emulator of the PlayStation 2 is. The real race needs two real machines.

---

## The Gamepad Again

In the PSP post, the console made its own mesh of a gamepad and solved it: two warm hands on the grips, a cool room around it. The PlayStation 2 runs the same test.

![The screen of the emulated PlayStation 2: a gamepad with seven holes, covered by triangles, red at the grips and blue at the top](/assets/images/2027-03-29-ps2/gamepad.png)

_555 triangles, made and solved by the console. From 20.93 °C (blue) to 34 °C (red)._

The temperatures are **the same as on the PSP and on a PC, bit for bit**: three different processors, one answer. On a machine without infinity, I find this satisfying.

There is one small irony. The picture itself is drawn with the fast 32-bit math of the console. For colors, the Emotion Engine is exactly the right tool.

---

## And on the Real Console?

You cannot simply put your own program into a PlayStation 2. The usual way is Free McBoot, which starts from a memory card. I have such a card. I also have one of the last models, the SCPH-90004, and some of these came with a newer system that does not start the card any more [^6].

There are other ways, such as a burned DVD that uses a mistake in the DVD player of the console [^7]. I like this idea very much: a finite element solver that enters through the movie player.

TODO: what happened.

---

## So What Did We Learn?

**Fast math and correct math are two different products.** The PlayStation 2 was built for the first, and its designers knew what they were doing. When you need the second, check what your processor really does.

**Rules make results portable.** The same bits come out of three very different processors because the software follows the IEEE 754 standard, even where the hardware does not.

Next: a console that already has a web browser. No cartridge, no memory card. How hard can it be?

---

## Resources

Want to see how it works, or run it?
The code and the results are in the [FEAScript-retro repository](https://github.com/FEAScript/FEAScript-retro/tree/main/consoles/ps2).

Want to try FEAScript on something faster?
Visit the [tutorials](https://feascript.com/) and run a model in your browser.

Want to support the project?
Give a star on [GitHub](https://github.com/FEAScript/FEAScript-core).

_FEAScript is not affiliated with Sony. PlayStation is a trademark of its owner._

---

## References

[^1]: Wikipedia. "PlayStation 2." [https://en.wikipedia.org/wiki/PlayStation_2](https://en.wikipedia.org/wiki/PlayStation_2).
[^2]: Wikipedia. "PlayStation 2 technical specifications." [https://en.wikipedia.org/wiki/PlayStation_2_technical_specifications](https://en.wikipedia.org/wiki/PlayStation_2_technical_specifications).
[^3]: ps2tek. "EE COP1 Floating Point Format." [https://israpps.github.io/ps2tek/PS2/EE/COP1Timers.html](https://israpps.github.io/ps2tek/PS2/EE/COP1Timers.html).
[^4]: PCSX2. [https://pcsx2.net/](https://pcsx2.net/). We used version 2.8.2.
[^5]: Duktape. [https://duktape.org/](https://duktape.org/). We used version 2.7.0.
[^6]: Free McBoot Installer. "Frequent Questions." [https://israpps.github.io/FreeMcBoot-Installer/test/6_FAQ.html](https://israpps.github.io/FreeMcBoot-Installer/test/6_FAQ.html).
[^7]: CTurt. "FreeDVDBoot." GitHub. [https://github.com/CTurt/FreeDVDBoot](https://github.com/CTurt/FreeDVDBoot).
