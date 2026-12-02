#!/usr/bin/env bash
set -euo pipefail

# Install the global skill set declared in pack.toml. Nothing is committed
# to a project. Sources are unpinned: each run fetches the latest on the
# default branch, then refreshes every global skill already tracked.
#
# Usage: ./bootstrap.sh
# Pin the CLI only if you need to: SKILLS_VERSION=1.9.0 ./bootstrap.sh

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACK="$REPO/pack.toml"
SKILLS_VERSION="${SKILLS_VERSION:-latest}"
CLI=(npx -y "skills@${SKILLS_VERSION}")

if [[ ! -f "$PACK" ]]; then
  printf 'missing pack: %s\n' "$PACK" >&2
  exit 1
fi

mapfile -t AGENTS < <(python3 - "$PACK" <<'PY'
import sys, tomllib

with open(sys.argv[1], "rb") as f:
    pack = tomllib.load(f)

agents = pack.get("agents") or []
if not isinstance(agents, list) or not agents:
    sys.exit("pack.toml: agents must be a non-empty array")
for agent in agents:
    if not isinstance(agent, str) or not agent:
        sys.exit("pack.toml: each agent must be a non-empty string")
    print(agent)
PY
)

install_source() {
  local source="$1"
  shift
  # stdin must not be the pack stream: skills add would drain it.
  "${CLI[@]}" add "$source" --skill "$@" \
    --agent "${AGENTS[@]}" \
    --global \
    -y \
    </dev/null
}

while IFS= read -r -d '' source && IFS= read -r -d '' skills_json; do
  if [[ "$source" == ./* || "$source" == ../* ]]; then
    source="$REPO/${source#./}"
  fi

  mapfile -t skills < <(python3 -c 'import json, sys; print("\n".join(json.loads(sys.argv[1])))' "$skills_json")

  if [[ ${#skills[@]} -eq 0 ]]; then
    printf 'pack.toml: source %s has no skills\n' "$source" >&2
    exit 1
  fi

  install_source "$source" "${skills[@]}"
done < <(python3 - "$PACK" <<'PY'
import json, sys, tomllib

with open(sys.argv[1], "rb") as f:
    pack = tomllib.load(f)

sources = pack.get("sources") or []
if not isinstance(sources, list) or not sources:
    sys.exit("pack.toml: sources must be a non-empty array")

for entry in sources:
    if not isinstance(entry, dict):
        sys.exit("pack.toml: each [[sources]] entry must be a table")
    source = entry.get("source")
    skills = entry.get("skills")
    if not isinstance(source, str) or not source:
        sys.exit("pack.toml: each source needs a non-empty source string")
    if not isinstance(skills, list) or not skills:
        sys.exit(f"pack.toml: source {source!r} needs a non-empty skills array")
    if any(not isinstance(s, str) or not s for s in skills):
        sys.exit(f"pack.toml: source {source!r} has an invalid skill name")
    sys.stdout.write(source + "\0")
    sys.stdout.write(json.dumps(skills) + "\0")
PY
)

# Refresh everything already tracked globally (pack skills + any extras).
"${CLI[@]}" update -g -y </dev/null

printf '\nInstalled from pack.toml (latest). Verify with:\n  npx -y skills@%s list -g\n' "$SKILLS_VERSION"
