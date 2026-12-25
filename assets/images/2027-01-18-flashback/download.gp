# Download time over a 56 kbit/s modem. Run: gnuplot download.gp  (writes download.svg)
# Preview as PNG: gnuplot -e "png=1" download.gp
if (exists("png")) { set terminal pngcairo size 800,270 font "Roboto,14" background "#ffffff"; set output "download.png"
} else { set terminal svg size 800,270 font "Roboto,15" background "#ffffff"; set output "download.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
set border 1 lc rgb grey
set xrange [0:125]; set yrange [-2.6:0.6]
set xtics 0,20,120 nomirror out tc rgb ink
set ytics nomirror scale 0 tc rgb ink
set grid xtics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Seconds over a 56 kbit/s modem, at full speed" tc rgb ink
set label 100 "The download in 2001" at screen 0.5,0.89 center tc rgb ink font "Roboto,19"
set tmargin at screen 0.76; set lmargin at screen 0.345; set rmargin at screen 0.97
unset key
set style fill solid 1.0 noborder
t(b) = b*8/56000.0
plot "download.dat" using (t($1)/2):(-$0):(t($1)/2):(0.24):ytic(2) with boxxyerror fc rgb "#4d41b1" notitle, \
     "" using (t($1)):(-$0):(sprintf("%.0f s (%d KB)", t($1), int($1/1000.0+0.5))) with labels left offset 0.8,0 tc rgb ink notitle
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" download.svg")
}
