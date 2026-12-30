/* Preserve a snapshot even when a later listing reuses the executable name. */
parse arg filename,fn,fence,listing
body=''
do while lines(filename)>0
  src=linein(filename)
  if strip(src)==fence then do
    do path over .array~of(fn,listing)
      if stream(path,'c','open write replace')<>'READY:' then return 1
      if charout(path,body)<>0 then return 1
      call stream path,'c','close'
      if fn==listing then leave
    end
    return 0
  end
  body=body||src||'0a'x
end
say 'Unclosed source fence in' filename
return 1
