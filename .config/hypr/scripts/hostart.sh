#!/usr/bin/env bash
ssh-keygen -lvf /etc/ssh/ssh_host_ed25519_key.pub | tail -n +2 |
    sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' |
    sed -e '2,10s/E/<span foreground="#ededed">E<\/span>/' -e '2,10s/S/<span foreground="#777777">S<\/span>/'
