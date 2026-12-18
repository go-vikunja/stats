load "common.plot"

set title "Merged pull requests"
set ylabel "Pull requests merged per month"

# Pull requests lived on Gitea before the move to GitHub.
set xrange ["2025-03-01":*] noextend
set format x "%b %Y"
set xtics time 3 months

set style fill solid border rgb "white"
set boxwidth 24 * 86400
mid(col) = timecolumn(col, "%Y-%m-%d") + 15 * 86400

# Each box is drawn from zero, so the tallest goes first to stack them.
csv = ARG1."/prs-merged-over-time.csv"
plot csv using (mid(1)):2 with boxes linecolor rgb AQUA title "Dependency bots", \
     csv using (mid(1)):($3 + $4) with boxes linecolor rgb ORANGE title "Other bots", \
     csv using (mid(1)):3 with boxes linecolor rgb BLUE title "People"
