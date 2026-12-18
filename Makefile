# make          render all graphs into svg/
# make update   refresh the Vikunja clone and the GitHub data, then render

REPO = go-vikunja/vikunja
CLONE = vikunja.git
DDIR = tmp
GDIR = svg

GRAPHS = \
 commits-over-time \
 commits-per-month \
 contributors-over-time \
 prs-merged-over-time \
 vulns-over-time

.DELETE_ON_ERROR:
.PHONY: all update clean FORCE

all: $(GRAPHS:%=$(GDIR)/%.svg)

update: | $(CLONE)
	git --git-dir=$(CLONE) fetch --quiet --tags origin '+refs/heads/*:refs/heads/*'
	rm -f $(DDIR)/*.jsonl
	$(MAKE) all

clean:
	rm -rf $(DDIR) $(GDIR)

$(DDIR) $(GDIR):
	mkdir -p $@

# Only the history is needed, so skip the file contents.
$(CLONE):
	git clone --quiet --bare --filter=blob:none https://github.com/$(REPO).git $@

$(DDIR)/prs.jsonl: | $(DDIR)
	gh api --paginate 'repos/$(REPO)/pulls?state=closed&per_page=100' \
	  --jq '.[] | select(.merged_at) | {number, merged_at, author: .user.login, bot: (.user.type == "Bot")}' > $@

$(DDIR)/advisories.jsonl: | $(DDIR)
	gh api --paginate 'repos/$(REPO)/security-advisories?state=published&per_page=100' --jq '.[] | {ghsa_id, published_at, withdrawn_at, vulnerabilities: [.vulnerabilities[] | {vulnerable_version_range, patched_versions}]}' > $@

# The clone has no file make could compare against, so the git stats always rerun.
$(DDIR)/commits-over-time.csv $(DDIR)/commits-per-month.csv $(DDIR)/contributors-over-time.csv: $(DDIR)/%.csv: %.sh FORCE | $(DDIR) $(CLONE)
	./$< $(CLONE) > $@

$(DDIR)/prs-merged-over-time.csv: prs-merged-over-time.sh $(DDIR)/prs.jsonl
	./$< $(DDIR)/prs.jsonl > $@

$(DDIR)/vulns-over-time.csv: vulns-over-time.sh $(DDIR)/advisories.jsonl FORCE | $(CLONE)
	./$< $(DDIR)/advisories.jsonl $(CLONE) > $@

$(GDIR)/%.svg: %.plot common.plot $(DDIR)/%.csv | $(GDIR)
	gnuplot -c $< $(DDIR) > $@
