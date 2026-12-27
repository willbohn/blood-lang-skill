#!/usr/bin/env bash
# Hermes pre-run script. Use the clean, pull-only main checkout as the job's workdir.
set -euo pipefail
umask 077
state=${XDG_STATE_HOME:-$HOME/.local/state}/blood-lang-reviews
[[ $(git branch --show-current) == main ]]
[[ $(git remote get-url --all origin) == https://github.com/willbohn/blood-lang-skill.git ]]
git diff --quiet HEAD --
extra=$(git ls-files --others -- ci)
[[ -z $extra ]]
# Verify the checkout against GitHub before invoking any of its Ruby code.
head=$(git rev-parse HEAD)
remote=$(curl -qfsS --max-time 20 https://api.github.com/repos/willbohn/blood-lang-skill/branches/main |
    ruby -rjson -e 'm=JSON.parse(STDIN.read); abort unless m["protected"] == true; puts m.fetch("commit").fetch("sha")')
[[ $head == "$remote" ]]
if [[ -d $state/media ]]; then export BLOOD_MEDIA_ROOT="$state/media"; fi
# The existing pull-only sync owns the installation. Compare, never overwrite it.
if [[ -n ${BLOOD_INSTALLED_DIR:-} ]]; then
    # A preserved local lesson must not suppress an unrelated release trial.
    if ! ruby ci/maintenance.rb --compare "$BLOOD_INSTALLED_DIR" >&2; then
        printf 'Installed skill differs. Inspect the pull-only sync separately.\n' >&2
    fi
fi
exec timeout -k 10 1100 ruby ci/maintenance.rb --gate "$state"
