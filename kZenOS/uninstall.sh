#!/bin/sh
# On upgrade KPM reinstalls right after, which pulls the latest ZenOS again.
[ "$1" = "upgrade" ] && exit 0
rm -rf /mnt/us/koreader/plugins/zenos.koplugin
