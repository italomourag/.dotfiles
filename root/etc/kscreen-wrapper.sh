#!/bin/bash
if [ "$OPENBOX_SESSION" = "1" ]; then
    exit 0
fi
exec /usr/lib/kf6/kscreen_backend_launcher.real "$@"
