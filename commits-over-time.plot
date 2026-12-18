load "common.plot"

set title "Commits"
set ylabel "Number of commits"
set format y "%.0s%c"

csv = ARG1."/commits-over-time.csv"
plot csv using 1:2 with lines linestyle 1 title "All commits", \
     csv using 1:3 with lines linestyle 2 title "People", \
     csv using 1:4 with lines linestyle 3 title "Bots", \
     for [col = 2:4] last(csv) using 1:col:(sprintf(" %d", column(col))) with labels left textcolor rgb INK notitle
