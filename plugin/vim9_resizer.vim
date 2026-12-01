if !has('vim9script') ||  v:version < 900
  finish
endif

if exists('g:loaded_vim9_resizer')
  finish
endif

vim9script
g:loaded_vim9_resizer = true

import autoload '../autoload/vim9_resizer.vim'

command! -nargs=0 Resizer vim9_resizer.Start()
nnoremap <silent> <Plug>(Resizer) <ScriptCmd>vim9_resizer.Start()<cr>
