load "common.plot"

set title "Fixed and introduced security vulnerabilities"
set ylabel "Number of vulnerabilities"

csv = ARG1."/vulns-over-time.csv"
plot csv using 1:2 with steps linestyle 1 title "Fixed in a release", \
     csv using 1:3 with steps linestyle 2 title "Introduced, where the advisory names the first affected version", \
     for [col = 2:3] last(csv) using 1:col:(sprintf(" %d", column(col))) with labels left textcolor rgb INK notitle
