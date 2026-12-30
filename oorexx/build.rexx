/* Run from the publication's tex/book directory. */
parse arg options
mode='build'
if word(options,1)='prepare' | word(options,1)='build' then do
  parse var options mode options
end
do i=1 to words(options)
  if mode='prepare' | wordpos(word(options,i),'-copy -crexx -show')=0 then exit 2
end
work=directory()
source=directory('../..')
call directory work
title=filespec('name',source)
chapters="getMarkdownFilenames"(source)
do chapter over chapters
  say 'Chapter:' chapter
  if "erasefiles"(chapter)<>0 then exit 1
  if "preprocessMD"(chapter'.md')<>0 then exit 1
  'pandoc -f markdown+latex_macros-yaml_metadata_block -t latex --top-level-division=chapter --wrap=none --syntax-highlighting=none' quote(work'/'chapter'.md') '-o' quote(work'/'chapter'.texin')
  if rc<>0 then exit 1
  if "preprocessTEX"(chapter)<>0 then exit 1
end
if "copyassets"(source)<>0 then exit 1
if mode='prepare' then exit 0
if "builddocument"(title)<>0 then exit 1
status=0
pdf=quote(work'/'title'.pdf')
do i=1 to words(options)
  if status<>0 & word(options,i)<>'-show' then iterate
  select
    when word(options,i)='-copy' then do
      dest=value('CLOUDDRIVE',,'ENVIRONMENT')
      dest=changestr('\ ',dest,' ')
      if dest='' then do
        say 'Set CLOUDDRIVE to the destination directory for -copy.'
        status=2
        iterate
      end
      'cp' pdf quote(dest'/'title'.pdf')
    end
    when word(options,i)='-crexx' then 'scp' pdf 'netrexx@rexxla.org:files/crexx/docs'
    otherwise do
      address system 'uname -s' with output stem os.
      if os.1='Darwin' then 'open' pdf
    end
  end
  if rc<>0 & status=0 then status=rc
end
exit status
::requires "quote.rexx"
