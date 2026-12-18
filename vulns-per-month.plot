load "common.plot"

set title "Fixed and introduced security vulnerabilities"
set ylabel "Number of vulnerabilities per month"

set style fill solid border rgb "white"
set boxwidth 12 * 86400
day(col, n) = timecolumn(col, "%Y-%m-%d") + n * 86400
set autoscale xfixmax

csv = ARG1."/vulns-per-month.csv"
plot csv using (day(1, 9)):2 with boxes linecolor rgb BLUE title "Fixed in a release", \
     csv using (day(1, 21)):3 with boxes linecolor rgb ORANGE title "Introduced, where the advisory names the first affected version"
