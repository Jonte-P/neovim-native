" Neovim-Qt GUI-specific settings (loaded after init.lua).
" Use Qt's own font command once its GUI runtime is ready.
if has('win32')
  if exists(':GuiFont') == 2
    GuiFont! Cascadia Mono:h11
  else
    " Fallback for GUI clients that support 'guifont' but not :GuiFont.
    let &guifont = 'Cascadia Mono:h11'
  endif
endif
