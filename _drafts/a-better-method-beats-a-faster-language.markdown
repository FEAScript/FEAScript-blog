---
layout: post
title: "A Better Method Beats a Faster Language"
date: 2027-01-31
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, Fortran, Frontal solver, Benchmarks, Retro]
---

<!-- Notes for a post, not a finished draft. The date is a placeholder. -->

## The story

A JavaScript library solves a finite element problem almost 50 times faster than a Fortran program. It sounds wrong, because Fortran is the faster language. The reason is the method: the Fortran program works with the full matrix, which is almost all zeros, and FEAScript works with a frontal solver, which skips almost all of them.

Then the fair test: write the same frontal method in Fortran. Fortran wins again, by about 10 times. So the language matters, but here the method matters much more.

## The numbers

The same heated plate, on the same mesh: 400 quadratic elements, 1,681 nodes. AMD Ryzen 5 9600X, one core, gfortran 13.3 with `-O2`, Node.js 18.19. All the solutions are checked against the exact one.

| Code | Method | Precision | Time (ms) |
|---|---|---|---:|
| Fortran | Full matrix, along the rows | Single | 1,136 |
| Fortran | Full matrix, down the columns | Single | 516 |
| FEAScript 0.4.3, Node.js | Frontal | Double | 11 |
| Fortran | Frontal | Double | 1.1 |

Three lessons, from the largest to the smallest:

- **The method:** full matrix to frontal, both in Fortran: about 470 times
- **The language:** JavaScript to Fortran, both frontal: about 10 times
- **The order of two loops:** rows to columns, the same calculations: about 2 times

## Why: count the calculations

![Three steps of the frontal solver on the mesh of 400 elements: after 90, 210 and 330 elements, the front is a thin line of 43 nodes that moves from left to right, with the eliminated nodes behind it](/assets/images/2027-01-31-better-method/front.svg)

The front is the line of nodes that still wait for an element. Behind it, every node is done. The front never holds more than 47 of the 1,681 nodes, so each elimination works on a matrix of at most 47 rows.

| Nodes | Full matrix (million) | Frontal (million) | Times fewer |
|---:|---:|---:|---:|
| 441 | 57 | 0.48 | 120 |
| 961 | 593 | 2.1 | 277 |
| 1,681 | 3,171 | 6.3 | 500 |

- These are the additions, subtractions, multiplications and divisions of the elimination and the back substitution. The full matrix comes from the formula in `laplace2dfem.f`, and the frontal from a counter added to a copy of `frontal.f`
- The element matrices are not in the table. They need about 2 million more for the largest mesh, with both methods
- The count explains the time: 500 times fewer calculations, about 470 times faster
- The gain grows with the mesh. From 961 to 1,681 nodes, the full matrix needs 5.3 times more calculations and the frontal solver 3.0 times more

## Say it honestly

- The full-matrix program is the simplest one, not what a Fortran programmer would use for real work
- The FEAScript here is the Flashback build, converted for old browsers. The normal lite build took 6.9 ms in one run, against 9.6 to 11.4 ms for the converted one in four runs
- FEAScript is a general library, and the Fortran program solves only this problem
- The full matrix is in single precision and the frontal solvers are in double, which makes the frontal result more impressive, not less

## A possible second part: FEAScript in DOS

Tried on 25 December 2026, in DOSBox only: FEAScript 0.4.3, converted for old browsers, runs in plain DOS inside Duktape, a small JavaScript engine in C. All six meshes gave the right answer with 8 MB of memory, and the four smallest ones (up to 441 nodes) with 4 MB. It has not been run on a real PC.

Duktape does not translate JavaScript to machine code, so it is much slower than Node.js. On the same Ryzen, in Linux, it needs 417 ms for the 1,681 nodes, about 40 times longer than Node.js. That is still less than the 514 ms of the better full-matrix Fortran in the same session: the method wins even without a fast JavaScript engine.

## Still to do

- [ ] Run the same four on maeon, the Pentium 4
- [ ] Run them with the normal build of FEAScript too
- [ ] Add the link to the code and the results, once their repository is public
