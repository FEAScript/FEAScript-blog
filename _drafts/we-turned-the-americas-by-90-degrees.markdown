---
layout: post
title: "We Turned the Americas by 90 Degrees"
date: 2027-01-15
categories: [Applications]
tags: [FEAScript, FEM, Eikonal Equation, JavaScript, Numerical Methods, History]
mathjax: true
---

<!-- DRAFT. The date is a placeholder.
     TODO:
     - The numbers come from the private repository guns-germs-and-steel-simulation (experiments/feascript.js, results/feascript.json,
       tests/front-fem.test.js, tests/feascript-continents.test.js). Decide whether to publish the code, or a small example, with this post
     - FEAScript version: 0.5.0, "lite" build, commit d253a4e
     - Add the browser version of the model to the tutorials? -->

<script id="MathJax-script" async src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js"></script>

What happens if you take North and South America, turn them by 90 degrees, and let farming start again in Peru?

Farmers reach the average place about 2,000 years earlier. We know this because we asked a solver that was made for something else: metal that solidifies.

---

## The Question

In *Guns, Germs, and Steel*, Jared Diamond argues that the shape of a continent matters [^1]. Eurasia is wide from east to west. The Americas are long from north to south. A crop that moves along a latitude keeps its day length and its seasons. A crop that moves across latitudes has to adapt. So farming should spread fast in Eurasia and slowly in the Americas.

It is an idea about geometry. And geometry is something that a finite element library can test: keep the climate where it is, turn the continent, and solve again.

---

## Farmers and Molten Metal

FEAScript has a front propagation model. We wrote about it in [an earlier post](/tutorial/2025/06/15/eikonal-equation.html), with a solidification front as the example. It solves the eikonal equation

$$|\nabla t| = \frac{1}{F}$$

where \\(t\\) is the time when the front arrives and \\(F\\) is its speed. In a casting, the front is the edge of the solid metal. Here, it is the edge of the farmed land. The equation does not know the difference.

This is not a new way to look at farming. In 1971, Ammerman and Cavalli-Sforza measured the spread of early farming in Europe and found a steady rate, about 1 km per year [^2]. We use the same speed, along a latitude.

---

## One Trick, No New Code

There is a problem. Our farmers should be slower from north to south, by a factor \\(\kappa\\). Then the equation is

$$\left(\frac{\partial t}{\partial x}\right)^2 + \frac{1}{\kappa^2}\left(\frac{\partial t}{\partial y}\right)^2 = 1$$

and FEAScript cannot solve it. It knows only fronts with the same speed in every direction.

We could change the solver. Or we could change the map. Stretch it by \\(\kappa\\) from south to north, with \\(X = x\\) and \\(Y = \kappa y\\), and the equation becomes

$$\left(\frac{\partial t}{\partial X}\right)^2 + \left(\frac{\partial t}{\partial Y}\right)^2 = 1$$

This one FEAScript can solve. So we solve it on the stretched continent and then press the map back to its real shape. A slow direction is the same thing as a long direction.

There is a small gift too. The mesh is made on the stretched map, so on the real map it is finer from north to south, exactly where the front is slow.

---

## The Model

This is all of it:

```javascript
const model = new FEAScriptModel();

model.setModelConfig("frontPropagation", { solver: { method: "frontal" } });
model.setGeometry({
  shape: { name: "coast", points: coast }, // turned and stretched
  holes: [{ name: "origin", points: disk }],
});
model.setMeshConfig({ elements: "triangles", elementOrder: "linear", size: 0.35 });

model.addBoundaryCondition("coast", { type: "zeroGradient" });
model.addBoundaryCondition("origin", { type: "constantValue", value: 0.07 });

const { fields, mesh } = model.solve(); // fields.u is the arrival time
```

Lengths are in units of 1,000 km. The origin is a small disk and not a point, because the solution has the tip of a cone there. The real mesh is also finer around the origin and in Panama, where a whole continent has to pass through a gap that is much smaller than an ordinary element.

The coasts come from Natural Earth [^3], simplified. There are no mountains, no deserts and no boats.

---

## Can We Trust It?

We checked it in three ways.

**Against an exact solution.** On a rectangle of 8,000 by 4,000 km, with the origin in the center, the exact time is known.

| Linear triangles, \\(\kappa = 3\\) | Nodes | Mean error |
| --- | --- | --- |
| Size 0.5 | 749 | 1.7% |
| Size 0.25 | 2,814 | 0.8% |

Half the size, half the error. That is what we expect, because the method adds a little viscosity in proportion to the element size.

**Against another method.** A fast sweeping solver on a regular grid shares no code with FEAScript. On the real continents, the two agree within 0.3 to 1.8%.

**Against common sense.** If \\(\kappa = 1\\), all directions are the same, and turning the continent must change nothing. It changed the mean arrival time by 0.01%.

---

## The Result

![Two maps of the Americas with bands of arrival time from northern Peru. As they are, the mean arrival time is 10,600 years and most of North America is reached after more than 12,000 years. Turned by 90 degrees, the mean is 8,600 years.](/assets/images/2027-01-15-turned-continent/americas.png)

_Years until farming arrives from northern Peru (white dot), if crossing latitudes is 2.5 times slower (\\(\kappa = 2.5\\)). Left: the real position. Right: the same land, turned by 90 degrees._

We did it for four places where farming began:

| Farming starts in | Mean arrival, real position | Turned by 90° | Change |
| --- | --- | --- | --- |
| Northern Peru | 10,600 years | 8,600 years | −19% |
| Southwest Mexico | 9,300 | 7,900 | −14% |
| Southwest Asia | 6,800 | 8,100 | +20% |
| Northern China | 8,900 | 14,300 | +61% |

So the geometry agrees with Diamond. The Americas lie badly for farmers, and Africa and Eurasia lie well.

But look at the condition: *if* crossing latitudes is 2.5 times slower. We chose that number, and nobody knows the real one. When we fitted the same kind of front to dates of early farming in Europe, the best value was 1.2, with a range from 0.7 to 2.5. At 1.2, the turn in Peru is worth only 4%. The shape of the argument is right. Its size is still open.

---

## What Did Not Work

- **Newton's method did not converge on every mesh.** The picture on the right is an example: it failed with coarser elements and worked with size 0.25. Our script simply tries another size. That is a patch, not a solution.
- **The iterative solver failed on the finer meshes.** We used the frontal solver, which is slower but more reliable. The left map took 1.3 seconds and the right one 8.4, with the failed attempts.
- **The coast is not exact.** A zero gradient is not the right condition where a front meets the coast at an angle. On the rectangle it did little harm, but we watch it with a test.
- **The speed is the same everywhere.** FEAScript cannot yet use a speed that depends on the position, \\(F(x, y)\\). For farmers, that means no deserts and no mountains. For metal, it means no uneven cooling. It is the same missing feature, and now it has two reasons to exist.

---

## Why We Like This Example

Nobody planned FEAScript for archaeology. But an equation does not belong to a field. The same few lines describe the edge of solid metal, the first arrival of a seismic wave, and a farmer who plants the next field a little further away.

And sometimes the easiest way to give a solver a new feature is to leave the solver alone, and stretch the world.

---

## References

[^1]: J. Diamond. "Guns, Germs, and Steel: The Fates of Human Societies." W. W. Norton, 1997.

[^2]: A. J. Ammerman, L. L. Cavalli-Sforza. "Measuring the rate of spread of early farming in Europe." Man, 6.4 (1971): 674-688.

[^3]: [Natural Earth](https://www.naturalearthdata.com/), 1:50m land. Public domain.
