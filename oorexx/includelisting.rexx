/* Keep the caption escaped while using literal paths and labels. */
parse arg line
parse var line 'includesource=' payload '\%'
parse var payload fn ':' language ':' listing
if listing='' then listing=fn
if lower(language)='bat' then language='{[WinXP]command.com}'
return '\lstinputlisting[language='language',label='decode(fn)',caption='fn']{\detokenize{'decode(listing)'}}'
::requires "decode.rexx"
