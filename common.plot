set terminal svg size 1920,1080 dynamic font "sans-serif,24" background rgb "white"

INK = "#191919"
MUTED = "#666666"
BLUE = "#257de0"
ORANGE = "#f47230"
AQUA = "#00b894"

set title font ",44" textcolor rgb INK offset 0,1
set key top left opaque reverse Left textcolor rgb MUTED samplen 2 spacing 1.3
set tmargin 5
set lmargin 12
set rmargin 14

set border 1 linecolor rgb "#c2c2c2"
set grid ytics linetype 1 linecolor rgb "#e7e7e7" linewidth 1
set xtics nomirror out textcolor rgb MUTED
set ytics nomirror scale 0 textcolor rgb MUTED
set ylabel textcolor rgb MUTED offset -1,0
set yrange [0:]

set datafile separator ";"
set timefmt "%Y-%m-%d"
set xdata time
set format x "%Y"
set xtics time 1 years

set style line 1 linecolor rgb BLUE linewidth 3
set style line 2 linecolor rgb ORANGE linewidth 3
set style line 3 linecolor rgb AQUA linewidth 3

# Data source holding only the last row, for labelling line ends.
last(file) = sprintf("< tail -n 1 %s", file)
