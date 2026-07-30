#! /bin/bash
# Maintainer convenience script (not installed or built by anything).
# $1 is the searched pattern $2 is the pattern to be changed $3 is the replacement pattern

set -eu

if [ $# -lt 3 ]; then
  echo "usage: $0 name-prefix search-pattern replacement-pattern" >&2
  exit 1
fi

# The sed substitution below uses '#' as its delimiter, so neither the search
# nor the replacement pattern may contain one.
case "$2$3" in
  *"#"*)
    echo "$0: search/replacement patterns must not contain '#'" >&2
    exit 1
    ;;
esac

find . -name "$1*" -print0 | while IFS= read -r -d '' file
#find . -name "network.*" -print0 | grep -zv actions | while IFS= read -r -d '' file
do
  new_name=`echo "$file" | sed -e "s#$2#$3#g"`
  if [ "$new_name" = "$file" ]; then
    continue
  fi
  echo "moving $file to $new_name"
  mv "$file" "$new_name"
done
