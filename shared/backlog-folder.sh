# Prints what a skill needs to know about the backlog folder: shared/backlog-folder.md, then where
# the folder is, and, given topics, how records are written to it: through the `backlog` CLI
# (shared/cli/) or by editing the files (shared/files/). Skills run it as they load, so the folder
# is found here and nowhere else, and only the way that applies reaches the context.
#
#   sh backlog-folder.sh [<topic>...]
#
# <topic> is a file name without `.md`: entries, decisions, documents. With none, it prints no
# **How records are written**: the skill writes no records. Any doubt means the files: that way
# needs nothing. A failing command would abort the skill that runs this, so it always exits 0.
#
# The folder is never taken from a CLAUDE.md: it is a craftstep setting, so it lives in
# .claude/project.md or in Backlog.md's own config.

shared=$(dirname "$0")

root=$(git rev-parse --show-toplevel 2>/dev/null)
[ -n "$root" ] || root=$(pwd)

# The value of a top-level key in a YAML file, without quotes, comment or carriage return.
yaml_value() {
  tr -d '\r' <"$2" | sed -n "s/^$1:[[:space:]]*//p" | head -n 1 |
    sed -e "s/^\"\([^\"]*\)\".*/\1/" -e "s/^'\([^']*\)'.*/\1/" -e 's/[[:space:]]*#.*$//' \
      -e 's/[[:space:]]*$//'
}

# Whether a YAML file has the key, at any indent: Backlog.md looks for `projects` that way.
yaml_has() {
  tr -d '\r' <"$2" | grep -q "^[[:space:]]*$1:"
}

# A folder path without a leading `./` or a trailing slash.
trim_dir() {
  printf '%s' "$1" | tr '\\' '/' | sed -e 's#^\(\./\)*##' -e 's#/*$##'
}

# The path in the `backlog` section of .claude/project.md: the first one in backticks, outside
# HTML comments.
project_md_backlog() {
  [ -f "$root/.claude/project.md" ] || return 0
  tr -d '\r' <"$root/.claude/project.md" | awk '
    /^## / { insection = ($0 ~ /^## +backlog[[:space:]]*$/); next }
    !insection { next }
    incomment { if ($0 ~ /-->/) incomment = 0; next }
    /^[[:space:]]*<!--/ { if ($0 !~ /-->/) incomment = 1; next }
    match($0, /`[^`]+`/) { print substr($0, RSTART + 1, RLENGTH - 2); exit }
  '
}

# The config file in a folder of the repo, if it has one.
folder_config() {
  for name in config.yml config.yaml; do
    if [ -f "$root/$1/$name" ]; then
      printf '%s' "$1/$name"
      return
    fi
  done
}

# Sets bl_folder and bl_config to the folder and config Backlog.md would use at the repo root, or
# leaves both empty where it finds no project there. Mirrors resolveBacklogDirectory in Backlog.md
# 2.0.5 (src/utils/backlog-directory.ts). A root config counts only with a `project_name` or
# `projects`, and then it is the config: the folder needs none of its own.
backlog_md_project() {
  bl_folder=
  bl_config=
  root_config=backlog.config.yml
  if [ -f "$root/$root_config" ] &&
    { [ -n "$(yaml_value project_name "$root/$root_config")" ] || yaml_has projects "$root/$root_config"; }; then
    bl_folder=$(trim_dir "$(yaml_value backlog_directory "$root/$root_config")")
    case $bl_folder in
      . | .. | ../* | */.. | */../* | /* | [A-Za-z]:*) bl_folder= ;; # Backlog.md ignores these
    esac
    if [ -z "$bl_folder" ]; then
      for candidate in backlog .backlog; do
        if [ -n "$(folder_config "$candidate")" ]; then
          bl_folder=$candidate
          break
        fi
      done
    fi
    if [ -z "$bl_folder" ]; then
      for candidate in backlog .backlog; do
        if [ -d "$root/$candidate" ]; then
          bl_folder=$candidate
          break
        fi
      done
    fi
    if [ -z "$bl_folder" ] && yaml_has projects "$root/$root_config"; then
      bl_folder=backlog
    fi
    [ -z "$bl_folder" ] || bl_config=$root_config
    return
  fi
  for candidate in backlog .backlog; do
    bl_config=$(folder_config "$candidate")
    if [ -n "$bl_config" ]; then
      bl_folder=$candidate
      return
    fi
  done
}

# Whether a folder of the repo holds something the skills or Backlog.md write.
holds_records() {
  for sub in tasks drafts decisions docs/findings docs/spikes archive completed; do
    [ -d "$root/$1/$sub" ] && return 0
  done
  return 1
}

# Sets folder and found_by: the backlog fact. Leaves folder empty where it can't be settled.
find_folder() {
  folder=$(trim_dir "$(project_md_backlog)")
  if [ -n "$folder" ]; then
    found_by="the \`backlog\` section of \`.claude/project.md\`"
    if [ -n "$bl_folder" ] && [ "$bl_folder" != "$folder" ]; then
      found_by="$found_by. Backlog.md uses \`$bl_folder/\` instead, by \`$bl_config\`, so its board doesn't show this folder"
    fi
    return
  fi
  if [ -n "$bl_folder" ]; then
    folder=$bl_folder
    found_by="Backlog.md's config, \`$bl_config\`"
    return
  fi
  for candidate in backlog .backlog; do
    if holds_records "$candidate"; then
      folder=$candidate
      found_by="\`$candidate/\` holds the skills' records"
      return
    fi
  done
  if [ ! -e "$root/backlog" ]; then
    folder=backlog
    found_by="none found, so the first skill that writes to it creates \`backlog/\`"
  fi
}

# Sets `reason`, and succeeds where the CLI can be used for the folder.
cli_usable() {
  if [ -z "$folder" ]; then
    reason="the backlog folder isn't settled"
    return 1
  fi
  if [ -z "$bl_folder" ]; then
    reason="Backlog.md isn't set up here: no config it would find"
    return 1
  fi
  if [ "$bl_folder" != "$folder" ]; then
    reason="Backlog.md is set up for \`$bl_folder/\`, not this folder"
    return 1
  fi
  if yaml_has projects "$root/$bl_config"; then
    reason="\`$bl_config\` sets up a workspace of several Backlog.md projects"
    return 1
  fi
  if [ "$(yaml_value auto_commit "$root/$bl_config")" = true ]; then
    reason="\`auto_commit\` is on, so the CLI would commit every change"
    return 1
  fi

  # The only `backlog` command run here: the others can change files.
  if ! command -v backlog >/dev/null 2>&1; then
    reason="the \`backlog\` CLI isn't installed"
    return 1
  fi
  version=$(backlog --version 2>/dev/null </dev/null | tr -d '\r' |
    sed -n 's/^[^0-9]*\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' | head -n 1)
  if ! printf '%s\n' "$version" | awk -F. '
    { new = $1 > 2 || ($1 == 2 && ($2 > 0 || $3 >= 2)) }
    END { exit !new }'; then
    reason="the \`backlog\` CLI is ${version:-of an unknown version}, not 2.0.2 or later"
    return 1
  fi

  reason="Backlog.md $version is installed and set up for \`$folder/\`"
}

backlog_md_project
find_folder

cat "$shared/backlog-folder.md"
echo
if [ -n "$folder" ]; then
  printf '**Where it is** — the `backlog` fact, settled as this skill loaded: **`%s/`**.\nSource: %s.\n' "$folder" "$found_by"
else
  printf '%s\n' "**Where it is** — the \`backlog\` fact, not settled: \`backlog/\` holds no Backlog.md config" \
    "and none of the folders above, so it is someone else's. Say so and ask me for the path rather" \
    "than write into it; the path I give holds for this run."
fi

[ $# -gt 0 ] || exit 0

echo
if cli_usable; then
  way=cli
  printf '**How records are written** — the `cli` fact, settled as this skill loaded: **through the CLI**.\nSource: %s.\n\n' "$reason"
else
  way=files
  printf '**How records are written** — the `cli` fact, settled as this skill loaded: **by editing the files**.\nSource: %s.\n\n' "$reason"
fi
cat "$shared/$way/how.md"

for topic in "$@"; do
  echo
  cat "$shared/$way/$topic.md"
done

exit 0
