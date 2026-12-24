---
layout: post
title: "FEAScript Flashback, Part 2: The Real Internet Explorer 6"
date: 2027-02-15
categories: [Benchmarks]
tags: [FEAScript, FEM, JavaScript, Internet Explorer, Windows 98, Pentium 4, HFEM, Retro]
---

<!-- DRAFT, to publish after "FEAScript Flashback: Finite Elements in a Windows 98 Browser". The date is a placeholder.
     TODO, all from the runs on maeon with Windows 98:
     - Solve times and the "bit for bit" result in Internet Explorer 6 and Firefox 2 (the empty table)
     - Screenshots, the About windows, and a photo of the monitor
     - HFEM: CPU times (from the .out file), with the files in retro/flashback/hfem
     - The conclusions, when the results are known
     If Internet Explorer 6 gives a different answer, or does not run, say so: it is still a good story. -->

In the [last post](TODO-link) we ran FEAScript Flashback, a version of FEAScript for old browsers, in a Firefox from 2008. It gave the same bits as the current FEAScript in Node.js. But the computer was modern, and the Internet Explorer we tried was the one of Wine, not the one of Microsoft.

So this time there are no excuses. A Pentium 4 from 2001, Windows 98 and the real Internet Explorer 6.

---

## On the Real Machine

| Nodes | Internet Explorer 6 | Firefox 2 | Identical? |
|---:|---:|---:|---|
| 45 | TODO | TODO | TODO |
| 153 | TODO | TODO | TODO |
| 561 | TODO | TODO | TODO |
| 1,225 | TODO | TODO | TODO |

<!-- TODO: what happened, including what went wrong -->

---

## The Fortran Program on the Same PC

<!-- TODO: CPU times on the Pentium 4, next to the browsers. On a modern PC they are too short to measure (0.02 s for the largest mesh). -->
