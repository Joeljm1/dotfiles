# function fish_prompt -d "Write out the prompt"
#     # This shows up as USER@HOST /home/user/ >, with the directory colored
#     # $USER and $hostname are set by fish, so you can just use them
#     # instead of using `whoami` and `hostname`
#     printf '%s@%s %s%s%s > ' $USER $hostname \
#         (set_color $fish_color_cwd) (prompt_pwd) (set_color normal)
# end
function cxx-safe --description "Compile modern C++ with sanitizers, hardening, and strict warnings"
    clang++ -std=c++26 -g3 -O1 \
        -fsanitize=address,undefined,leak \
        -fno-omit-frame-pointer -fno-optimize-sibling-calls \
        -fstack-protector-strong -fstack-clash-protection -D_FORTIFY_SOURCE=3 \
        -D_GLIBCXX_ASSERTIONS -D_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_EXTENSIVE \
        -Wall -Wextra -Wpedantic \
        -Wshadow -Wconversion -Wsign-conversion -Wold-style-cast -Wnon-virtual-dtor \
        -Wcast-align -Wnull-dereference -Wdouble-promotion -Wformat=2 -Wimplicit-fallthrough \
        $argv
end

alias pamcan pacman
alias ls 'eza --icons'
alias clear "printf '\033[2J\033[3J\033[1;1H'"
alias racket_langserver 'racket --lib racket-langserver'
# function fish_prompt
#   set_color cyan; echo (pwd)
#   set_color green; echo '> '
# end

function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

alias sdn "shutdown now"

# set -u fish_user_paths $HOME/go/bin $fish_user_paths
# set -u fish_user_paths $HOME/.config/emacs/bin
# set -Ux fish_user_paths $HOME/bin $fish_user_paths

# remove jacket one later
fish_add_path -g ~/scripts/ ~/go/bin/ /opt/cuda/bin ~/.config/emacs/bin /home/joeljm/.local/bin /home/joeljm/mine/bin ~/.config/composer/vendor/bin ~/Android/Sdk/emulator/ ~/Android/Sdk/platform-tools/ /home/joeljm/code/jai/jacket-linux-x64
# nvim to nvim config
alias lazyvim "NVIM_APPNAME=myNvim nvim"
alias mvim "NVIM_APPNAME=mvim nvim"
set -gx EDITOR nvim

# amp
fish_add_path "~/.local/bin"

if status is-login
    if test (tty) = /dev/tty1
        # This block runs only once when you first log in (e.g., at the TTY)
        start-hyprland
    end
end

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/home/joeljm/tmp/google-cloud-sdk/path.fish.inc' ]
    . '/home/joeljm/tmp/google-cloud-sdk/path.fish.inc'
end

# android stuff
set -gx ANDROID_HOME /home/joeljm/Android/Sdk
set -gx ANDROID_SDK_ROOT /home/joeljm/Android/Sdk

if status is-interactive
    # Commands to run in interactive sessions can go here
    set fish_greeting
    zoxide init fish | source
    starship init fish | source
    # enable_transience
    typo init fish | source
    # noctalia completions fish | source
    # mise completion fish | source
    mise activate fish | source
    if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
        cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    end

    source ~/.config/fish/man.fish
    alias cd z
    fish_add_path "/home/joeljm/.iximiuz/labctl/bin"
    fish_add_path "/home/joeljm/.local/share/coursier/bin"
    # labctl completion fish | source
end

# BEGIN opam configuration
# This is useful if you're using opam as it adds:
#   - the correct directories to the PATH
#   - auto-completion for the opam binary
# This section can be safely removed at any time if needed.
test -r '/home/joeljm/.opam/opam-init/init.fish' && source '/home/joeljm/.opam/opam-init/init.fish' >/dev/null 2>/dev/null; or true
# END opam configuration

# Added by Antigravity CLI installer
set -gx PATH "/home/joeljm/.local/bin" $PATH
set -gx PATH "/home/joeljm/.ghcup/bin/" $PATH

set -gx JAVA_HOME /usr/lib/jvm/java-21-openjdk

#spark 
set -gx SPARK_HOME /opt/apache-spark
fish_add_path $SPARK_HOME/bin $SPARK_HOME/sbin

# >>> coursier install directory >>>
set -gx PATH "$PATH:/home/joeljm/.local/share/coursier/bin"
# <<< coursier install directory <<<
