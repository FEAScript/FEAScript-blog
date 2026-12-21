---
layout: post
title: "From Fortran to Prompts: The Languages Behind FEM Software"
date: 2026-12-21
categories: [Opinion]
tags: [FEAScript, FEM, Fortran, C++, Python, Rust, JavaScript, AI]
mathjax: false
---

## Which language is your solver written in?

Most engineers who run finite element simulations never ask this question. Why should they? You open the software, you build the model, you press "Solve". The language under the hood is somebody else's problem.

But I think the answer tells a nice story. It shows who wrote the software, for which computers, and for which users. And right now, with AI agents writing and running simulations, the story has a new chapter. So let's go through it, decade by decade.

(Note: the codes below are a selection, not a full list. I picked the ones that best show each step.)

---

## The Fortran years

Many of the first big finite element programs were written in Fortran.

- **NASTRAN**: A NASA review in 1964 found that its research centers were each writing their own structural analysis software. So NASA asked for one common program. A team of MacNeal-Schwendler (MSC), Martin Baltimore and Computer Sciences Corporation won the bid in late 1965 or early 1966, and NASTRAN, "written primarily in FORTRAN", was released to NASA in 1968 and to the public in 1971. The same year, MSC started its own commercial version, MSC/NASTRAN [^1].
- **MARC**: Marc Analysis Research Corporation was founded in 1971 by Pedro Marcal, and MARC was the first commercial nonlinear finite element code [^38]. A 1982 overview describes it as "written in Fortran IV" [^39].
- **ADINA**: Klaus-Jürgen Bathe started ADINA in 1974 [^40]. A 1978 paper on it says the program "has been written using standard FORTRAN IV" [^41].
- **DYNA3D**: John Hallquist wrote DYNA3D at Lawrence Livermore Laboratory, and its first manual came out in August 1976 [^42]. "The programming is in FORTRAN IV" [^43]. Its commercial version, LS-DYNA, is still one of the main codes for crash simulation.
- **ABAQUS**: Its official launch date was 1 February 1978. Version 1 was "15,000 lines of FORTRAN with just four elements": four element types in the whole library (beam, gap, truss and one called SPHEX) [^3].

And what about ANSYS? John Swanson founded Swanson Analysis Systems in 1970, and the first commercial version came out in 1971, on punch cards [^2]. I could not find a reliable public source that names the language of that first version, so it is not in the chart below. There is a strong hint, though. Today's version, Mechanical APDL, offers "a set of FORTRAN functions and routines" to extend the program, and its own scripting language, APDL, "is very similar to FORTRAN" [^34]. A hint is not a proof. (If you know a source, tell me.)

Fortran was not a fashion choice. On those machines, it was the practical way to turn equations into fast code. Arrays, loops and floating-point numbers: that is all a solver needs (well, almost).

And Fortran did not go away.

- **Radioss**: The crash code started at Mecalog in 1986 and moved to Fortran 90 in the 1990s [^44]. Altair released it as open source, OpenRadioss, in 2022. Then, in October 2026, Siemens (which had bought Altair) removed the OpenRadioss repository, and a fork called OpenCourant appeared within days, with the full history and the same license [^45]. Today GitHub counts 88.9% of the OpenCourant code as Fortran [^46]. A Fortran code from 1986, saved by a fork in 2026.
- **Code_Aster**: The structural code of EDF in France dates from 1989 and became free software in 2001 [^47]. Its core is still Fortran, with Python on top: GitLab counts 57.8% of the code as Fortran and 25.0% as Python [^48].
- **Elmer**: The open-source multiphysics code from CSC in Finland started in 1995, and in 2015 about three quarters of its code was Fortran [^4]. And today? Its GitHub repository is still active, and GitHub counts 73.6% of the code as Fortran [^33].
- **CalculiX**: Two engineers at MTU Aero Engines in Munich started it in 1998, with input files based on the ABAQUS format [^36]. I counted the files in the source of its solver (version 2.24): 987 in Fortran and 190 in C, so about three quarters of its lines are Fortran too.

NASA even put the source code of NASTRAN-95 on GitHub in 2015, and GitHub counts 99.7% of the code as Fortran [^5]. I also wrote my PhD routines in Fortran 90. Then I had to translate them to JavaScript, but that is another story [^6].

---

## C++ arrives

In the 1990s, new finite element codes started to use C++.

- **FreeFEM**: Its first version, MacFem (1987), was written in Pascal. In 1992 it was rewritten in C++ and named FreeFem, and today FreeFEM is both a program and its own language for writing partial differential equations (PDEs) [^37].
- **Netgen/NGSolve**: Joachim Schöberl published the Netgen mesh generator in 1997 [^49]. NGSolve, the finite element library built on top of it, is mostly C++ with a Python interface: GitHub counts 87.7% of the code as C++ and 7.5% as Python [^50].
- **OpenSees**: The standard open-source code for earthquake engineering. Frank McKenna started writing the code in 1995, and it has been "under development by PEER since 1998" [^51]. It is "primarily written in C++", and users script it in Tcl or Python [^52].
- **deal.II**: The rewrite of the DEAL library started in late 1997 at the University of Heidelberg. It is a C++ toolbox: it gives you the pieces, and you write the program [^7].
- **libMesh**: A C++ library, first created at the University of Texas at Austin in March 2002 [^24].
- **COMSOL**: Have you heard of FEMLAB? It is the old name of COMSOL Multiphysics. The first versions, in 1998 and 2001, ran as MATLAB toolboxes [^26]. FEMLAB 3.0, announced at the end of 2003, was rewritten in C++ and Java and could run without MATLAB [^26] [^31]. In 2005 it was renamed COMSOL Multiphysics [^27]. Today MATLAB is only one of the ways to script it, next to Java [^32].
- **MOOSE**: The C++ framework of Idaho National Laboratory, first released in 2008 [^25]. It uses libMesh for the mesh, the finite elements and the linear algebra [^8].
- **MFEM**: A "lightweight, flexible and scalable C++ library" from Lawrence Livermore National Laboratory. Its first open-source release was in 2010, version 1.2 (2011) added MPI parallelism, and version 4.0 (2019) added GPU support [^35].

---

## New languages arrive

In the 2000s and 2010s, the big change was not a new language for the solver. It was a new language for the user.

The FEniCS Project, started in 2003 [^28], is the best example. You write the weak form of your PDE in UFL, a language embedded in Python. A form compiler then generates low-level C++ code, which the DOLFIN library uses to assemble and solve the system [^10]. Firedrake (2016) uses the same UFL language with a different implementation [^29]. And scikit-fem (2017) does the assembly in plain Python, with no compiled code, and gives you SciPy sparse matrices [^30].

This is the "two-language" approach: a friendly language on top, a fast language underneath. Julia tries to remove the second language. Gridap, for example, is a finite element library written only in Julia, and its authors report assembly times comparable to FEniCS [^11].

Rust is the newest guest, and the first finite element codes in Rust have started to appear. fenris (2021) comes from the Interactive Computer Graphics group of RWTH Aachen, with "a special emphasis on solid mechanics in computer graphics". Its README says that it is "not recommended for general usage" (as of 2021) [^22]. FERS (first released in 2024) now has a calculation engine in Rust and a Python package on top, for 3D frames, trusses and plates with Eurocode 3 checks [^23]. So the two-language idea is still alive, only with Rust underneath instead of C++. And in October 2026 came FieldCraft, a complete finite element application in pure Rust, more on it below [^57].

And then there is JavaScript. FEAScript started in 2023 for a simple reason: the browser is already on every computer, so the user installs nothing. Is JavaScript fast enough? I have written about it before, and the short answer is "more than you think" [^12].

![Timeline of a selection of finite element codes by language, from NASTRAN in Fortran in 1968 to FieldCraft in Rust in 2026, with era bars for the Fortran years, C++, new languages and AI agents](/assets/images/2026-12-21-fem-languages/timeline.svg)

_A selection of finite element codes by year of first release (or first paper) and language. The sources are in the references below. The bars on top mark the eras of this post: each one starts with the first code in a new language (C++ in 1992, Python in 2012) or, for AI agents, in 2023. Older languages did not stop; Fortran codes are still alive today._

Look at the pattern. Every step brought the language closer to the person who writes the model: from punched-card Fortran, to C++ classes, to a few lines of Python. So what is the next step?

---

## And now: AI

The next language might be... plain English. Here is what is changing, in four parts.

### 1. AI translates the old code

In 2023, a report from Los Alamos National Laboratory looked at the risks of relying on Fortran for its mission-critical codes into the late 2030s. Two of its findings: codes that rely on Fortran will likely "have poor performance for GPU technologies", and it is "very likely" that the lab will be unable to staff Fortran projects with top-rate computer scientists and engineers [^13].

So the labs started to test large language models (LLMs) as translators. A Los Alamos team studied LLM-assisted translation of Fortran to C++, and measured how often the result compiles and how close its output is to the original [^14]. Other teams built agents that translate, compile, run, test and fix the code in a loop [^15]. It is still early. The Los Alamos paper notes that very few studies exist, "primarily due to a lack of quality training data sets". But the direction is clear: the old Fortran may not be rewritten by hand for much longer.

### 2. AI writes the model

In 2023, MechAgents showed a team of GPT-4 agents that could write, run and correct FEniCS code for classical elasticity problems [^16]. In 2025, FeaGPT (University of Stuttgart) went one step further: from a request in plain language to the geometry, a Gmsh mesh and a CalculiX simulation, tested on turbocharger blades at 110,000 rpm [^53].

Then came the benchmarks. FEABench (Google Research and Harvard, 2025) gave LLM agents 15 verified problems to solve through the COMSOL API. The best agent wrote API code that runs 88% of the time. But running is not solving. Only one answer landed within 10% of the right value, and the authors show that it was a coincidence: the agent returned 20 °C, a COMSOL default, where the answer was 18.3 °C. An agent that wrote everything from scratch in Python got four of the 15 problems within 10% [^17].

A year later, a study of coding agents on nine simulation benchmark suites found something interesting. A strong LLM in a general coding-agent loop (edit files, run commands, read the errors) matched or beat specialized multi-agent systems. On FoamBench (110 OpenFOAM cases, checked against reference fields), one mesh call plus one solver call already solved 71.8% of the cases. Letting the agent read the errors and try again raised this to 96.4% [^18].

![Bar chart of AI agent results: in FEABench 88% of the API code runs, but only one of 15 COMSOL answers and four of 15 Python answers are within 10%; in FoamBench 71.8% of cases succeed with no repair round and 96.4% with repair rounds](/assets/images/2026-12-21-fem-languages/agents.svg)

_Results from two published benchmarks. They measure different things, so compare the bars within each benchmark, not across._

### 3. The software follows

The big software companies are moving too. COMSOL Multiphysics 6.3 added a chatbot window that generates and debugs COMSOL API code. COMSOL Multiphysics v2027, out in December 2026, comes with an MCP (Model Context Protocol) server that "supports the entire modeling and simulation workflow, including geometry creation, meshing, physics setup, solving, visualization, and results analysis" [^19]. Ansys offers AnsysGPT, an assistant that answers questions on its products, physics and engineering, and SimAI, which builds AI models from your old simulation data [^20].

Small projects are not waiting either. FERS lists a JSON command-line interface, an MCP server and an agent skill next to its Python package, so the first user of the solver may be an agent, not a person [^23]. The newest example goes further. In October 2026, the team behind SolidCraft, an open-source parametric CAD program with an MCP server built in (over 22,000 GitHub stars by December) [^54], released FieldCraft: an open-source finite element application with tetrahedral and hexahedral meshing and its own implicit, explicit, thermal and lattice Boltzmann solvers. The desktop app, the command line and AI agents (over MCP) "drive the same commands". Its README shows an AI agent meshing and solving a steel I-beam with a 1 kN tip load, then checking the tip deflection against beam theory with shear: 0.176 mm against 0.177 mm [^57]. An agent that checks its own answer against theory: that is exactly the habit we want. And here is a detail I like: FERS, SolidCraft and FieldCraft are all written in Rust.

### 4. AI replaces the solver?

There is another way to use AI. Train a model on many old simulations, and let it predict new results without running the full simulation. This is a surrogate model, and Ansys SimAI, above, is one of them. But how do you know when to trust it?

This is the question NAFEMS is working on now. On 28 October 2026 in Munich, NAFEMS and Rescale launched AIPhysics.org, an open benchmark for AI surrogates in engineering simulation. It has 11 benchmark problems, among them the NAFEMS plate with a hole and a car crash model built from OpenRadioss, and part of the evaluation data is kept out of training, so the models are tested blind [^55] [^56]. NAFEMS is also forming an Agentic AI working group, with benchmarks and evaluation frameworks as its first focus. And the interest is growing fast: AI went from 2.4% of the talks at the NAFEMS World Congress in 2017 to 20.2% in 2025, and 35% of the authors for 2027 tagged their abstracts with AI or machine learning [^56].

![Bar chart of the share of NAFEMS World Congress presentations about AI: 2.4% in 2017, 4.9% in 2019, 10.8% in 2021, 12.5% in 2023, 20.2% in 2025, and 35% of submitted abstracts with an AI/ML tag for 2027](/assets/images/2026-12-21-fem-languages/nafems.svg)

_Share of NAFEMS World Congress presentations about AI. The 2027 bar is a different measure: the share of authors who tagged their submitted abstract with AI or machine learning. Data from NAFEMS [^56]._

---

## So what changes for us?

I see three lessons, and they are not the ones I expected.

**The language of the solver matters less to the user.** If an agent writes the input, the user may never see Fortran, C++ or JavaScript. What the user types becomes a sentence.

**The interface matters more.** Agents work well with text: clear APIs, readable input files, good documentation. (Remember the OpenFOAM users who preferred text files over the FoamX GUI? [^21]) And the FoamBench result says that the error message is part of the interface. An agent that can run the model, read a clear error and try again does much better than one that has only one shot.

**Checking the result matters most.** "The code runs" is not "the answer is right". In FEABench, 88% of the code ran, but not one COMSOL answer was really right. Someone still needs validated solvers, benchmarks with known answers and an engineer who looks at the result and asks: does this make sense? NAFEMS puts the open question plainly: "How do we establish confidence in 'black box' models and rigorously validate data-driven predictions?" [^56]

For FEAScript, this is a good fit. It runs wherever JavaScript runs, so an agent can run a model in a browser or in Node.js with nothing to install. Its errors are written to be read, by people and machines. The documentation already has an [llms.txt](https://docs.feascript.com/llms.txt) for AI assistants, and we are building an MCP server, feascript-mcp, so assistants can set up and solve models directly. And every result we publish is checked against reference solutions, because in the age of AI, verification is the part you cannot skip.

---

## Conclusions

From Fortran in the 1960s to C++, Python, Julia, Rust and JavaScript, each new language brought finite elements closer to the people who use them. AI is the next step on the same road: the user describes the problem, and an agent writes the code.

But the physics did not change. The stiffness matrix still has to be assembled, the system still has to be solved, and someone still has to check the answer. Maybe the most important "language" of the next decade is not a programming language at all. It is the one we use to verify.

---

## Resources

Want to try FEAScript?
Visit the [tutorials](https://feascript.com/) and run a model in your browser.

Want to follow the AI work and the next releases?
Join the [mailing list](https://feascript.com/#maillist) or tell us what you think on [Discord](https://discord.gg/3DVjNcuW4f).

Want to support the project?
Give a star on [GitHub](https://github.com/FEAScript/FEAScript-core).

---

## References

[^1]: NAFEMS. "Analysis Origins: MSC and NASTRAN." [https://www.nafems.org/blog/posts/analysis-origins-msc-and-nastran/](https://www.nafems.org/blog/posts/analysis-origins-msc-and-nastran/). See also Wikipedia. "Nastran." [https://en.wikipedia.org/wiki/Nastran](https://en.wikipedia.org/wiki/Nastran).
[^2]: Wikipedia. "Ansys." [https://en.wikipedia.org/wiki/Ansys](https://en.wikipedia.org/wiki/Ansys).
[^3]: NAFEMS. "Analysis Origins: Abaqus." [https://nafems.org/blog/posts/analysis-origins-abaqus](https://nafems.org/blog/posts/analysis-origins-abaqus).
[^4]: CSC – IT Center for Science. "Elmer: Open Source Finite Element Software for Multiphysical Problems." Elmer course slides, June 2017. [https://mirrors.nic.funet.fi/index/elmer/courses/course_june2017/SlidePresentations/1-ElmerIntro.pdf](https://mirrors.nic.funet.fi/index/elmer/courses/course_june2017/SlidePresentations/1-ElmerIntro.pdf).
[^5]: NASA. "NASTRAN-95." GitHub, 2015. [https://github.com/nasa/NASTRAN-95](https://github.com/nasa/NASTRAN-95). Language breakdown by GitHub, checked on 21 December 2026.
[^6]: N. Chamakos. "From Engineer to Developer: Building FEAScript for Browser-Based FEM." FEAScript blog, 15 November 2025. [https://blog.feascript.com/opinion/2025/11/15/from-engineer-to-developer-building-feascript-for-browser-based-fem.html](/opinion/2025/11/15/from-engineer-to-developer-building-feascript-for-browser-based-fem.html).
[^7]: D. Arndt et al. "The deal.II finite element library: Design, features, and insights." Computers & Mathematics with Applications 81, 407–422, 2021. [https://arxiv.org/abs/1910.13247](https://arxiv.org/abs/1910.13247).
[^8]: J. W. Peterson, A. D. Lindsay and F. Kong. "Overview of the incompressible Navier–Stokes simulation capabilities in the MOOSE framework." Advances in Engineering Software 119, 68–92, 2018. [https://arxiv.org/abs/1710.08898](https://arxiv.org/abs/1710.08898).
[^10]: M. S. Alnæs, A. Logg, K. B. Ølgaard, M. E. Rognes and G. N. Wells. "Unified Form Language: A domain-specific language for weak formulations of partial differential equations." ACM Transactions on Mathematical Software 40(2), 2014; preprint 2012. [https://arxiv.org/abs/1211.4047](https://arxiv.org/abs/1211.4047).
[^11]: F. Verdugo and S. Badia. "The software design of Gridap: A Finite Element package based on the Julia JIT compiler." Computer Physics Communications 276, 108341, 2022. [https://arxiv.org/abs/2109.12818](https://arxiv.org/abs/2109.12818). First release (v0.2.0) on 1 July 2019: [https://github.com/gridap/Gridap.jl/releases](https://github.com/gridap/Gridap.jl/releases).
[^12]: N. Chamakos. "JavaScript for Scientific Computations: Oxymoron or a Real Possibility?" FEAScript blog, 4 April 2025. [https://blog.feascript.com/opinion/2025/04/04/javascript-for-scientific-computations.html](/opinion/2025/04/04/javascript-for-scientific-computations.html).
[^13]: G. Shipman and T. Randles. "An evaluation of risks associated with relying on Fortran for mission critical codes for the next 15 years." Los Alamos National Laboratory, LA-UR-23-23992, 2023. [https://www.osti.gov/servlets/purl/1970284](https://www.osti.gov/servlets/purl/1970284).
[^14]: N. R. Ranasinghe et al. "LLM-Assisted Translation of Legacy FORTRAN Codes to C++: A Cross-Platform Study." Proceedings of the 1st Workshop on AI and Scientific Discovery, 58–69, 2025. [https://arxiv.org/abs/2504.15424](https://arxiv.org/abs/2504.15424).
[^15]: L. Chen et al. "Fortran2CPP: Automating Fortran-to-C++ Translation using LLMs via Multi-Turn Dialogue and Dual-Agent Integration." Preprint, 2024. [https://arxiv.org/abs/2412.19770](https://arxiv.org/abs/2412.19770).
[^16]: B. Ni and M. J. Buehler. "MechAgents: Large language model multi-agent collaborations can solve mechanics problems, generate new data, and integrate knowledge." Extreme Mechanics Letters 67, 102131, 2024; preprint 2023. [https://arxiv.org/abs/2311.08166](https://arxiv.org/abs/2311.08166).
[^17]: N. Mudur et al. "FEABench: Evaluating Language Models on Multiphysics Reasoning Ability." Preprint, 2025. [https://arxiv.org/abs/2504.06260](https://arxiv.org/abs/2504.06260).
[^18]: J. Shi and T. Zhang. "What Do CAE Simulation Agents Really Need Beyond a Generic Harness?" Preprint, 2026. [https://arxiv.org/abs/2609.03718](https://arxiv.org/abs/2609.03718).
[^19]: COMSOL. "COMSOL Multiphysics 6.3: Application Builder Updates." [https://www.comsol.com/release/6.3/application-builder](https://www.comsol.com/release/6.3/application-builder). COMSOL. "COMSOL Multiphysics v2027: COMSOL Desktop Updates." [https://www.comsol.com/release/v2027/comsol-desktop](https://www.comsol.com/release/v2027/comsol-desktop). audioXpress. "COMSOL Multiphysics Version 2027 Is Now Live." 9 December 2026. [https://audioxpress.com/news/comsol-multiphysics-version-2027-is-now-live-delivering-system-level-modeling-agentic-ai-and-a-major-acoustics-module-update](https://audioxpress.com/news/comsol-multiphysics-version-2027-is-now-live-delivering-system-level-modeling-agentic-ai-and-a-major-acoustics-module-update).
[^20]: Ansys (part of Synopsys). "AI at Ansys." [https://ansys.synopsys.com/ai](https://ansys.synopsys.com/ai). Ansys (part of Synopsys). "Ansys SimAI." [https://ansys.synopsys.com/products/simai](https://ansys.synopsys.com/products/simai). The page describes SimAI as "learning from your legacy simulation data".
[^21]: N. Chamakos. "FEMail from FEAScript (July 2026)." FEAScript blog, 7 July 2026. [https://blog.feascript.com/news/2026/07/07/femail-from-feascript-july-2026.html](/news/2026/07/07/femail-from-feascript-july-2026.html).
[^22]: Interactive Computer Graphics, RWTH Aachen University. "fenris." GitHub. [https://github.com/InteractiveComputerGraphics/fenris](https://github.com/InteractiveComputerGraphics/fenris). First release on crates.io on 6 April 2021: [https://crates.io/crates/fenris](https://crates.io/crates/fenris). The group's website: [https://animation.rwth-aachen.de/](https://animation.rwth-aachen.de/).
[^23]: J. Hermsen. "FERS." PyPI, first released on 22 August 2024. [https://pypi.org/project/FERS/](https://pypi.org/project/FERS/). J. Hermsen. "fers_calculations" (the calculation engine in Rust). PyPI, first released on 4 January 2025. [https://pypi.org/project/fers_calculations/](https://pypi.org/project/fers_calculations/).
[^24]: libMesh. "libMesh." [https://libmesh.github.io](https://libmesh.github.io).
[^25]: Wikipedia. "MOOSE (software)." [https://en.wikipedia.org/wiki/MOOSE_%28software%29](https://en.wikipedia.org/wiki/MOOSE_%28software%29).
[^26]: Scientific Computing World. "Widening finite element bounds." [https://scientific-computing.com/feature/widening-finite-element-bounds](https://scientific-computing.com/feature/widening-finite-element-bounds).
[^27]: Digital Engineering. "FEMLAB Changes Name and Adds New Features in the Process." 1 August 2005. [https://digitalengineering247.com/article/femlab-changes-name-and-adds-new-features-in-the-process](https://digitalengineering247.com/article/femlab-changes-name-and-adds-new-features-in-the-process).
[^28]: Wikipedia. "FEniCS Project." [https://en.wikipedia.org/wiki/FEniCS_Project](https://en.wikipedia.org/wiki/FEniCS_Project).
[^29]: F. Rathgeber et al. "Firedrake: automating the finite element method by composing abstractions." ACM Transactions on Mathematical Software 43(3), 2016. [https://arxiv.org/abs/1501.01809](https://arxiv.org/abs/1501.01809).
[^30]: T. Gustafsson and G. D. McBain. "scikit-fem: A Python package for finite element assembly." Journal of Open Source Software 5(52), 2020. [https://doi.org/10.21105/joss.02369](https://doi.org/10.21105/joss.02369). First release (0.1.0) on PyPI on 25 December 2017: [https://pypi.org/project/scikit-fem/](https://pypi.org/project/scikit-fem/).
[^31]: Machine Design. "Multidiscipline analyses made easier." 11 December 2003. [https://www.machinedesign.com/archive/multidiscipline-analyses-made-easier](https://www.machinedesign.com/archive/multidiscipline-analyses-made-easier). It quotes a COMSOL developer: "V3 is written in C++ and Java."
[^32]: COMSOL. "About COMSOL Multiphysics." COMSOL Multiphysics 6.4 documentation. [https://doc.comsol.com/6.4/doc/com.comsol.help.comsol/comsol_ref_introduction.17.02.html](https://doc.comsol.com/6.4/doc/com.comsol.help.comsol/comsol_ref_introduction.17.02.html).
[^33]: ElmerCSC. "elmerfem." GitHub. [https://github.com/ElmerCSC/elmerfem](https://github.com/ElmerCSC/elmerfem). Language breakdown by GitHub, checked on 21 December 2026.
[^34]: Ansys. "Programmer's Reference." Mechanical APDL 2025 R2 documentation. [https://ansyshelp.ansys.com/public/views/secured/corp/v252/en/ans_prog/Hlp_pma_pref.html](https://ansyshelp.ansys.com/public/views/secured/corp/v252/en/ans_prog/Hlp_pma_pref.html).
[^35]: R. Anderson et al. "MFEM: A modular finite element methods library." Computers & Mathematics with Applications 81, 42–74, 2021. [https://arxiv.org/abs/1911.09220](https://arxiv.org/abs/1911.09220). See also [https://mfem.org](https://mfem.org) and [https://github.com/mfem/mfem](https://github.com/mfem/mfem).
[^36]: G. Dhondt and K. Wittig. "CalculiX." [https://www.calculix.de/](https://www.calculix.de/). Solver source code, version 2.24, files counted on 21 December 2026: [http://www.dhondt.de/ccx_2.24.src.tar.bz2](http://www.dhondt.de/ccx_2.24.src.tar.bz2).
[^37]: Wikipedia. "FreeFem++." [https://en.wikipedia.org/wiki/FreeFem%2B%2B](https://en.wikipedia.org/wiki/FreeFem%2B%2B). F. Hecht. "New development in FreeFem++." Journal of Numerical Mathematics 20(3–4), 251–266, 2012. [https://doi.org/10.1515/jnum-2012-0013](https://doi.org/10.1515/jnum-2012-0013).
[^38]: Wikipedia. "MSC Marc." [https://en.wikipedia.org/wiki/MSC_Marc](https://en.wikipedia.org/wiki/MSC_Marc).
[^39]: E. Hulst. "An Overview of the MARC General Purpose Finite Element Program." In C. A. Brebbia (ed.), Finite Element Systems, Springer, 1982. [https://doi.org/10.1007/978-3-662-07229-5_17](https://doi.org/10.1007/978-3-662-07229-5_17).
[^40]: Wikipedia. "ADINA." [https://en.wikipedia.org/wiki/ADINA](https://en.wikipedia.org/wiki/ADINA).
[^41]: K. J. Bathe, S. Bolourchi, S. Ramaswamy and M. D. Snyder. "Some computational capabilities for nonlinear finite element analysis." Nuclear Engineering and Design 46, 429–455, 1978. [https://web.mit.edu/kjb/www/Publications_Prior_to_1998/Some_Computational_Capabilities_for_Nonlinear_Finite_Element_Analysis.pdf](https://web.mit.edu/kjb/www/Publications_Prior_to_1998/Some_Computational_Capabilities_for_Nonlinear_Finite_Element_Analysis.pdf).
[^42]: D. J. Benson. "The History of LS-DYNA." [https://www.d3view.com/wp-content/uploads/2007/06/benson.pdf](https://www.d3view.com/wp-content/uploads/2007/06/benson.pdf).
[^43]: J. O. Hallquist. "Preliminary user's manuals for DYNA3D and DYNAP." Lawrence Livermore Laboratory, UCID-17268 Rev. 1, 1979. [https://www.osti.gov/servlets/purl/5851407](https://www.osti.gov/servlets/purl/5851407).
[^44]: F. Arnaudeau. "Radioss 27 years." Altair, 2013. [https://speakerdeck.com/altairhyperworks/radioss-27-years-francis-arnaudeau-altair](https://speakerdeck.com/altairhyperworks/radioss-27-years-francis-arnaudeau-altair). See also Wikipedia. "Radioss." [https://en.wikipedia.org/wiki/Radioss](https://en.wikipedia.org/wiki/Radioss).
[^45]: S. Rudra. "Siemens Abruptly Takes Down OpenRadioss, But a Fork is Already Live." It's FOSS, 5 October 2026. [https://itsfoss.com/news/siemens-openradioss-fork/](https://itsfoss.com/news/siemens-openradioss-fork/).
[^46]: OpenCourant. "OpenCourant." GitHub. [https://github.com/OpenCourant/OpenCourant](https://github.com/OpenCourant/OpenCourant). Language breakdown by GitHub, checked on 21 December 2026.
[^47]: EDF. "Copyright." Code_Aster documentation (© 1989–2026 EDF). [https://codeaster.readthedocs.io/en/latest/copyright.html](https://codeaster.readthedocs.io/en/latest/copyright.html). LinuxFr. "EDF libère son Code_Aster sous licence GPL." 9 October 2001. [https://linuxfr.org/news/edf-libere-son-code_aster-sous-licence-gpl](https://linuxfr.org/news/edf-libere-son-code_aster-sous-licence-gpl).
[^48]: EDF. "Code_Aster source." GitLab. [https://gitlab.com/codeaster/src](https://gitlab.com/codeaster/src). Language breakdown by GitLab, checked on 21 December 2026.
[^49]: J. Schöberl. "NETGEN – An advancing front 2D/3D-mesh generator based on abstract rules." Computing and Visualization in Science 1, 41–52, 1997. [https://doi.org/10.1007/s007910050004](https://doi.org/10.1007/s007910050004).
[^50]: NGSolve. "NGSolve." GitHub. [https://github.com/NGSolve/ngsolve](https://github.com/NGSolve/ngsolve). Language breakdown by GitHub, checked on 21 December 2026.
[^51]: F. McKenna. "OpenSees Workshop." Slides. [https://opensees.berkeley.edu/OpenSees/workshops/OpenSeesWorkshop.pdf](https://opensees.berkeley.edu/OpenSees/workshops/OpenSeesWorkshop.pdf).
[^52]: Wikipedia. "OpenSees." [https://en.wikipedia.org/wiki/OpenSees](https://en.wikipedia.org/wiki/OpenSees).
[^53]: Y. Qi, R. Xu and X. Chu. "FeaGPT: an End-to-End agentic-AI for Finite Element Analysis." Preprint, 2025. [https://arxiv.org/abs/2510.21993](https://arxiv.org/abs/2510.21993).
[^54]: Tangency Labs. "SolidCraft." GitHub, created 7 October 2026. [https://github.com/tangency-labs/solidcraft](https://github.com/tangency-labs/solidcraft). Stars and languages checked on 21 December 2026.
[^55]: AIPhysics.org. "Problems." [https://www.aiphysics.org/](https://www.aiphysics.org/). AIPhysics.org. "About." [https://www.aiphysics.org/about](https://www.aiphysics.org/about). Both checked on 21 December 2026.
[^56]: NAFEMS. "AI at NAFEMS." [https://www.nafems.org/ai-at-nafems/](https://www.nafems.org/ai-at-nafems/). Checked on 21 December 2026. The congress percentages are from the chart on that page.
[^57]: Tangency Labs. "FieldCraft." GitHub, created 13 October 2026. [https://github.com/tangency-labs/fieldcraft](https://github.com/tangency-labs/fieldcraft). README, stars and languages checked on 21 December 2026.
