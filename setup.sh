#!/bin/sh
# acid-draw - Developed by acidvegas in Python (https://github.com/acidvegas)
# setup.sh

set -e
docker build -t aciddraw .
docker run --rm --user root -v aciddraw_data:/data aciddraw chown -R app:app /data # data made by older root containers
docker rm -f aciddraw 2>/dev/null || true
ARCADE_ARGS=''
if [ -n "$ARCADE_URL" ]; then
	ARCADE_PUBLIC_URL=${ARCADE_PUBLIC_URL:-'https://arcade.{domain}'} # {domain} becomes the player's parent domain
	ARCADE_ARGS="--network arcade -e ARCADE_URL -e ARCADE_PUBLIC_URL=$ARCADE_PUBLIC_URL -e ARCADE_GAME=draw -e ARCADE_KEY"
fi
docker run -d \
	--name aciddraw \
	--restart unless-stopped \
	--cap-drop ALL \
	--security-opt no-new-privileges \
	--memory 256m \
	--pids-limit 128 \
	--read-only \
	--tmpfs /tmp \
	--tmpfs /home/app:uid=10103,gid=10103 \
	-p ${DRAW_BIND:-127.0.0.1}:20010:20010 \
	-e DRAW_PROXIES=${DRAW_PROXIES:-1} \
	-e DRAW_ADMINS=${DRAW_ADMINS:-} \
	${DRAW_PUBLIC_URL:+-e DRAW_PUBLIC_URL} \
	-v aciddraw_data:/data \
	$ARCADE_ARGS \
	aciddraw
