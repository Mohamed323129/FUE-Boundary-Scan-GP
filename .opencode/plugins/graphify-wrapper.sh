#!/usr/bin/env bash
if [ "$1" = "update" ] && { [ "$2" = "." ] || [ "$2" = "/mnt/e/GP" ] || [ "$2" = "E:/GP" ]; }; then
  exec cmd.exe /c "graphify update E:\GP"
else
  exec graphify.exe "$@"
fi
