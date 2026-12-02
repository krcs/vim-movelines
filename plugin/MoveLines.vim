" Vim plugin for moving lines in normal and visual mode.
" Last Change: 2026-12-02
" Maintainer: Krzysztof Cieslak <https://github.com/krcs/vim-movelines>
" License: VIM
" :h license
"
" Installation:
"
" Copy MoveLines.vim into ~/.vim/plugin or $HOME/vimfiles/plugin directory.
"
" For normal mode call MoveLineNormal(direction [, count]).
" For visual mode call MoveLinesVisual(direction [, count]) with a range.
"
" direction - Up, Down, Left, Right: the word or only its first letter,
"             in any case.
" count     - how many lines (up/down) or columns (left/right) to move.
"             Defaults to the count typed before the mapping, e.g. 3<A-j>.
"
" Map keys in your .vimrc / init.vim, for example Alt+hjkl:
"
" nmap <A-k> <Plug>(MoveLineUp)
" nmap <A-j> <Plug>(MoveLineDown)
" nmap <A-h> <Plug>(MoveLineLeft)
" nmap <A-l> <Plug>(MoveLineRight)
"
" xmap <A-k> <Plug>(MoveLinesUp)
" xmap <A-j> <Plug>(MoveLinesDown)
" xmap <A-h> <Plug>(MoveLinesLeft)
" xmap <A-l> <Plug>(MoveLinesRight)
"
" Moving lines never touches registers and ignores your own mappings.
" Each move is a single undo step.

if exists("g:loaded_moveline")
    finish
endif
let g:loaded_moveline = 1

function! s:getDirection(direction)
    if !len(a:direction)
        return ""
    endif

    let direction = tolower(a:direction[0])

    if index([ "u", "d", "l", "r" ], direction) == -1
        return ""
    endif

    return direction
endfunction

" The optional count argument, or the count typed before the mapping.
function! s:getCount(args)
    return len(a:args) ? max([1, a:args[0] + 0]) : v:count1
endfunction

" Move lines first..last up or down by up to `count` lines, stopping at the
" top/bottom of the buffer. Returns the new [first, last], or [] if nothing
" could move.
function! s:moveVertical(first, last, direction, count)
    if a:direction ==# "u"
        let n = min([a:count, a:first - 1])
        if n <= 0
            return []
        endif
        execute "silent " . a:first . "," . a:last . "move " . (a:first - n - 1)
        return [a:first - n, a:last - n]
    endif

    let n = min([a:count, line("$") - a:last])
    if n <= 0
        return []
    endif
    execute "silent " . a:first . "," . a:last . "move " . (a:last + n)
    return [a:first + n, a:last + n]
endfunction

" Select lines first..last linewise again after a visual move.
function! s:reselect(first, last)
    call setpos("'<", [0, a:first, 1, 0])
    call setpos("'>", [0, a:last, 1, 0])
    execute "normal! gv" . (visualmode() ==# "V" ? "" : "V")
endfunction

" Up/Down move the current line. Right inserts spaces before the cursor,
" Left removes whitespace before the cursor (never other text), so the text
" from the cursor onwards moves sideways. The cursor stays on the same text.
function! MoveLineNormal(direction, ...) abort
    if mode() != 'n'
        return 1
    endif

    let direction = s:getDirection(a:direction)
    if !len(direction)
        return 1
    endif

    let cnt = s:getCount(a:000)
    let pos = getcurpos()
    let lnum = pos[1]
    let col = pos[2]

    if direction ==# "u" || direction ==# "d"
        let moved = s:moveVertical(lnum, lnum, direction, cnt)
        if !empty(moved)
            call setpos('.', [0, moved[0], col, pos[3], pos[4]])
        endif
        return 0
    endif

    let line = getline(lnum)
    let before = strpart(line, 0, col - 1)
    let after = strpart(line, col - 1)

    if direction ==# "r"
        call setline(lnum, before . repeat(" ", cnt) . after)
        call cursor(lnum, col + cnt)
    else
        let blank = matchstr(before, '\s\{,' . cnt . '}$')
        if len(blank)
            call setline(lnum, strpart(before, 0, len(before) - len(blank)) . after)
            call cursor(lnum, col - len(blank))
        endif
    endif
    return 0
endfunction

" Up/Down move the selected lines. Right indents them by spaces (blank lines
" are left empty), Left removes leading whitespace. The lines stay selected.
function! MoveLinesVisual(direction, ...) range abort
    let direction = s:getDirection(a:direction)
    if !len(direction)
        return 1
    endif

    let cnt = s:getCount(a:000)
    let first = a:firstline
    let last = a:lastline

    if direction ==# "u" || direction ==# "d"
        let moved = s:moveVertical(first, last, direction, cnt)
        if !empty(moved)
            let [first, last] = moved
        endif
    else
        for lnum in range(first, last)
            let line = getline(lnum)
            if direction ==# "r"
                let new = line ==# "" ? line : repeat(" ", cnt) . line
            else
                let new = substitute(line, '^\s\{,' . cnt . '}', '', '')
            endif
            if new !=# line
                call setline(lnum, new)
            endif
        endfor
    endif

    call s:reselect(first, last)
    return 0
endfunction

nnoremap <silent> <Plug>(MoveLineUp)     :<C-u>call MoveLineNormal("u")<CR>
nnoremap <silent> <Plug>(MoveLineDown)   :<C-u>call MoveLineNormal("d")<CR>
nnoremap <silent> <Plug>(MoveLineLeft)   :<C-u>call MoveLineNormal("l")<CR>
nnoremap <silent> <Plug>(MoveLineRight)  :<C-u>call MoveLineNormal("r")<CR>

xnoremap <silent> <Plug>(MoveLinesUp)    :call MoveLinesVisual("u")<CR>
xnoremap <silent> <Plug>(MoveLinesDown)  :call MoveLinesVisual("d")<CR>
xnoremap <silent> <Plug>(MoveLinesLeft)  :call MoveLinesVisual("l")<CR>
xnoremap <silent> <Plug>(MoveLinesRight) :call MoveLinesVisual("r")<CR>
