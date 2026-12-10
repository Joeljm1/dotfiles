# annotated by dave eddy (@yousuckatprogramming)
# explained - https://youtu.be/D0sG2fj0G4Y
# borrowed heavily from https://grml.org
# converted to fish syntax

# Begin blinking text mode
# I just use bold red here since my terminal has blinking disabled
set -x LESS_TERMCAP_mb (printf '\e[1;31m')

# Begin bold text mode
set -x LESS_TERMCAP_md (printf '\e[1;31m')

# End all special formatting started by mb/md/etc.
set -x LESS_TERMCAP_me (printf '\e[0m')

# End standout mode
set -x LESS_TERMCAP_se (printf '\e[0m')

# Begin standout mode
# search results - bold, yellow foreground, blue background.
set -x LESS_TERMCAP_so (printf '\e[1;33;44m')

# End underline mode
set -x LESS_TERMCAP_ue (printf '\e[0m')

# Begin underline mode
# underline and bold green
set -x LESS_TERMCAP_us (printf '\e[4;1;32m')

# Begin reverse-video mode
set -x LESS_TERMCAP_mr (printf '\e[7m')

# Begin dim/half-bright mode
set -x LESS_TERMCAP_mh (printf '\e[2m')

# Begin subscript mode
# (probably isn't supported)
set -x LESS_TERMCAP_ZN (printf '\e[74m')

# End subscript mode
# (probably isn't supported)
set -x LESS_TERMCAP_ZV (printf '\e[75m')

# Begin superscript mode
# (probably isn't supported)
set -x LESS_TERMCAP_ZO (printf '\e[73m')

# End superscript mode
# (probably isn't supported)
set -x LESS_TERMCAP_ZW (printf '\e[75m')

# Finally wire up `man` to use `less`
# this is usually the default but let's just be sure
# set -x MANPAGER less

# use nvim instead of less
set -x MANPAGER nvim +Man!

# For all using Arch try export MANROFFOPT='-c' this activates Overstrike for me
set -x MANROFFOPT -c
