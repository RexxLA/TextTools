/* Refresh index and bibliography twice, then settle references. */
parse arg title
pdf=title'.pdf'
if SysFileExists(pdf) then if SysFileDelete(pdf)<>0 then return 1
do pass=1 to 5
  'xelatex --no-pdf -shell-escape -interaction=nonstopmode -halt-on-error' quote(title'.tex')
  if rc<>0 then return 1
  if pass<=2 then do
    'makeindex' quote(title)
    if rc<>0 then return 1
    if pos(', 0 rejected).',readlog(title'.ilg'))=0 then return 1
    'biber' quote(title)
    if rc<>0 then return 1
  end
  else do
    log=readlog(title'.log')
    if log='' then return 1
    if pos('Rerun to get cross-references right',log)=0 & pos('Rerun to get outlines right',log)=0 then leave
    if pass=5 then return 1
  end
end
'xdvipdfmx -V 1.7' quote(title'.xdv')
return rc<>0 | \SysFileExists(pdf)

readlog: procedure
parse arg path
if \SysFileExists(path) then return ''
data=charin(path,1,chars(path))
call stream path,'c','close'
return data
::requires "quote.rexx"
