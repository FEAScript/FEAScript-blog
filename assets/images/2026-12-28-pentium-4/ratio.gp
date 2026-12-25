# How many times slower the Pentium 4 is than the N100. Run: gnuplot ratio.gp  (writes ratio.svg)
# Preview as PNG: gnuplot -e "png=1" ratio.gp
if (exists("png")) { set terminal pngcairo size 800,430 font "Roboto,14" background "#ffffff"; set output "ratio.png"
} else { set terminal svg size 800,430 font "Roboto,15" background "#ffffff"; set output "ratio.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
set border 1 lc rgb grey
set logscale x
set xrange [200:120000]; set yrange [0:14.5]
set xtics ("231" 231, "1,000" 1000, "10,000" 10000, "89,209" 89209) nomirror out tc rgb ink
set ytics 0,2,14 nomirror scale 0 tc rgb ink
set grid ytics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Nodes of the mesh" tc rgb ink
set ylabel "Times slower than the N100" tc rgb ink
set label 100 "Pentium 4 (2001) against Intel N100 (2023)" at screen 0.5,0.93 center tc rgb ink font "Roboto,19"
set tmargin at screen 0.79; set lmargin at screen 0.09; set rmargin at screen 0.95
set key at screen 0.5,0.84 center horizontal tc rgb ink samplen 1
plot "ratio.dat" index 0 using 1:3 with points pt 7 ps 0.9 lc rgb "#4d41b1" title "Frontal", \
     "" index 1 using 1:3 with points pt 5 ps 0.8 lc rgb "#d9822b" title "Sparse LU", \
     "" index 2 using 1:3 with points pt 9 ps 1.0 lc rgb grey title "Jacobi"
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" ratio.svg")
}
