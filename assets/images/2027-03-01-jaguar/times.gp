# Solve times on the emulated Jaguar. Run: gnuplot times.gp  (writes times.svg)
# Preview as PNG: gnuplot -e "png=1" times.gp
if (exists("png")) { set terminal pngcairo size 800,420 font "Roboto,14" background "#ffffff"; set output "times.png"
} else { set terminal svg size 800,420 font "Roboto,15" background "#ffffff"; set output "times.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
set border 3 lc rgb grey
set xrange [0:480]; set yrange [0:85]
set xtics (25,121,289,441) nomirror out tc rgb ink
set ytics 20 nomirror out tc rgb ink
set grid ytics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Nodes" tc rgb ink
set ylabel "One solve (minutes)" tc rgb ink
set label 100 "FEAScript on an emulated Atari Jaguar" at screen 0.5,0.94 center tc rgb ink font "Roboto,19"
set tmargin at screen 0.80
set key at screen 0.5,0.86 center horizontal tc rgb ink samplen 2
plot "times.dat" using 1:($3/60) with linespoints lc rgb "#4d41b1" lw 2.5 pt 7 ps 0.9 title "With the waits for the memory", \
     "" using 1:($2/60) with linespoints lc rgb "#b9b4e0" lw 2.5 pt 7 ps 0.9 title "Default", \
     "" using 1:($3/60):(sprintf("%.0f min",$3/60)) with labels right offset 0.5,0.9 tc rgb ink notitle, \
     "" using 1:($2/60):($2>1000 ? sprintf("%.0f min",$2/60) : "") with labels offset 0,-0.9 tc rgb ink notitle
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" times.svg")
}
