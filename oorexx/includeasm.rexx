/* Include an external assembler listing. */
parse arg line
parse var line '\%listasm\%' fn
return '\lstinputlisting[language=rxas,label='fn',caption='fn']{\detokenize{'decode(fn)'}}'
::requires "decode.rexx"
