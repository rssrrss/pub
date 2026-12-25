# show #RGB / #RRGGBB values on the command line in their own color
typeset -ga _hexcolor_hl=()

_hexcolor_highlight() {
	region_highlight=(${region_highlight:|_hexcolor_hl})
	_hexcolor_hl=()
	local rest=$BUFFER off=0 hex r g b fg s e
	while [[ $rest =~ '#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{3})([^0-9A-Fa-f]|$)' ]]; do
		hex=${match[1]}
		s=$(( off + MBEGIN - 1 ))
		e=$(( s + ${#hex} + 1 ))
		off=$(( off + MBEGIN - 1 + ${#hex} + 1 ))
		rest=${rest[MBEGIN + ${#hex} + 1,-1]}
		(( ${#hex} == 3 )) && hex=${hex[1]}${hex[1]}${hex[2]}${hex[2]}${hex[3]}${hex[3]}
		r=$(( 16#${hex[1,2]} )) g=$(( 16#${hex[3,4]} )) b=$(( 16#${hex[5,6]} ))
		(( r * 299 + g * 587 + b * 114 > 128000 )) && fg=black || fg=white
		_hexcolor_hl+=("$s $e fg=$fg,bg=#$hex")
	done
	region_highlight+=($_hexcolor_hl)
}

autoload -Uz add-zle-hook-widget
add-zle-hook-widget zle-line-pre-redraw _hexcolor_highlight
