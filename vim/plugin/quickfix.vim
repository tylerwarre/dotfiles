" Global Variables
let g:qf_callbacks = get(g:, 'qf_callbacks', {})

function s:QfExecuteCallback() abort
    if !exists('b:callback')
        return
    endif

    let l:idx = line('.')
    let l:qf= getqflist()

    if l:idx < 1 || l:idx > len(l:qf)
        return
    endif

    call setqflist([], 'a', {'idx': l:idx})
    let l:item = l:qf[l:idx - 1]

    call call(b:callback, [l:item])
endfunction

function! g:QfRegisterCallback(context, callback) abort
    let g:qf_callbacks[a:context] = a:callback
endfunction

function! g:QfRefreshCallbacks() abort
    if &buftype !=# 'quickfix'
        return
    endif

    let l:ctx = get(getqflist({'context': 1}), 'context', '')

    if !empty(l:ctx) && has_key(g:qf_callbacks, l:ctx)
        let b:callback = g:qf_callbacks[l:ctx]
        nnoremap <buffer> <silent> <CR> :call <SID>QfExecuteCallback()<CR>
    else
        silent! nunmap <buffer> <CR>
        unlet! b:callback
    endif
endfunction

" Opens existing buffer or falls back to disk
function! g:QfOpenFile(qf) abort
    if empty(a:qf)
        return
    endif

    let l:file = bufname(a:qf.bufnr)
    let l:buffer = a:qf.bufnr

    wincmd p
    if l:buffer > 0 && bufloaded(l:buffer)
        execute 'buffer ' . l:buffer
    else
        execute 'edit! ' . fnameescape(l:file)
    endif
endfunction

augroup QfHandler
    autocmd!
    autocmd FileType qf call QfRefreshCallbacks()
    autocmd BufWinEnter quickfix call QfRefreshCallbacks()
    autocmd QuickFixCmdPost * call QfRefreshCallbacks()
augroup END
