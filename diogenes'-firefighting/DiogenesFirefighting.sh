#!/bin/sh
printf '\033c\033]0;%s\a' Diogenes' Firefighting
base_path="$(dirname "$(realpath "$0")")"
"$base_path/DiogenesFirefighting.x86_64" "$@"
