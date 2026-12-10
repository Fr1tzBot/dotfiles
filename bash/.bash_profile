#!/usr/bin/env bash


#if not running interactively, dont do anything
[ -z "$PS1" ] && return

#function to check if program is in path
has() { type -p "$1" >/dev/null; }

#add a directory to path
appendPath() { if [ -d "$1" ] ; then PATH="$PATH:$1"; fi }
prependPath() { if [ -d "$1" ] ; then PATH="$1:$PATH"; fi }

#add a brew directory to path
brewPath() { prependPath "$prefix$1"; }

setPath() {
    #Notify if PATH is already set
    if [ -n "$PATH" ] ; then
        #if set, replace it
        #printf '\033[31mWARNING: reset path from %s \033[39m\n' "$PATH"
        OLD_PATH=$PATH
        export PATH=""
    fi

    #Set Base PATH
    basePaths=(
        "$HOME/bin"
        "/usr/local/bin"
        "/usr/local/sbin"
        "/usr/bin"
        "/usr/sbin"
        "/sbin"
        "/data/data/com.termux/files/usr/bin"
        "/bin"
        "$HOME/.cargo/bin"
        "$HOME/.local/bin"
        "$HOME/scoop/shims"
        "/opt/cuda/bin"
        "/usr/bin/core_perl"
        "/usr/bin/vendor_perl"
        "/usr/lib/jvm/default/bin"
        "$HOME/.local/share/gem/ruby/3.3.0/bin"
        "/c/WINDOWS/System32/WindowsPowershell/v1.0"
        "/c/WINDOWS"
        "/c/WINDOWS/System32"
        "/opt/X11/bin"
        "/Applications/Firefox.app/Contents/MacOS"
        "/Applications/Discord.app/Contents/MacOS"
        "/Applications/Wireshark.app/Contents/MacOS"
        "/Applications/MATLAB_R2024a.app/bin"
    )

    for i in "${basePaths[@]}" ; do
        case "$i" in
            "/bin")
                #set PATH so it includes homebrew bins if they exists, otherwise add /bin
                if [ -f "/opt/homebrew/bin/brew" ] ; then
                    eval "$(/opt/homebrew/bin/brew shellenv)"
                elif [ -f "/usr/local/bin/brew" ] ; then
                    eval "$(/usr/local/bin/brew shellenv)"
                elif [ -z "$TERMUX_VERSION" ] ; then
                    appendPath "/bin"
                fi ;;
            *)
                appendPath "$i" ;;
        esac
    done

    #Set PATH So it includes individual brew app bins
    if has brew ; then
        prefix="$(brew --prefix)"
        brewPaths=(
            #Add editors to the end
            "/opt/ed/libexec/gnubin"
            "/opt/gnu-sed/libexec/gnubin"
            #Add Basic Utils
            "/opt/bison/bin"
            "/opt/man-db/libexec/bin"
            #Add languages next
            "/opt/gawk/libexec/gnubin"
            "/opt/ruby/bin"
            "/opt/python@3.10/bin"
            "/opt/python@3.10/libexec/bin"
            "/opt/openjdk@17/bin"
            "/lib/ruby/gems/3.4.0/bin"
            #Add archive tools
            "/opt/zip/bin"
            "/opt/unzip/bin"
            "/opt/gnu-tar/libexec/gnubin"
            "/opt/pax/bin"
            #Add basic utilities finally
            "/opt/llvm/bin"
            "/opt/curl/bin"
            "/opt/m4/bin"
            "/opt/uutils-findutils/libexec/uubin"
            "/opt/binutils/bin"
            "/opt/gnu-which/libexec/gnubin"
            "/opt/gnu-time/libexec/gnubin"
            "/opt/ncurses/bin"
            "/opt/make/libexec/gnubin"
            "/opt/grep/libexec/gnubin"
            "/opt/util-linux/bin"
            "/opt/uutils-coreutils/libexec/uubin"
        )

        for i in "${brewPaths[@]}" ; do
            brewPath "$i"
        done

        #load brew bash completion script
        [[ -r "$prefix/etc/profile.d/bash_completion.sh" ]] && . "$prefix/etc/profile.d/bash_completion.sh"


        if [ "$(has arch && arch)" = "i386" ] ; then
            export BASH_SILENCE_DEPRECATION_WARNING=1
        fi
    fi

    #Export env variables
    export PATH="$PATH"
    checkPath "$OLD_PATH"
}

# Don't touch PATH on nixos
if [ ! -e /etc/NIXOS ] && ! has nix ; then
    setPath
else
    appendPath "$HOME/bin"
fi

unset setPath

# doas root command completion
has doas && complete -F _root_command doas

#dfm completion
_dfm() {
    local cur=${COMP_WORDS[COMP_CWORD]}

    if (( COMP_CWORD == 1 )); then
        local cmds
        cmds=$(compgen -c -- "dfm-" | sed 's/^dfm-//' | sort -u)
        mapfile -t COMPREPLY < <(compgen -W "$cmds" -- "$cur")
    fi
}

complete -F _dfm dfm
complete -W "" dfm-deploy dfm-nixdeploy dfm-update

if [ "$COLUMNS" -gt 70 ] ; then
    export PS1="\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ "
    # (for zsh) export PS1="%B%F{green}%n%f%b%B%F{green}@%f%b%B%F{green}%m%f%b:%F{blue}%~%f$ "
else
    export PS1="\[\e[0;32m\]\w\[\e[0m\] \[\e[0;97m\]\$\[\e[0m\] "
fi
export MANPATH

if has nvim ; then
    EDITOR=$(command -v "nvim")
elif has vim ; then
    EDITOR=$(command -v "vim")
elif has nano ; then
    EDITOR=$(command -v "nano")
fi

if has sops ; then
    if has nvim ; then
        export SOPS_EDITOR="$EDITOR -n -i NONE"
    elif has vim ; then
        export SOPS_EDITOR="$EDITOR -n -i NONE -c 'set noundofile nobackup nowritebackup'"
    elif has nano ; then
        export SOPS_EDITOR="$EDITOR -I"
    fi
fi

has "wayland-scanner" && export ELECTRON_OZONE_PLATFORM_HINT="wayland"

export EDITOR
has java && export CPPFLAGS="-I$prefix/opt/openjdk@17/include"
has java && has niri && export _JAVA_AWT_WM_NONREPARENTING=1
has systemctl && export XDG_CONFIG_HOME="$HOME/.config"
#Source remaining files
if has dircolors ; then
    eval "$(dircolors "$HOME/.dir_colors")"
fi

has direnv && eval "$(direnv hook bash)"

#Large histfile and histfilesize values, but not unlimitted
HISTSIZE=250000
HISTFILESIZE=800000

bind 'set mark-symlinked-directories on' #put a slash at the end of symlinked directories (cuz dropbox)
shopt -s dotglob
shopt -s cdspell


if [ -f "$HOME/.bash_aliases" ] ; then
    source "$HOME/.bash_aliases"
fi

if [ -f "$HOME/.osspecific" ] ; then
    source "$HOME/.osspecific"
fi

if [ -f "$HOME/.launchscripts" ] ; then
    source "$HOME/.launchscripts"
fi

