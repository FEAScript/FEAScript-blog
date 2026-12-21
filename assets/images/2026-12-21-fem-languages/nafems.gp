# Bar chart of the share of NAFEMS World Congress presentations about AI.
# Run: gnuplot nafems.gp  (writes nafems.svg next to this script)
# Preview as PNG: gnuplot -e "png=1" nafems.gp
if (exists("png")) {
    set terminal pngcairo size 800,460 font "Roboto,14" background "#ffffff"
    set output "nafems.png"
} else {
    set terminal svg size 800,460 font "Roboto,15" background "#ffffff"
    set output "nafems.svg"
}

ink  = "#1d1d1d"
dot  = "#5c5c5c"
gold = "#8f7200"
grey = "#8c8a82"

set border 1 lc rgb grey
set xrange [2015.8:2028.2]
set yrange [0:42]
set xtics 2017,2,2027 nomirror out tc rgb ink
set ytics 0,10,40 nomirror tc rgb ink
set grid ytics lc rgb "#e6e2d6" lw 1 dt 1
set ylabel "Share of presentations (%)" tc rgb ink
set title "AI at the NAFEMS World Congress" tc rgb ink font "Roboto,19"
unset key
set boxwidth 1.3
set label 1 "abstracts with an AI/ML tag" at 2027,39.5 center tc rgb gold font "Roboto,13"

plot "nafems.dat" using ($3==0 ? $1 : NaN):2 with boxes fs solid 1.0 noborder lc rgb dot, \
     "" using ($3==1 ? $1 : NaN):2 with boxes fs pattern 2 border lc rgb gold lw 1.5 lc rgb gold, \
     "" using 1:($2+1.8):(sprintf("%.3g%%", $2)) with labels tc rgb ink font "Roboto,14"

# A browser shows the SVG as an image without the page's fonts: give it sans-serif fallbacks.
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" nafems.svg")
}
