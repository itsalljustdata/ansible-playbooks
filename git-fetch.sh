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

thisFile=$(basename "$0")
fetchYML="${thisFile%.sh}.yml"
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

ansible-playbook $fetchQual -e @ansible-playbooks/${fetchYML}.json 2>&1 | tee `dirname $fetchQual`/fetch.log
