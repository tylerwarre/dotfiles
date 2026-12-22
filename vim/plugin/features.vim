let g:tool_search = "vim"

function! s:DetectSearchTool() abort
    if executable('rg')
        let g:tool_search = "rg"
        set grepprg=rg\ --vimgrep\ --smart-case\ --follow
        set grepformat=%f:%l:%c:%m
    elseif executable('ag') 
        let g:tool_search = "ag"
        set grepprg=rg\ --vimgrep\ --smart-case\ --follow
        set grepformat=%f:%l:%c:%m
    elseif executable('grep')
        let g:tool_search = "grep"
        set grepprg=grep\ -rnH\ $*
        set grepformat=%f:%l:%m
    else
        let g:tool_search = "vim"
    endif
endfunction

call s:DetectSearchTool()
