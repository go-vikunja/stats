load "common.plot"

set title "Contributors"
set ylabel "Number of commit authors"
unset key

csv = ARG1."/contributors-over-time.csv"
plot csv using 1:2 with steps linestyle 1 notitle, \
     last(csv) using 1:2:(sprintf(" %d", $2)) with labels left textcolor rgb INK notitle
