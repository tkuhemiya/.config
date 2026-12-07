#!/usr/bin/env bash
# Fetch icons into a diagram's icons/ folder.
# Usage: icons.sh <icons-dir> <name>...
#   lu-<name>   Lucide line icon        (lucide.dev/icons, e.g. lu-server)
#   si-<slug>   Simple Icons brand mark (simpleicons.org, e.g. si-docker)
#   k8s-<kind>  Kubernetes community icon (deploy svc cm secret ing netpol ns pod sa sts
#               cronjob job crd hpa pv pvc role rb ds rs ep user group; control-plane etcd node)
#   <project>   CNCF project logo from cncf/artwork (e.g. kubernetes prometheus envoy argo)
# Existing files are skipped. Exits non-zero if any icon could not be fetched.
set -u
dir=${1:?usage: icons.sh <icons-dir> <name>...}
shift
mkdir -p "$dir"
k8s=https://raw.githubusercontent.com/kubernetes/community/master/icons/svg
cncf=https://raw.githubusercontent.com/cncf/artwork/main/projects
failed=0

get() { # out url...
  local out=$1; shift
  for url in "$@"; do
    if curl -fsSL "$url" -o "$out.tmp" 2>/dev/null && grep -q '<svg' "$out.tmp"; then
      mv "$out.tmp" "$out"; echo "ok    $(basename "$out")  <- $url"; return 0
    fi
  done
  rm -f "$out.tmp"; return 1
}

for name in "$@"; do
  out="$dir/$name.svg"
  [ -f "$out" ] && { echo "have  $name.svg"; continue; }
  case $name in
    lu-*)  get "$out" "https://unpkg.com/lucide-static@latest/icons/${name#lu-}.svg" ;;
    si-*)  get "$out" "https://cdn.jsdelivr.net/npm/simple-icons@latest/icons/${name#si-}.svg" ;;
    k8s-*) k=${name#k8s-}
           get "$out" "$k8s/resources/unlabeled/$k.svg" \
                      "$k8s/infrastructure_components/unlabeled/$k.svg" \
                      "$k8s/control_plane_components/labeled/$k.svg" ;;
    *)     get "$out" "$cncf/$name/icon/color/$name-icon-color.svg" \
                      "$cncf/$name/stacked/color/$name-stacked-color.svg" \
                      "$cncf/$name/horizontal/color/$name-horizontal-color.svg" ;;
  esac || { echo "FAIL  $name (find an SVG by hand and save it as $out)"; failed=1; }
done
exit $failed
