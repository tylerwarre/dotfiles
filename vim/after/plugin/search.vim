" Global Variables
let g:search_tool = "vim"

" Global Functions
"" Custom behavior for wiki quickfix
function! s:SearchQf(qf) abort
    echomsg 'Called Search quickfix callback'

    call g:QfOpenFile(a:qf)
endfunction

" Local Functions
function! s:SearchFiles(...) abort
    if a:0 < 1 || a:0 > 2
        echo "Usage: :SearchFiles <pattern> [dir]"
        return
    endif

    let l:pattern = a:1
    let l:dir = a:0 >= 2 ? a:2 : '.'

    if !exists('g:search_tool')
        echomsg "No search tool configured"
        return
    endif

    execute 'silent! setqflist([], "r")'

    if g:search_tool == "vim"
        let l:glob = fnameescape(l:dir) . '/**/*' . l:pattern . '*'
        execute 'silent! vimgrep /\%^/j ' . l:glob
    elseif index(['rg', 'ag', 'grep'], g:search_tool) >= 0
        let l:glob = ' "*' . l:pattern . '*" '
        execute 'silent! grep! --files -g' . l:glob . fnameescape(l:dir)
    endif

    if empty(getqflist())
        echomsg 'No file names contain: ' . l:pattern
        return
    endif

    call setqflist([], 'a', {'context': 'search'})
    copen
    " Passes the first quickfix entry
    " This is needed so we can open the file without moving the cursor
    " and will re-use already open buffer instead of reading from disk
    call g:QfOpenFile(getqflist({'idx': 1, 'items': 1}).items[0])
    call g:QfRefreshCallbacks()
endfunction

function! s:SearchContent(...) abort
    if a:0 < 1 || a:0 > 2
        echo "Usage: :SearchContent <pattern> [dir]"
        return
    endif

    let l:pattern = a:1
    let l:dir = a:0 >= 2 ? a:2 : '.'

    if !exists('g:search_tool')
        echomsg "No search tool configured"
        return
    endif

    execute 'silent! setqflist([], "r")'

    if g:search_tool == "vim"
        let l:glob = '/' . l:pattern . '/j ' . fnameescape(l:dir) . '/**/*'
        execute 'silent! vimgrep ' . l:glob
    elseif index(['rg', 'ag', 'grep'], g:search_tool) >= 0
        let l:glob = ' "' . l:pattern . '" '
        execute 'silent! grep!' . l:glob . fnameescape(l:dir)
    endif

    if !empty(getqflist())
        copen
    else
        echomsg 'No files found mathcing: ' . l:pattern
    endif
endfunction

function! s:PromptSearchFiles() abort
    let l:pattern = input('Find Files: ')
    redraw

    if empty(l:pattern)
        return
    endif

    call <SID>SearchFiles(l:pattern, getcwd())
endfunction

function! s:PromptSearchContent() abort
    let l:pattern = input('Search Files: ')
    redraw

    if empty(l:pattern)
        return
    endif

    call <SID>SearchContent(l:pattern, getcwd())
endfunction

function s:Init() abort
    call g:QfRegisterCallback('search', function('s:SearchQf'))
endfunction

" Commands
command! -nargs=* -complete=file SearchFiles call <SID>SearchFiles(<f-args>)
command! -nargs=* -complete=file SearchContent call <SID>SearchContent(<f-args>)

" Keymaps
nnoremap <leader>ff :call <SID>PromptSearchFiles()<CR>
nnoremap <leader>fs :call <SID>PromptSearchContent()<CR>

call s:Init()
