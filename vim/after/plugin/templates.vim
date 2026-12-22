command -complete=custom,<SID>GetTemplates -nargs=1 Templates :call <SID>Templates(<f-args>)
fun s:GetTemplates(A,L,P)
	if has("win32") || has("win64")
		return system('dir /B /A-D ' . expand($HOME) . '\vimfiles\data\templates\')
	else
		return system('ls -1 ' . expand($HOME) . '/.vim/data/templates/')
	endif
endfunction

function s:Templates(file)
	echo a:file
	if has("win32") || has("win64")
		execute 'r' expand($HOME) . '\vimfiles\data\templates\' . a:file
	else
		execute 'r' expand($HOME) . '/.vim/data/templates/' . a:file
	endif
endfunction
