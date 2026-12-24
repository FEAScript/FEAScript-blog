# Timeline of finite elements on the web and of the browser, one row per entry, sorted by year.
# Run: gnuplot timeline.gp  (writes timeline.svg next to this script)
# Preview as PNG: gnuplot -e "png=1" timeline.gp
if (exists("png")) { set terminal pngcairo size 800,680 font "Roboto,14" background "#ffffff"; set output "timeline.png"
} else { set terminal svg size 800,680 font "Roboto,15" background "#ffffff"; set output "timeline.svg" }
ink = "#1d1d1d"; grey = "#8c8a82"
color(n) = (n==1) ? 0x4d41b1 : 0xf1e05a
lane(n) = (n==1) ? "Finite elements" : "The browser"
data = "< grep -v '^#' timeline.dat | sort -n -k1,1"
rows = 16
set border 1 lc rgb grey
set xrange [1995:2028]
set yrange [-rows:0.4]
set xtics 1995,5,2025 nomirror out tc rgb ink
unset ytics
set grid xtics lc rgb "#e6e2d6" lw 1 dt 1
set xlabel "Year (sources in the references)" tc rgb ink
set title "Finite elements on the web, and the browser under them" tc rgb ink font "Roboto,19"
unset key
do for [n=1:2] {
    set object 10+n circle at graph 0.03, graph 0.16-0.05*n size char 0.6 front fc rgb color(n) fs solid 1.0 border lc rgb ink lw 0.8
    set label 10+n lane(n) at graph 0.055, graph 0.16-0.05*n left front tc rgb ink
}
plot data using 1:(-$0-0.5):(0.3):(color($2)) with circles fillcolor rgb variable fs solid 1.0 border lc rgb ink lw 0.8 notitle, \
     data using ($1 <  2010 ? $1 : NaN):(-$0-0.5):(sprintf("%d  %s", int($1), stringcolumn(3))) with labels left offset 1.3,0 tc rgb ink noenhanced notitle, \
     data using ($1 >= 2010 ? $1 : NaN):(-$0-0.5):(sprintf("%d  %s", int($1), stringcolumn(3))) with labels right offset -1.3,0 tc rgb ink noenhanced notitle
if (!exists("png")) {
    unset output
    system("sed -i \"s/font-family=\\\"Roboto\\\"/font-family=\\\"Roboto, Arial, Helvetica, sans-serif\\\"/g\" timeline.svg")
}
