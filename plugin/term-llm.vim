" term-llm.vim - AI-powered code editing via term-llm CLI
" Maintainer: Sam Saffron
" License: MIT

if exists('g:loaded_term_llm')
  finish
endif
let g:loaded_term_llm = 1

lua require('term-llm').setup()
