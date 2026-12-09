#!/bin/bash
set -e


# Optional named parameters. Preserve the existing positional branch argument.
theRepoBranch="main"
theRepoJSON=""

usage() {
  echo "Usage: $(basename "$0") [--branch <branch>] [--json <file>]"
  echo ""
  echo "Options:"
  echo "  -b, --branch <branch>  Repository branch (default: ${theRepoBranch})"
  echo "  -j, --json <file>      JSON extra-vars file"
  echo "  -h, --help             Show this help"
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --branch|-b)
      if [ "$#" -lt 2 ] || [ -z "$2" ]; then
        echo "ERROR: --branch requires a value" >&2
        usage >&2
        exit 2
      fi
      theRepoBranch="$2"
      shift 2
      ;;
    --branch=*|-b=*)
      theRepoBranch="${1#*=}"
      if [ -z "$theRepoBranch" ]; then
        echo "ERROR: --branch requires a value" >&2
        usage >&2
        exit 2
      fi
      shift
      ;;
    --json|-j)
      if [ "$#" -lt 2 ] || [ -z "$2" ]; then
        echo "ERROR: --json requires a value" >&2
        usage >&2
        exit 2
      fi
      theRepoJSON="$2"
      shift 2
      ;;
    --json=*|-j=*)
      theRepoJSON="${1#*=}"
      if [ -z "$theRepoJSON" ]; then
        echo "ERROR: --json requires a value" >&2
        usage >&2
        exit 2
      fi
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    *)
      echo "ERROR: Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

# git URL for this file
# https://github.com/itsalljustdata/ansible-playbooks/raw/refs/heads/main/scripts//git-fetch.sh
# it fetches the git-fetch.yml file from the repository

urlPrefix=https://github.com/itsalljustdata/ansible-playbooks/raw/refs/heads/${theRepoBranch}

thisDir=$(dirname "$(realpath "$0")")
thisFile=$(basename "$0")
fetchYML="${thisFile%.sh}.yml"
fetchLog="${thisFile%.sh}.log"
fetchQual=$(realpath "$thisDir/$fetchYML")

rm -f "$fetchQual"
theURL="$urlPrefix/$fetchYML"

curl --silent --show-error --location --fail \
  -H 'Cache-Control: no-cache, no-store' \
  -o "${fetchQual}" \
    "$theURL"

if command -v yq >/dev/null 2>&1; then
    yq eval -C '.' "${fetchQual}"
else
    echo "[WARNING] yq not found"
fi

if [ -n "$theRepoJSON" ]; then
  if [[ "$theRepoJSON" = /* ]]; then
    theRepoJSONQual="$theRepoJSON"
  else
    theRepoJSONQual="$thisDir/$theRepoJSON"
  fi
  if [ ! -f "$theRepoJSONQual" ]; then
    echo "ERROR: JSON file not found: $theRepoJSONQual" >&2
    exit 2
  fi
  jsons=("$theRepoJSONQual")
else
  mapfile -t jsons < <(find "$thisDir" -type f -name "${fetchYML}.json" -print)
fi

for json in "${jsons[@]}"; do
  if command -v jq >/dev/null 2>&1; then
    jq '.' "$json"
  fi
  ansible-playbook "$fetchQual" -e @"$json" 2>&1 | tee -a "$thisDir/$fetchLog"
done
