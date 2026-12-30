/* Return sorted chapter names without the final extension. */
parse arg dir
chapters=.array~new
if SysFileTree(dir'/*.md',files.,'FO')<>0 then raise syntax 40.1 array('SysFileTree')
do i=1 to files.0
  name=filespec('name',files.i)
  chapters~append(left(name,length(name)-3))
end
return chapters~sort
