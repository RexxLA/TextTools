/* Preserve the original invocation from tex/book. */
parse source . . script
entry=filespec('location',script)'oorexx/build.rexx'
call (entry) arg(1)
exit result
