#!/bin/sh
# Symmetric gpg encrypt/decrypt filter. 
# Compatible with emil editor and Beorg iPhone app.
#
set -eu

usage() {
    cat >&2 <<'EOF'
usage: n-gpg.sh MODE     reads stdin, writes stdout

  -e     encrypt   text in, ASCII-armored ciphertext out (prompts for a passphrase)
  -d     decrypt   OpenPGP message in, text out

EOF
    exit "${1:-1}"
}

mode=
case ${1-} in
    -e)          mode=encrypt ;;
    -d)          mode=decrypt ;;
    -h | --help) usage 0 ;;
    *)           usage ;;
esac
[ $# -eq 1 ] || usage

# pinentry is run by gpg-agent, which has no controlling terminal, so GPG_TTY
# must name the real device. Take it from stderr, or from ps if stderr is a
# pipe (as under emil); leave it empty when there's no terminal at all.
if [ -z "${GPG_TTY-}" ]; then
    GPG_TTY=$(tty <&2 2>/dev/null) || GPG_TTY=
    if [ -z "$GPG_TTY" ]; then
        t=$(ps -o tty= -p $$ 2>/dev/null) || t=
        t=$(printf '%s' "$t" | tr -d ' ')
        case $t in
            '' | '?' | '??' | -) ;;
            /*) [ -c "$t" ] && GPG_TTY=$t ;;
            *)  [ -c "/dev/$t" ] && GPG_TTY=/dev/$t ;;
        esac
    fi
fi
export GPG_TTY

# Run gpg with its output captured in $p and its messages in $err, releasing
# the output on fd 4 (the real stdout) only if gpg exited 0. The trailing "x"
# keeps $(...) from stripping trailing newlines. The 6 prepended bytes for
# -bd are the tag-3 packet gpg needs: v4, AES256 (9), simple S2K (0), SHA-256 (8).
exec 4>&1
if err=$(
    {
        case $mode in
        encrypt)
            p=$(gpg --quiet --symmetric --armor 2>&3 3>&- 4>&- && printf x) || exit
            ;;
        decrypt)
            p=$(gpg --quiet --decrypt 2>&3 3>&- 4>&- && printf x) || exit
            ;;
        esac
        printf '%s' "${p%x}" >&4
    } 3>&1
); then
    if [ -t 2 ] && [ -n "$err" ]; then
        printf '%s\n' "$err" >&2
    fi
    exit 0
else
    rc=$?
fi

# Failure: report to stderr
exec 1>&2
if [ "$mode" = encrypt ]; then
    printf 'n-gpg.sh: gpg failed (exit %s); no ciphertext written\n' "$rc"
else
    printf 'n-gpg.sh: gpg failed (exit %s); no plaintext released\n' "$rc"
fi
[ -n "$err" ] && printf '%s\n' "$err"
exit "$rc"
