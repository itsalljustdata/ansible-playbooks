#!/bin/bash
set -euo pipefail

mount_point="/mnt/data"
source_folder=""

usage() {
  echo "Usage: $(basename "$0") [--mountpoint <path>] <folder>"
  echo ""
  echo "Arguments:"
  echo "  <folder>             Existing real directory to copy and replace with a symlink"
  echo ""
  echo "Options:"
  echo "  -m, --mountpoint     Destination mount point (default: ${mount_point})"
  echo "  -h, --help           Show this help"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -m|--mountpoint)
      if [[ $# -lt 2 || -z "$2" ]]; then
        echo "ERROR: $1 requires a path" >&2
        usage >&2
        exit 2
      fi
      mount_point="$2"
      shift 2
      ;;
    -m=*|--mountpoint=*)
      mount_point="${1#*=}"
      if [[ -z "$mount_point" ]]; then
        echo "ERROR: mount point cannot be empty" >&2
        usage >&2
        exit 2
      fi
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*)
      echo "ERROR: Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [[ -n "$source_folder" ]]; then
        echo "ERROR: Only one source folder may be specified" >&2
        usage >&2
        exit 2
      fi
      source_folder="$1"
      shift
      ;;
  esac
done

if [[ -z "$source_folder" ]]; then
  echo "ERROR: A source folder is required" >&2
  usage >&2
  exit 2
fi

if [[ $EUID -ne 0 ]]; then
  echo "ERROR: This script must run as root because it modifies system folders" >&2
  exit 1
fi

if [[ ! -d "$source_folder" || -L "$source_folder" ]]; then
  echo "ERROR: Source folder must be an existing real directory, not a symlink: $source_folder" >&2
  exit 1
fi

if [[ ! -d "$mount_point" ]]; then
  echo "ERROR: Mount point must be an existing directory: $mount_point" >&2
  exit 1
fi

source_folder="$(realpath -e -- "$source_folder")"
mount_point="$(realpath -e -- "$mount_point")"
hostname_short="$(hostname -s)"

case "$source_folder" in
  /*) source_relative="${source_folder#/}" ;;
  *) echo "ERROR: Source folder must be an absolute path" >&2; exit 1 ;;
esac

destination_folder="$mount_point/$hostname_short/$source_relative"

if [[ -e "$destination_folder" || -L "$destination_folder" ]]; then
  echo "ERROR: Planned destination already exists: $destination_folder" >&2
  exit 1
fi

if [[ "$destination_folder" == "$source_folder" || "$destination_folder" == "$source_folder"/* || "$source_folder" == "$destination_folder"/* ]]; then
  echo "ERROR: Source and destination folders overlap" >&2
  exit 1
fi

echo "Copying $source_folder to $destination_folder"
mkdir -p -- "$(dirname -- "$destination_folder")"
mkdir -- "$destination_folder"
cp -a -- "$source_folder/." "$destination_folder/"

rm -rf -- "$source_folder"
ln -s -- "$destination_folder" "$source_folder"

echo "Created symlink: $source_folder -> $destination_folder"
