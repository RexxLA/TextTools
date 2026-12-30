/* Discard intermediates before regenerating a chapter. */
parse arg chapter
do ext over .array~of('.md','.texin','.tex')
  path=chapter||ext
  if SysFileExists(path) then if SysFileDelete(path)<>0 then return 1
end
return 0
