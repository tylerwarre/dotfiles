
command -complete=custom,<SID>GetSnippets -nargs=1 Snippets :call <SID>Snippets(<f-args>)
fun s:GetSnippets(A,L,P)
	if has("win32") || has("win64")
		return system('dir /B /A-D ' . expand($HOME) . '\vimfiles\data\snippets\')
	else
		return system('ls -1 ' . expand($HOME) . '/.vim/data/snippets/')
	endif
endfunction

function s:Snippets(file)
	echo a:file
	if has("win32") || has("win64")
		execute 'r' expand($HOME) . '\vimfiles\data\snippets\' . a:file
	else
		execute 'r' expand($HOME) . '/.vim/data/snippets/' . a:file
	endif
endfunction

