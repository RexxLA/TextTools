/* Translate publication comments and extract fenced listings. */
parse arg outfile
filename='../../'outfile
chapter=left(outfile,length(outfile)-3)
serial=0
if stream(outfile,'c','open write replace')<>'READY:' then return 1
call lineout outfile,'<!--preprocessed md-->'
do while lines(filename)>0
  line=linein(filename)
  line=changestr('<!--index-->',line,'%index%')
  line=changestr('<!--index:',line,'%indexm%')
  line=changestr('<!--cite-->',line,'%cite%')
  if left(line,3)='```' then do
    count=3
    do while substr(line,count+1,1)='`'
      count=count+1
    end
    fence=left(line,count)
    info=substr(line,count+1)
    parse var info language '<!--' fn '-->'
    language=strip(language)
    if language='' then language='bash'
    serial=serial+1
    listing=chapter'-code-'serial'.txt'
    fn=strip(fn)
    if fn='' then fn=listing
    if fn='.' | fn='..' | pos('/',fn)>0 | pos('\',fn)>0 then return 1
    if "writeSourceFile"(filename,fn,fence,listing)<>0 then return 1
    line='0a'x'%includesource='fn':'language':'listing'%' || '0a'x
  end
  else if left(line,10)='<!--splice' then do
    parse var line '<!--splice--' program '-->'
    line='0a'x'```{=latex}' || '0a'x || "replaceSplice"('\%splice\%'strip(program)) || '0a'x || '```' || '0a'x
  end
  else if left(line,11)='<!--listasm' then do
    parse var line '<!--listasm--' program '-->'
    line='%listasm%'strip(program)
  end
  if lineout(outfile,line)<>0 then return 1
end
call stream filename,'c','close'
return lineout(outfile)
