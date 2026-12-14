#!/bin/sh
# Builds extension.js from the parts in src/ (Roam loads extension.js).
# Labs are one file each, src/x_<name>.js, added after the core parts.
cd "$(dirname "$0")"
cat src/a_core.js src/b_ops.js src/c_parts.js src/d_views.js src/e_events.js src/f_css.js $(ls src/x_*.js 2>/dev/null) > extension.js
# The two fonts (SIL Open Font License; licenses in fonts/) go inside extension.js, so it loads nothing from outside.
{
  printf 'const FONT_CSS = `'
  for f in fonts/*.woff2; do
    n=$(basename "$f" .woff2)
    case "$n" in
      big-shoulders-display*) fam="Big Shoulders Display" ;;
      instrument-sans*) fam="Instrument Sans" ;;
      *) continue ;;
    esac
    w=$(echo "$n" | sed 's/.*-\([0-9][0-9]*\)-normal$/\1/')
    printf '@font-face{font-family:"%s";font-style:normal;font-weight:%s;font-display:swap;src:url(data:font/woff2;base64,' "$fam" "$w"
    base64 < "$f" | tr -d '\n'
    printf ') format("woff2")}\n'
  done
  printf '`;\n'
} >> extension.js
echo 'export default { onload, onunload };' >> extension.js
