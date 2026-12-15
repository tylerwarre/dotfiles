function! s:SearchFiles(...) abort
	if a:0 < 1 || a:0 > 2
		echo "Usage: :SearchFiles <pattern> [dir]"
		return
	endif

	let l:pattern = a:1
	let l:dir = a:0 >= 2 ? a:2 : '.'

	if !exists('g:tool_search')
		echomsg "No search tool configured"
		return
	endif

	execute 'silent! setqflist([], "r")'

	if g:tool_search == "vim"
		let l:glob = fnameescape(l:dir) . '/**/*' . l:pattern . '*'
		execute 'silent! vimgrep /\%^/ ' . l:glob
	elseif index(['rg', 'ag', 'grep'], g:tool_search) >= 0
		let l:glob = ' "*' . l:pattern . '*" '
		execute 'silent! grep --files -g' . l:glob . fnameescape(l:dir)
	endif

	if !empty(getqflist())
		copen
	else
		echomsg 'No files found mathcing: ' . l:pattern
	endif
endfunction

function! s:SearchContent(...) abort
	if a:0 < 1 || a:0 > 2
		echo "Usage: :SearchContent <pattern> [dir]"
		return
	endif

	let l:pattern = a:1
	let l:dir = a:0 >= 2 ? a:2 : '.'

	if !exists('g:tool_search')
		echomsg "No search tool configured"
		return
	endif

	execute 'silent! setqflist([], "r")'

	if g:tool_search == "vim"
		let l:glob = l:pattern . ' ' . fnameescape(l:dir) . '/**/*'
		execute 'silent! vimgrep ' . l:glob
	elseif index(['rg', 'ag', 'grep'], g:tool_search) >= 0
		let l:glob = ' "' . l:pattern . '" '
		execute 'silent! grep' . l:glob . fnameescape(l:dir)
	endif

	if !empty(getqflist())
		copen
	else
		echomsg 'No files found mathcing: ' . l:pattern
	endif
endfunction

function! s:PromptSearchFiles() abort
	let l:pattern = input('Find Files: ')

	if empty(l:pattern)
		return
	endif

	call <SID>SearchFiles(l:pattern, getcwd())
endfunction

function! s:PromptSearchContent() abort
	let l:pattern = input('Search Files: ')

	if empty(l:pattern)
		return
	endif

	call <SID>SearchContent(l:pattern, getcwd())
endfunction

" Commands
command! -nargs=* -complete=file SearchFiles call <SID>SearchFiles(<f-args>)
command! -nargs=* -complete=file SearchContent call <SID>SearchContent(<f-args>)

" Keymaps
nnoremap <leader>ff :call <SID>PromptSearchFiles()<CR>
nnoremap <leader>fs :call <SID>PromptSearchContent()<CR>

