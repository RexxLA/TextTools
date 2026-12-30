/* Replace only the marker and bracketed key. Preserve surrounding TeX. */
parse arg line
  marker = '\%cite\%{[}'
  outline = ''
  do while pos(marker, line) > 0
    start = pos(marker, line)
    first = start + length(marker)
    finish = pos('{]}', line, first)
    if finish = 0 then leave
    key = strip(substr(line, first, finish - first))
    outline = outline || left(line, start - 1) || '\cite{' || key || '}'
    line = substr(line, finish + 3)
  end
  return outline || line
