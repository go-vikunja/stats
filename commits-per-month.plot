load "common.plot"

set title "Commits per month"
set ylabel "Number of commits per month"

set style fill solid border rgb "white"
set boxwidth 24 * 86400
mid(col) = timecolumn(col, "%Y-%m-%d") + 15 * 86400
set autoscale xfixmax

# Each box is drawn from zero, so the tallest goes first to stack them.
csv = ARG1."/commits-per-month.csv"
plot csv using (mid(1)):2 with boxes linecolor rgb AQUA title "Bots", \
     csv using (mid(1)):3 with boxes linecolor rgb BLUE title "People"
