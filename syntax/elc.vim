if exists("b:current_syntax")
  finish
endif

" Keywords
syn keyword elcKeyword      func struct enum union
syn keyword elcStorage      static const
syn keyword elcConditional  if else switch case default
syn keyword elcRepeat       for while do
syn keyword elcStatement    return break continue goto defer

" Preprocessor (#header, #include)
syn match   elcPreProc      "^\s*#\s*\(header\|include\|define\|ifdef\|ifndef\|endif\)\>"

" Built-in Types
syn keyword elcType         void char short int long float double signed unsigned bool
syn keyword elcType         size_t int8_t int16_t int32_t int64_t uint8_t uint16_t uint32_t uint64_t

" Namespaces, Functions, Custom Types
syn match   elcNamespace    "\<[a-zA-Z_][a-zA-Z0-9_]*\ze::"
syn match   elcFunction     "\<func\s\+\([a-zA-Z_][a-zA-Z0-9_]*::\)*\zs[a-zA-Z_][a-zA-Z0-9_]*\ze"
syn match   elcFunction     "\<[a-zA-Z_][a-zA-Z0-9_]*\ze\s*\(::<\|\s*(\)"
syn match   elcCustomType   "\<[A-Z][a-zA-Z0-9_]*\>"

" Attributes ([[extern::linkname("...")]])
syn region  elcAttribute    start="\[\[" end="\]\]" contains=elcString,elcNamespace,elcNumber

" Designated Initializer Fields (.name = ...)
syn match   elcField        "\.\zs[a-zA-Z_][a-zA-Z0-9_]*\ze\s*="

" Operators
syn match   elcOperator     "->"
syn match   elcOperator     "::"
syn match   elcOperator     "[+\-*/%=!<>&|^~?]"

" Literals
syn region  elcString       start=+"+ skip=+\\\\\|\\"+ end=+"+ contains=elcSpecial
syn match   elcSpecial      display contained "\\\(x\x\+\|\o\{1,3}\|.\|$\)"
syn match   elcSpecial      display contained "%\(d\|s\|f\|c\|p\|x\|u\|zu\|lld\)"
syn match   elcCharacter    "'[^\\]'"
syn match   elcCharacter    "'\\.'"
syn match   elcNumber       "\<\d\+\(\.\d\+\)\?\([fFuUlL]\+\)\?\>"
syn match   elcNumber       "\<0[xX]\x\+\([uUlL]\+\)\?\>"
syn keyword elcBoolean      true false NULL nullptr

" Comments
syn region  elcComment      start="//" end="$" keepend contains=elcTodo
syn region  elcComment      start="/\*" end="\*/" contains=elcTodo
syn keyword elcTodo         contained TODO FIXME XXX NOTE

" Highlight Links
hi def link elcKeyword      Keyword
hi def link elcStorage      StorageClass
hi def link elcConditional  Conditional
hi def link elcRepeat       Repeat
hi def link elcStatement    Statement
hi def link elcPreProc      PreProc
hi def link elcType         Type
hi def link elcCustomType   Type
hi def link elcNamespace    Identifier
hi def link elcFunction     Function
hi def link elcAttribute    PreCondit
hi def link elcField        Identifier
hi def link elcOperator     Operator
hi def link elcString       String
hi def link elcSpecial      SpecialChar
hi def link elcCharacter    Character
hi def link elcNumber       Number
hi def link elcBoolean      Boolean
hi def link elcComment      Comment
hi def link elcTodo         Todo

let b:current_syntax = "elc"
