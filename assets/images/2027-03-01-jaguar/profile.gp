# Where the time goes on the emulated Jaguar. Run: gnuplot profile.gp  (writes profile.svg)
# Preview as PNG: gnuplot -e "png=1" profile.gp
if (exists("png")) { set terminal pngcairo size 800,340 font "Roboto,14" background "#ffffff"; set output "profile.png"
} else { set terminal svg size 800,340 font "Roboto,15" background "#ffffff"; set output "profile.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
set border 1 lc rgb grey
set lmargin at screen 0.37; set rmargin at screen 0.95
set xrange [0:40]; set yrange [-4.6:0.6]
set xtics 10 nomirror out tc rgb ink
set ytics nomirror scale 0 tc rgb ink
set grid xtics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Share of the time (%)" tc rgb ink
set label 100 "What the Jaguar does while it solves" at screen 0.5,0.92 center tc rgb ink font "Roboto,19"
set tmargin at screen 0.84
unset key
set style fill solid 1.0 noborder
z = 0
plot "profile.dat" using (z):(-$0):(z):2:(-$0-0.3):(-$0+0.3):ytic(1) with boxxyerror fc rgb "#4d41b1", \
     "" using 2:(-$0):(sprintf("%.0f%%",$2)) with labels left offset 0.6,0 tc rgb ink
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" profile.svg")
}
