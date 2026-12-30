/* Keep generated Markdown and TeX intact. */
parse arg source
if SysFileTree(source'/*',files.,'FO')<>0 then return 1
do i=1 to files.0
  path=files.i
  if right(path,3)='.md' then iterate
  if right(path,4)='.tex' then if SysFileExists(left(path,length(path)-4)'.md') then iterate
  'cp' quote(path) '.'
  if rc<>0 then return 1
end
do dir over .array~of('charts','images','svg','examples','operation')
  if SysIsFileDirectory(source'/'dir) then do
    'cp -RL' quote(source'/'dir) '.'
    if rc<>0 then return 1
  end
end
return 0
::requires "quote.rexx"
