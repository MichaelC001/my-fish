#!/usr/bin/env sh

for f in "$@"; do :; done    # f = the last argument
case "${f##*/}" in
    bindings|mc.ext.ini|mc.keymap|mc.menu)  exec nvim "$@" ;;
    *.asm)                                  exec nvim "$@" ;;
    *)                                      exec moe "$@" ;;
esac
