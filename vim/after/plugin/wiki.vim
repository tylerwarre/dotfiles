" Global Variables
let g:wiki_dir = ""

" Global Functions
"" Custom behavior for wiki quickfix
function! s:WikiQf(qf) abort
    echomsg 'Called Wiki quickfix callback'
    let l:file = bufname(a:qf.bufnr)
    if empty(l:file)
        return
    endif

    " Find existing help window if present
    let l:help_win = 0
    for l:w in range(1, winnr('$'))
        if getwinvar(l:w, '&buftype') ==# 'help'
            let l:help_win = l:w
            break
        endif
    endfor

    " Reuse help window of create a new one
    if l:help_win > 0
        execute l:help_win . 'wincmd w'
    else
        wincmd p
        topleft new
    endif

    execute 'edit! ' . fnameescape(l:file)
    setlocal modifiable noreadonly
    setlocal buftype=help filetype=help readonly nomodifiable
    call cursor(a:qf.lnum, a:qf.col)
endfunction

" Local Functions
"" Get the OS specific wiki directory
function! s:WikiGetDir() abort
	if has("win32") || has("win64")
		return expand('~\vimfiles\data\wiki\')
	else
		return expand('~\.vim\data\wiki\')
    endif
endfunction()

"" Open the wiki page in a new or existing help window
function! s:WikiOpen(match) abort
    let l:match_f = g:wiki_dir . a:match[1]
    let l:match_cmd = a:match[2]

    " Find existing help window if present
    let l:help_win = -1
    for l:w in range(1, winnr('$'))
        if getwinvar(l:w, '&buftype') ==# 'help'
            let l:help_win = l:w
            break
        endif
    endfor

    " Reuse help window of create a new one
    if l:help_win != -1
        execute l:help_win . 'wincmd w'
    else
        topleft new
    endif

    setlocal modifiable noreadonly
    execute 'edit ' . fnameescape(l:match_f)
    setlocal buftype=help filetype=help readonly nomodifiable
    silent! execute l:match_cmd
    normal! zt
endfunction

"" Assigns a rank to matches. Lower is better
function! s:WikiRankMatches(list, query) abort
    " Built-in assumption that strings in the list are less than 100
    " characters
    for l:i in range(len(a:list))
        let l:tag = a:list[l:i][0]

        if l:tag ==? a:query
            call add(a:list[l:i], 1)
        elseif stridx(tolower(l:tag), tolower(a:query)) == 0
            call add(a:list[l:i], 100 + s:WikiRankSortBonus(l:tag, a:query))
        elseif stridx(tolower(l:tag), tolower(a:query)) != -1
            call add(a:list[l:i], 200 + s:WikiRankSortBonus(l:tag, a:query))
        else
            call add(a:list[l:i], 1000)
        endif
    endfor

    " Sort based on the lowest rank (4th index)
    call sort(a:list, {a, b -> a[3] - b[3]})

    return a:list
endfunction

"" Gives a bonus for strings that match more of the haystack
function! s:WikiRankSortBonus(haystack, needle) abort
    let l:substring = matchstr(a:haystack, '\%(' . a:needle . '\)\+')
    if strchars(a:haystack) > strchars(l:substring)
        return strchars(a:haystack) - strchars(l:substring)
    else
        return strchars(l:substring) - strchars(a:haystack)
    endif
endfunction

"" Generate wiki tags
function! s:WikiGen() abort
    if isdirectory(g:wiki_dir)
        execute 'helptags ' . g:wiki_dir
        echomsg 'Generated wiki tags'
    else
        echomsg 'Wiki directory does not exists: ' . g:wiki_dir
    endif
endfunction

"" Mimic vim help function for wiki tags
function! s:WikiHelp(query) abort
    let l:wiki_tags = g:wiki_dir . 'tags'
    " Ensure the wiki tags file exists
    if !filereadable(l:wiki_tags)
        echomsg 'Wiki tags does not exists: ' . l:wiki_tags
        return
    endif

    let l:tags = []
    " Extract tags from the tag file
    for l:line in readfile(l:wiki_tags)
        " Skip tagfile metadata lines and empty lines
        if l:line =~# '^!_TAG_' || empty(l:line)
            continue
        endif

        let l:parts = split(l:line, "\t") 
        if len(l:parts) < 3
            continue
        endif

        let l:tag = l:parts[0]
        let l:file = l:parts[1]
        let l:cmd = join(l:parts[2:], "\t")

        if stridx(tolower(l:tag), tolower(a:query)) != -1
            call add(l:tags, [l:tag, l:file, l:cmd])
        endif
    endfor

    let l:matches = s:WikiRankMatches(l:tags, a:query)

    if len(l:matches) > 0
        let l:match = l:matches[0]
        call s:WikiOpen(l:match)
    else
        echomsg "No wiki entry found for: " . a:query
    endif
endfunction

"" Search the content of all wiki files
function! s:WikiSearch(...) abort
    if a:0 != 1
        echo "Usage: :WikiSearch <pattern>"
        return
    endif

    let l:pattern = a:1
    let l:dir = g:wiki_dir

    if !exists('g:search_tool')
        echomsg "No search tool configured"
        return
    endif

    execute 'silent! setqflist([], "r")'


    if g:search_tool == "vim"
        " /j flag used to not open first entry immediatly
        let l:glob = ' /' . l:pattern . '/j ' . fnameescape(l:dir) . '/**/*'
        let l:save_ignore = &wildignore
        set wildignore+=tags,*/tags

        try
            execute 'silent! vimgrep' . l:glob
        finally
            let &wildignore = l:save_ignore
        endtry
    elseif index(['rg', 'ag', 'grep'], g:search_tool) >= 0
        let l:glob = ' "' . l:pattern . '" '
        execute 'silent! grep! -g "!{tags}"' . l:glob . fnameescape(l:dir)
    endif

    if empty(getqflist())
        echomsg 'No wiki entries contain: ' . l:pattern
        return
    endif

    call setqflist([], 'a', {'context': 'wiki'})
    copen
    call g:QfRefreshCallbacks()
endfunction

"" Return a list of wiki tags for autocomplete
function! s:WikiAutoComplete(arglead, cmdline, cursorpos) abort
    let l:wiki_tags = g:wiki_dir . 'tags'
    " Ensure the wiki tags file exists
    if !filereadable(l:wiki_tags)
        return []
    endif

    let l:tags = []
    " Extract tags from the tag file
    for l:line in readfile(l:wiki_tags)
        " Skip tagfile metadata lines and empty lines
        if l:line =~# '^!_TAG_' || empty(l:line)
            continue
        endif

        let l:tag = split(l:line, "\t")[0]
        if empty(a:arglead) || stridx(tolower(l:tag), tolower(a:arglead)) == 0
            call add(l:tags, l:tag)
        endif
    endfor

    return l:tags
endfunction

function! s:Init() abort
    let g:wiki_dir = fnameescape(s:WikiGetDir())
    silent call s:WikiGen()
    call g:QfRegisterCallback('wiki', function('s:WikiQf'))
endfunction


" Custom Commands
command! WikiGen call <SID>WikiGen(<f-args>)
command! -nargs=1 -complete=customlist,<SID>WikiAutoComplete Wiki call <SID>WikiHelp(<q-args>)
command! -nargs=* -complete=file WikiSearch call <SID>WikiSearch(<f-args>)
command! -nargs=* -complete=file WikiS call <SID>WikiSearch(<f-args>)

call s:Init()

