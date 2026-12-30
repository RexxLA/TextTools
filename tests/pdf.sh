#!/bin/sh
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
for version in oo cr; do
mkdir -p "$d/$version/Demo/tex/book"
cd "$d/$version/Demo/tex/book"
cat >../../Demo.tex <<'TEX'
\documentclass{book}
\usepackage{makeidx}
\makeindex
\usepackage{biblatex}
\addbibresource{bibliography.bib}
\begin{document}
\input{Chapter}
\printbibliography
\printindex
\end{document}
TEX
echo '@book{Book, author={Jane Smith}, title={A Book}, year={2026}}' >../../bibliography.bib
printf '# Hello\n\n<!--index-->Alpha here.\n\nFirst[^one] and second[^two] here. Retained sentence.\n\n[^one]: Note.\n[^two]: <!--cite-->[Book]\n' >../../Chapter.md
if [ "$version" = oo ]; then
    set -- rexx "$root/build.rexx"
else
    set -- "$root/crexx/build.sh"
fi
"$@" >../build.log 2>&1 || { tail -30 ../build.log; exit 1; }
pdftotext Demo.pdf ../text
grep -q "Alpha, 1" ../text
grep -q "Retained sentence" ../text
grep -q "Jane Smith" ../text
done
diff "$d/oo/Demo/tex/text" "$d/cr/Demo/tex/text"
echo "PDF text matches"
