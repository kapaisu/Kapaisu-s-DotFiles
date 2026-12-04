#!/usr/bin/env bash
qs -c ink ipc call launcher toggle >/dev/null 2>&1 || exec anyrun
