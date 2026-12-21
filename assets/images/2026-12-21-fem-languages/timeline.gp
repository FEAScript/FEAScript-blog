# Timeline of a selection of finite element codes, one row per code, sorted by year.
# The dot color and the label give the language. The gold band marks the years when AI agents
# started to write and run simulations (2023 on).
# Run: gnuplot timeline.gp  (writes timeline.svg next to this script)
# The SVG font list falls back to sans-serif when Roboto is not installed (see the sed line at the end).
# Preview as PNG: gnuplot -e "png=1" timeline.gp
if (exists("png")) {
    set terminal pngcairo size 800,970 font "Roboto,14" background "#ffffff"
    set output "timeline.png"
} else {
    set terminal svg size 800,970 font "Roboto,15" background "#ffffff"
    set output "timeline.svg"
}

ink  = "#1d1d1d"
grey = "#8c8a82"

# lane in timeline.dat: 1 Fortran, 2 C++, 3 Python, 4 Julia, 5 Rust, 6 JavaScript
lang(n) = word("Fortran C++ Python Julia Rust JavaScript", int(n))
# GitHub's language colors (github-linguist, lib/linguist/languages.yml, read on 2026-12-21):
# Fortran #4d41b1, C++ #f34b7d, Python #3572A5, Julia #a270ba, Rust #dea584, JavaScript #f1e05a.
# Pale colors (JavaScript, Rust) get a thin dark outline on every dot.
color(n) = (n==1) ? 0x4d41b1 : (n==2) ? 0xf34b7d : (n==3) ? 0x3572A5 : (n==4) ? 0xa270ba : (n==5) ? 0xdea584 : 0xf1e05a

# Rows sorted by year, oldest at the top.
data = "< grep -v '^#' timeline.dat | sort -n -k1,1"
rows = 25

set border 1 lc rgb grey
set xrange [1962:2030]
set yrange [-rows:1.6]
set xtics 1970,10,2020 nomirror out tc rgb ink
unset ytics
set grid xtics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Year of first release or first paper (sources in the references)" tc rgb ink
set title "Languages of new finite element codes" tc rgb ink font "Roboto,19"
unset key
# Legend: one entry per language, drawn by hand in the empty lower-left corner so the dots keep their outline.
set object 2 rect from graph 0.03, graph 0.17 to graph 0.25, graph 0.43 front fc rgb "#ffffff" fs solid 1.0 border lc rgb "#e6e2d6"
do for [n=1:6] {
    set object 10+n circle at graph 0.06, graph 0.43-0.037*n size char 0.6 front fc rgb color(n) fs solid 1.0 border lc rgb ink lw 0.8
    set label 10+n lang(n) at graph 0.09, graph 0.43-0.037*n left front tc rgb ink
}

# Era strip on top, one bar per section of the blog post. Each era starts where its first code appears in
# this chart: C++ with FreeFEM (1992), the new languages with FEniCS UFL (2012), AI agents with MechAgents (2023).
# The bars mark which language was new at the time; older languages did not stop.
era(i) = word("1962 1992 2012 2023 2030", i)
eraname(i) = (i==1) ? "The Fortran years" : (i==2) ? "C++ arrives" : (i==3) ? "New languages" : "AI agents"
erafill(i) = (i==1) ? "#e4e1f4" : (i==2) ? "#fde0e8" : (i==3) ? "#dde8f3" : "#f6efd9"
do for [i=1:4] {
    set object 20+i rect from real(era(i))+0.15, 0.35 to real(era(i+1))-0.15, 1.35 fc rgb erafill(i) fs solid 1.0 noborder front
    set label 20+i eraname(i) at (real(era(i))+real(era(i+1)))/2, 0.85 center front tc rgb ink font "Roboto,14"
}
# The AI band continues down through the rows.
set object 1 rect from 2023, -rows to 2030, 0.2 behind fc rgb "#f6efd9" fs solid 1.0 noborder

# Labels sit right of the dot for older codes and left of it for newer ones, so none leaves the plot.
plot data using 1:(-$0-0.5):(0.55):(color($2)) with circles fillcolor rgb variable fs solid 1.0 border lc rgb ink lw 0.8 notitle, \
     data using ($1 <  2005 ? $1 : NaN):(-$0-0.5):(sprintf("%s · %s", stringcolumn(3), lang($2))) with labels left offset 1.3,0 tc rgb ink noenhanced notitle, \
     data using ($1 >= 2005 ? $1 : NaN):(-$0-0.5):(sprintf("%s · %s", stringcolumn(3), lang($2))) with labels right offset -1.3,0 tc rgb ink noenhanced notitle

# A browser shows the SVG as an image without the page's fonts: give it sans-serif fallbacks.
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" timeline.svg")
}
