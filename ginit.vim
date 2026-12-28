" Neovim-Qt GUI-specific settings.
" The GUI loads this after init.lua; terminal Neovim ignores this file.
if has('win32')
  set guifont=Cascadia\ Mono:h11
endif
