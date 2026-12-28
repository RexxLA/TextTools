/* write the sourcefile that is between the three backticks */
/* the filename is given in an html comment                 */
/* writeSourceFile: procedure */
parse arg filename fnout
if stream(fnout,'c','open write replace') <> 'READY:' then do
  say 'Cannot open listing for output:' fnout
  exit 1
end
do forever
  src=linein(filename)
  if src='```' then leave
  call lineout fnout,src
end
call stream fnout,'c','close'
return
