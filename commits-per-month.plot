load "common.plot"

set title "Commits per month"
set ylabel "Number of commits per month"

set style fill solid border rgb "white"
set boxwidth 24 * 86400
mid(col) = timecolumn(col, "%Y-%m-%d") + 15 * 86400
set autoscale xfixmax

csv = ARG1."/commits-per-month.csv"

# The running month is incomplete and would drag the trend down.
this_month = strptime("%Y-%m", strftime("%Y-%m", time(0)))
# stats refuses to run on a time axis.
set xdata
stats csv using (mid(1) < this_month ? mid(1) : NaN):2 nooutput
set xdata time
trend(x) = STATS_slope * x + STATS_intercept
per_year = STATS_slope * 365.25 * 86400

# Each box is drawn from zero, so the tallest goes first to stack them.
plot csv using (mid(1)):2 with boxes linecolor rgb AQUA title "Bots", \
     csv using (mid(1)):3 with boxes linecolor rgb BLUE title "People", \
     csv using (mid(1)):(trend(mid(1))) with lines linecolor rgb INK linewidth 3 \
       title sprintf("Linear trend: %+.0f commits per month, each year", per_year)
