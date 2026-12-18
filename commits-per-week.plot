load "common.plot"

set title "Commits per week"
set ylabel "Number of commits per week"

# Weeks are only a few pixels wide, so the bars touch and carry no border.
set style fill solid noborder
set boxwidth 7 * 86400
mid(col) = timecolumn(col, "%Y-%m-%d") + 3.5 * 86400

# Each box is drawn from zero, so the tallest goes first to stack them.
csv = ARG1."/commits-per-week.csv"
plot csv using (mid(1)):2 with boxes linecolor rgb AQUA title "Bots", \
     csv using (mid(1)):3 with boxes linecolor rgb BLUE title "People"
