::routine decode public
parse arg name
return changestr('\#',changestr('\%',changestr('\_',name,'_'),'%'),'#')
