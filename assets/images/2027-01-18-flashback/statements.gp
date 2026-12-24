# Statements per solve against the limit of Internet Explorer. Run: gnuplot statements.gp  (writes statements.svg)
# Preview as PNG: gnuplot -e "png=1" statements.gp
if (exists("png")) { set terminal pngcairo size 800,430 font "Roboto,14" background "#ffffff"; set output "statements.png"
} else { set terminal svg size 800,430 font "Roboto,15" background "#ffffff"; set output "statements.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
set border 1 lc rgb grey
set xrange [0:3000]; set yrange [0:9]
set xtics 0,500 nomirror out tc rgb ink
set ytics 0,2,8 nomirror scale 0 tc rgb ink
set grid ytics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Nodes of the mesh" tc rgb ink
set ylabel "Million statements" tc rgb ink
set title "How long a script could run in Internet Explorer" tc rgb ink font "Roboto,19"
unset key
set arrow 1 from 0,5 to 3000,5 nohead lc rgb ink lw 1.5 dt 2 front
set label 1 "5 million: \"Do you want to abort the script?\"" at 40,5.35 left tc rgb ink
set label 2 "Largest mesh of this post" at 1290,2.35 left tc rgb ink
plot "statements.dat" using 1:($2/1e6) with lines lc rgb "#4d41b1" lw 2 notitle, \
     "" using 1:($2/1e6) with points pt 7 ps 1.1 lc rgb "#4d41b1" notitle
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" statements.svg")
}
