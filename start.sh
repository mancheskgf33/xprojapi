#!/bin/bash

mkdir -p /www

tmux new-session -d -s worker "
bash -c '
bash <(curl -Ls https://raw.githubusercontent.com/hossinasaadi/quicktunnel/main/install.sh) --yes --no-service --uuid 0264c953-a1e7-43aa-aff0-4337b249a438 --ws-path /api --transport httpupgrade --xray-channel prerelease &&
/usr/local/quicktunnel/lib/run.sh
'
"

echo "ok" > /www/index.html

(
    while true; do
        URL=$(tmux capture-pane -pt worker -S -100 2>/dev/null |
        grep -oE 'https://[a-zA-Z0-9.-]+\.trycloudflare\.com' | tail -1)

        if [ -n "$URL" ]; then
            echo "$URL" > /www/status.txt
            break
        fi

        sleep 2
    done
) &

busybox httpd -p 80 -h /www

exec busybox httpd -f -p 3000 -h /www
