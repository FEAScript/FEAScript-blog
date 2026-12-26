---
layout: post
title: "A Better Method Beats a Faster Language"
date: 2027-01-31
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, Fortran, Frontal solver, Benchmarks, Retro]
---

<!-- DRAFT. The date is a placeholder.
     TODO:
     - The link to the post "FEAScript on a Pentium 4 from 2001" (TODO-link)
     - Run the same programs on maeon, the Pentium 4, and add the times if they say something new
     - The link to FEAScript Retro, once it is public
     Kept for a possible second part, FEAScript in DOS (25 December 2026, DOSBox only, not run on a real PC):
     FEAScript 0.4.3, converted for old browsers, runs in plain DOS inside Duktape, a small JavaScript engine in C. All six
     meshes gave the right answer with 8 MB of memory, and the four smallest (up to 441 nodes) with 4 MB. Duktape does not
     translate JavaScript to machine code: on the Ryzen, in Linux, it needs 417 ms for 1,681 nodes, about 40 times longer
     than Node.js. That is still less than the 514 ms of the better full-matrix Fortran in the same session. -->

Which is faster, Fortran or JavaScript?

Easy question. Fortran was made for calculations, and it has had a compiler for almost 70 years. JavaScript was made for web pages. But then we ran this: the same finite element problem, on the same computer, first with a small Fortran program and then with FEAScript, our library in JavaScript. Fortran needed 512 ms. JavaScript needed 7.2.

So JavaScript is 70 times faster than Fortran?

No. And the reason why not is the most useful thing we learned from this test.

---

## The Problem

It is about as simple as finite elements get: a square plate, cold at the bottom, heated from the top, with insulated sides. The exact solution is a straight line from bottom to top, so every program can check its own answer at every node.

The largest mesh has 400 quadratic elements and 1,681 nodes. That means 1,681 equations with 1,681 unknowns.

Everything ran on one core of the same PC, an AMD Ryzen 5 9600X, with gfortran 13.3 (`-O2`), Node.js 18.19 and FEAScript 0.4.3.

---

## The Matrix Full of Nothing

The Fortran program does what we all learned first. It builds the whole matrix, 1,681 by 1,681, and solves it with Gaussian elimination.

That is about 2.8 million numbers. But a node is connected only to the nodes of its own elements, so only about 26,000 of them are not zero. That is less than 1%.

The program does not know this. It subtracts zeros from zeros, very quickly, about 3.2 billion calculations in total. This is the fast language at work, and it does its job well. The job is just the wrong one.

---

## The Line That Moves

FEAScript uses a frontal solver, the method that Bruce Irons published in 1970 [^1]. We met it already on the [Pentium 4](TODO-link), where it made the difference between a result and "out of memory".

The idea fits in three steps:

1. Add the elements one by one to a small matrix.
2. When no later element touches a node, its equation is complete. Eliminate it, store it, and remove it from the small matrix.
3. At the end, go through the stored equations in reverse order to get the solution.

![Three steps of the frontal solver on the mesh of 400 elements: after 90, 210 and 330 elements, the front is a thin line of 43 nodes that moves from left to right, with the eliminated nodes behind it](/assets/images/2027-01-31-better-method/front.svg)

_The front, in gold, is the line of nodes that still wait for an element. Behind it, every node is done._

On this mesh the front never holds more than 47 of the 1,681 nodes. So the solver never sees the big matrix at all. It works with a small one, again and again.

---

## The Fair Test

Up to now, we changed two things at once: the language and the method. To see what each one is worth, we have to change them one at a time. So we wrote the same frontal method in Fortran too.

| Code | Method | Time (ms) |
|---|---|---:|
| Fortran | Full matrix | 512 |
| FEAScript, in Node.js | Frontal | 7.2 |
| Fortran | Frontal | 1.1 |

And Fortran wins again, by about 6.5 times.

So the order is back to normal: with the same method, the faster language is faster. But look at the size of the two steps. In Fortran, changing the method gives about 460 times. Changing the language gives about 6.5.

### Count the calculations

Where does a factor of 460 come from? Not from a faster computer or a clever compiler. There is simply less to do:

| Nodes | Full matrix (million) | Frontal (million) | Times fewer |
|---:|---:|---:|---:|
| 441 | 57 | 0.48 | 120 |
| 961 | 593 | 2.1 | 277 |
| 1,681 | 3,171 | 6.3 | 500 |

_Additions, subtractions, multiplications and divisions of the elimination and the back substitution, for the two Fortran programs. The element matrices are not included. They need about 2 million more on the largest mesh, with both methods._

500 times fewer calculations, about 460 times less time. The two numbers almost agree, and that is the whole explanation.

---

## But Not on a Small Mesh

Here is the part I did not expect to write. We ran six meshes, not one, and on the smallest two the simple Fortran program beats FEAScript:

![Line chart of the time of one solution for six meshes from 25 to 1,681 nodes. Fortran with the full matrix starts below FEAScript, crosses it between 121 and 289 nodes, and ends about 70 times above it. Fortran with the frontal solver is the fastest on every mesh](/assets/images/2027-01-31-better-method/times.svg)

_Both scales are logarithmic. FEAScript is the normal lite build in Node.js, and its times are medians of four rounds._

| Nodes | Fortran, full matrix (ms) | FEAScript, frontal (ms) | Fortran, frontal (ms) |
|---:|---:|---:|---:|
| 25 | 0.005 | 0.06 | 0.003 |
| 121 | 0.23 | 0.26 | 0.02 |
| 289 | 2.8 | 0.76 | 0.07 |
| 441 | 9.7 | 1.2 | 0.13 |
| 961 | 97 | 3.2 | 0.43 |
| 1,681 | 512 | 7.2 | 1.1 |

With 25 nodes, a full matrix is not a waste. It is 25 by 25, and there is not much to skip. The better method starts to pay only when the problem grows. Here, FEAScript passes the simple program somewhere between 121 and 289 nodes.

After that, the two effects move in opposite directions:

| Nodes | What the method gives (Fortran, full to frontal) | What the language gives (frontal, JavaScript to Fortran) |
|---:|---:|---:|
| 441 | 77 times | 9 times |
| 961 | 225 times | 7 times |
| 1,681 | 460 times | 6.5 times |

The gain from the method keeps growing. The gain from the language does not. On our meshes it even gets smaller, probably because FEAScript has a fixed amount of extra work for each solve and each element, and this matters less as the front gets wider. We did not measure that part.

This is why "which language is faster?" is hard to answer with one number. It depends on the method, and on how big your problem is.

---

## The Third Lesson: Two Loops

There is one more result, and I like it because nothing changes in it. Not the language, not the method, not even the number of calculations.

Fortran stores a matrix column by column [^2]. Our full-matrix program can do its elimination in two ways. It can go along the rows, so that every step jumps to another part of the memory. Or it can go down the columns, so that it reads numbers that sit next to each other. The two differ only in the order of two loops, and they give the same solution.

| Matrix | Along the rows (ms) | Down the columns (ms) |
|---:|---:|---:|
| 326 KB | 2.3 | 2.8 |
| 760 KB | 9.7 | 9.7 |
| 3.6 MB | 198 | 97 |
| 11 MB | 1,150 | 512 |

As long as the matrix fits in the cache of the core, 1 MB on this processor, the order does not help. It even costs a little. When the matrix does not fit any more, going along the rows takes about twice as long.

So the first number of this post, the 512 ms, was already the better of the two. Against the other one, we could have written that JavaScript is 160 times faster than Fortran. It would be a true number, and a very misleading one.

---

## What This Test Does Not Say

Benchmarks between languages start arguments, so let me be clear about the limits of this one:

- **The full-matrix program is the simplest one.** Nobody would use it for real work. A Fortran programmer would take at least a band solver, which keeps only a strip around the diagonal, and that would close much of the gap.
- **FEAScript is a general library.** The Fortran programs solve only this problem, so part of the 6.5 times is the price of being general, not of being JavaScript.
- **The precision is not the same.** The full-matrix program uses single precision, and the frontal ones double. This helps the full matrix with the time, and hurts it with the accuracy: its largest error is 0.001, against about 5 · 10⁻¹⁴ for the other two, in a solution that goes from 0 to 5.
- **The top edge is not written in the same way.** The full-matrix program gives the heat that enters, and the frontal ones give the temperature. The solution is the same, and the size of the system too.
- **The mesh is small.** For large models, a frontal solver is not the last word either. The front gets wider as the mesh grows, and other methods take over.

---

## So What Did We Learn?

From the largest to the smallest, on 1,681 nodes:

- **The method:** about 460 times
- **The language:** about 6.5 times
- **The order of two loops:** about 2 times

6.5 times is not nothing. If your simulation runs all night, it is the difference between tomorrow morning and this evening. For very large models, compiled languages are still the right tool, and I would not argue with that.

But the order of the list matters. A slow method in a fast language is still slow, and it gets slower with every element you add. A good method in a slower language can be fast enough, and then you can choose the language for other reasons. Ours is that it runs in a browser, with nothing to install.

So before you rewrite your code in a faster language, count what it calculates. Maybe most of it is zeros.

---

## Resources

Want to check the numbers?
The two Fortran programs, the results and the way to build them are in the [FEAScript-benchmark repository](https://github.com/FEAScript/FEAScript-benchmark/tree/main/retro/fortran). If you can write a faster version, in any language, send it to us.

Want to try FEAScript?
Visit the [tutorials](https://feascript.com/tutorials/) and run a model in your browser.

Want to support the project?
Give a star on [GitHub](https://github.com/FEAScript/FEAScript-core).

---

## References

[^1]: B. M. Irons. "A frontal solution program for finite element analysis." International Journal for Numerical Methods in Engineering 2(1), 5–32, 1970. [https://doi.org/10.1002/nme.1620020104](https://doi.org/10.1002/nme.1620020104).
[^2]: Wikipedia. "Row- and column-major order." [https://en.wikipedia.org/wiki/Row-_and_column-major_order](https://en.wikipedia.org/wiki/Row-_and_column-major_order).
