# Bar chart of AI agent results on two simulation benchmarks.
# Run: gnuplot agents.gp  (writes agents.svg next to this script)
# Preview as PNG: gnuplot -e "png=1" agents.gp
if (exists("png")) {
    set terminal pngcairo size 800,520 font "Roboto,14" background "#ffffff"
    set output "agents.png"
} else {
    set terminal svg size 800,520 font "Roboto,15" background "#ffffff"
    set output "agents.svg"
}

ink  = "#1d1d1d"
dot  = "#5c5c5c"
gold = "#8f7200"
grey = "#8c8a82"

set border 1 lc rgb grey
set yrange [0:120]
set xrange [-0.6:4.6]
set ytics 0,20,100 nomirror tc rgb ink
set xtics nomirror scale 0 tc rgb ink font "Roboto,13"
set grid ytics lc rgb "#e6e2d6" lw 1 dt 1
set ylabel "Share (%)" tc rgb ink
set title "What AI agents manage in simulation benchmarks" tc rgb ink font "Roboto,19"
unset key
set bmargin 6
unset colorbox
set palette defined (0 dot, 1 gold)
set cbrange [0:1]
set style fill solid 1.0 noborder
set boxwidth 0.6
set arrow 1 from 2.5,0 to 2.5,118 nohead lc rgb grey dt 2
set label 2 "FEABench (2025)" at 1,114 center tc rgb ink font "Roboto,14"
set label 3 "FoamBench (2026)" at 3.5,114 center tc rgb ink font "Roboto,14"

plot "agents.dat" using 0:2:3:xtic(1) with boxes lc palette, \
     "" using 0:($2+5):(sprintf("%.3g%%", $2)) with labels tc rgb ink font "Roboto,14"

# A browser shows the SVG as an image without the page's fonts: give it sans-serif fallbacks.
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" agents.svg")
}
