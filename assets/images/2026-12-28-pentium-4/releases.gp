# Two releases on the Pentium 4. Run: gnuplot releases.gp  (writes releases.svg)
# Preview as PNG: gnuplot -e "png=1" releases.gp
if (exists("png")) { set terminal pngcairo size 800,400 font "Roboto,14" background "#ffffff"; set output "releases.png"
} else { set terminal svg size 800,400 font "Roboto,15" background "#ffffff"; set output "releases.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
set border 1 lc rgb grey

set lmargin at screen 0.345; set rmargin at screen 0.97
set xrange [0:56]; set yrange [-4.6:0.7]
set xtics 0,10,50 nomirror out tc rgb ink
set ytics nomirror scale 0 tc rgb ink
set grid xtics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Solve time (s), Node.js" tc rgb ink
set label 100 "The same Pentium 4, two releases" at screen 0.5,0.93 center tc rgb ink font "Roboto,19"
set tmargin at screen 0.80
set key at screen 0.5,0.85 center horizontal tc rgb ink samplen 1
set style fill solid 1.0 noborder
z = 0
plot "releases.dat" using (z):(-$0+0.18):(z):2:(-$0+0.04):(-$0+0.32):ytic(1) with boxxyerror fc rgb "#b9b4e0" title "FEAScript 0.3.1", \
     "" using (z):(-$0-0.18):(z):3:(-$0-0.32):(-$0-0.04) with boxxyerror fc rgb "#4d41b1" title "FEAScript 0.4.0", \
     "" using 2:(-$0+0.18):(sprintf("%.1f s",$2)) with labels left offset 0.6,0 tc rgb ink notitle, \
     "" using 3:(-$0-0.18):(sprintf("%.1f s",$3)) with labels left offset 0.6,0 tc rgb ink notitle
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" releases.svg")
}
