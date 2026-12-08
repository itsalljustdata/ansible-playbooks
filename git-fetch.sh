#!/bin/bash
set -e

if [ "$1" == "" ]; then
  theRepoBranch="main"
else
  theRepoBranch="$1"
fi
# git URL for this file
# https://github.com/itsalljustdata/ansible-playbooks/raw/refs/heads/main/git-fetch.sh
# it fetches the git-fetch.yml file from the repository
urlPrefix=https://github.com/itsalljustdata/ansible-playbooks/raw/refs/heads/${theRepoBranch}

thisDir=$(dirname "$(realpath "$0")")
thisFile=$(basename "$0")
fetchYML="${thisFile%.sh}.yml"
fetchLog="${thisFile%.sh}.log"
fetchQual=$(realpath "./$fetchYML")

rm -f $fetchQual
theURL="$urlPrefix/$fetchYML"

curl --silent --show-error --location \
  -H 'Cache-Control: no-cache, no-store' \
  -o "${fetchQual}" \
    "$theURL"

if command -v yq >/dev/null 2>&1; then
    yq eval -C '.' "${fetchQual}"
fi

jsons=$(find "$thisDir" -type f -name "${fetchYML}.json" -print)
for json in $jsons; do
  echo "Processing JSON file: $json"
  if command -v jq >/dev/null 2>&1; then
    jq '.' "$json"
  fi
  ansible-playbook "$fetchQual" -e @"$json" 2>&1 | tee -a "$thisDir/$fetchLog")
done
