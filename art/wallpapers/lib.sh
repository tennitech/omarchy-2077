# Shared by art/wallpapers/render and render-video: temp dir, cleanup, the SVG rasteriser.
# shellcheck shell=bash disable=SC2034  # here, root and names are for the scripts that source this
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
names=(1-neon-bars 2-wire-city 3-data-wall)

browser=
for b in chromium google-chrome chromium-browser google-chrome-stable; do
  if command -v "$b" >/dev/null; then browser=$b; break; fi
done
[[ -n $browser ]] || { echo "art/wallpapers: need chromium or google-chrome to rasterise the SVG" >&2; exit 1; }
python3 -c 'import numpy, PIL' 2>/dev/null || { echo "art/wallpapers: need python3 with numpy and Pillow" >&2; exit 1; }

tmp=$(mktemp -d)
cleanup() {
  local j
  for j in $(jobs -p); do kill -KILL -- "-$j" 2>/dev/null || kill "$j" 2>/dev/null || true; done
  wait 2>/dev/null || true
  rm -rf "$tmp"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# raster <svg> <png> <WxH> [profile]   transparent where the SVG draws nothing
raster() {
  local w=${3%x*} h=${3#*x}
  setsid "$browser" --headless=new --no-sandbox --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --default-background-color=00000000 --user-data-dir="$tmp/profile${4:-}" \
    --window-size="$w,$h" --screenshot="$2" "file://$1" >/dev/null 2>&1
  [[ -s $2 ]] || { echo "art/wallpapers: rasteriser produced no file for $2" >&2; exit 1; }
}

# shot <png> <WxH> <scene.py args...>
shot() {
  local png=$1 size=$2 svg; shift 2
  svg=${png%.png}.svg
  python3 "$here/scene.py" "$@" --size "$size" >"$svg"
  raster "$svg" "$png" "$size" "${png//[^0-9a-z]/}"
}
