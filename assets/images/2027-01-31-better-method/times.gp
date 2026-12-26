# Solution time against the size of the mesh, for the three programs. Run: gnuplot times.gp  (writes times.svg)
# Preview as PNG: gnuplot -e "png=1" times.gp
if (exists("png")) { set terminal pngcairo size 800,460 font "Roboto,14" background "#ffffff"; set output "times.png"
} else { set terminal svg size 800,460 font "Roboto,15" background "#ffffff"; set output "times.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
set border 1 lc rgb grey
set logscale xy
set xrange [20:2200]; set yrange [0.002:1200]
set xtics ("25" 25, "121" 121, "289" 289, "441" 441, "961" 961, "1,681" 1681) nomirror out tc rgb ink
set ytics ("0.01" 0.01, "0.1" 0.1, "1" 1, "10" 10, "100" 100, "1,000" 1000) nomirror scale 0 tc rgb ink
set grid ytics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Nodes of the mesh" tc rgb ink
set ylabel "Time of one solution (ms)" tc rgb ink
set label 100 "The method decides, once the mesh grows" at screen 0.5,0.94 center tc rgb ink font "Roboto,19"
set tmargin at screen 0.80; set lmargin at screen 0.11; set rmargin at screen 0.96
set key at screen 0.5,0.86 center horizontal tc rgb ink samplen 2
plot "times.dat" using 1:2 with linespoints pt 5 ps 0.8 lw 2 lc rgb "#d9822b" title "Fortran, full matrix", \
     "" using 1:3 with linespoints pt 7 ps 0.9 lw 2 lc rgb "#4d41b1" title "FEAScript, frontal", \
     "" using 1:4 with linespoints pt 9 ps 1.0 lw 2 lc rgb grey title "Fortran, frontal"
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" times.svg")
}
