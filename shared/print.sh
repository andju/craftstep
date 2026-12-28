# Prints shared files, for skills to pull in as they load.
#
#   sh print.sh <name>...
#
# <name> is a file in this folder without `.md`. Skills run this rather than `cat`: outside auto
# mode, Claude Code blocks `cat` on files outside the project, which the plugin's own are. A name
# that doesn't exist fails, which aborts the skill instead of starting it without its text.

shared=$(dirname "$0")
first=1
for name in "$@"; do
  [ -n "$first" ] || echo
  first=
  cat "$shared/$name.md" || exit 1
done
