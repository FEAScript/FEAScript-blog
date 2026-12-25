# Node.js against Firefox on the Pentium 4. Run: gnuplot firefox.gp  (writes firefox.svg)
# Preview as PNG: gnuplot -e "png=1" firefox.gp
if (exists("png")) { set terminal pngcairo size 800,400 font "Roboto,14" background "#ffffff"; set output "firefox.png"
} else { set terminal svg size 800,400 font "Roboto,15" background "#ffffff"; set output "firefox.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
set border 1 lc rgb grey
set logscale x
set lmargin at screen 0.345; set rmargin at screen 0.97
set xrange [1:1500]; set yrange [-4.6:0.7]
set xtics (1,10,100,1000) nomirror out tc rgb ink
set ytics nomirror scale 0 tc rgb ink
set grid xtics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "First solve (s), logarithmic scale" tc rgb ink
set label 100 "Node.js and Firefox on the Pentium 4" at screen 0.5,0.93 center tc rgb ink font "Roboto,19"
set tmargin at screen 0.80
set key at screen 0.5,0.85 center horizontal tc rgb ink samplen 1
set style fill solid 1.0 noborder
z = 1
plot "firefox.dat" using (z):(-$0+0.18):(z):2:(-$0+0.04):(-$0+0.32):ytic(1) with boxxyerror fc rgb "#b9b4e0" title "Node.js", \
     "" using (z):(-$0-0.18):(z):3:(-$0-0.32):(-$0-0.04) with boxxyerror fc rgb "#4d41b1" title "Firefox ESR 140", \
     "" using 2:(-$0+0.18):(sprintf("%.1f s",$2)) with labels left offset 0.6,0 tc rgb ink notitle, \
     "" using 3:(-$0-0.18):(sprintf("%.1f s",$3)) with labels left offset 0.6,0 tc rgb ink notitle
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" firefox.svg")
}
