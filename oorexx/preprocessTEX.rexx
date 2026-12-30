/* rexx preprocessTEX: procedure */
parse arg filename
outfile=filename'.tex'
filename=filename'.texin'
call lineout outfile,'%preprocessed texin',1
do while lines(filename)
  line=linein(filename)
  tbidpos=pos('\{\#tbl:id\}',line)
  if tbidpos>0 then do
    line=changestr('\{\#tbl:id\}',line,'')
  end
  ixpos=pos('\%index\%',line)
  if ixpos>0 then line="replaceindices"(line)
  ixpos=pos('\%indexm\%',line)
  if ixpos>0 then line="replacemultiindices"(line)
  ixpos=pos('\%cite\%',line)
  if ixpos>0 then line="replacecites"(line)
  ixpos=pos('\hyperlink{',line)
  if ixpos>0 then line="replaceHyperlink"(line)
  ixpos=pos('\%includesource',line)
  if ixpos>0 then line="includelisting"(line)
  ixpos=pos('\%listasm',line)
  if ixpos>0 then line="includeasm"(line)
  ixpos=pos('\%splice\%',line)
  if ixpos>0 then line="replaceSplice"(line)
  ixpos=pos('\%ntsplice\%',line)
  if ixpos>0 then return 1

  do name over .array~of('Rexx','Rexx-','cRexx','cRexx-','cREXX','cREXX-')
    replacement='\crexx{}'
    if left(name,1)='R' then replacement='\rexx{}'
    if right(name,1)='-' then replacement=replacement'-'
    do while wordpos(name,line)>0
      p=wordpos(name,line)
      line=subword(line,1,p-1) replacement subword(line,p+1)
    end
  end
  if lineout(outfile,line)<>0 then return 1
end
call stream filename,'c','close'
return lineout(outfile)
