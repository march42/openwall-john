#!/bin/bash
### docker-entrypoint.sh for ubuntu:noble linux
set -e

# get current uid/gid for user ubuntu
CUID=$(/usr/bin/id --user ${LOGIN})
CGID=$(/usr/bin/id --group ${LOGIN})

# prepare user/group and permissions
if [ "$(/usr/bin/id --user)" != '0' ]; then
	# some debugging info
	echo "running as: $(/usr/bin/id)"
elif [[ "${PGID}" != "${CGID}" ]] || [[ "${PUID}" != "${CUID}" ]]; then
	# change user/group to PUID/PGID
	[[ "${PGID}" != "${CGID}" ]] && /usr/sbin/groupmod --gid "${PGID}" ${LOGIN} 2>/dev/null || true
	[[ "${PUID}" != "${CUID}" ]] && /usr/sbin/usermod --uid "${PUID}" --gid "${PGID}" ${LOGIN} 2>/dev/null || true
fi

# best to import via volumes: - /etc/localtime:/etc/localtime:ro
#[[ -z "${TZ}" ]] || [[ -e /etc/localtime ]] || ln -sf /usr/share/zoneinfo/${TZ} /etc/localtime
# best to import via volumes: - /etc/timezone:/etc/timezone:ro
#[[ -z "${TZ}" ]] || [[ -e /etc/timezone ]] || echo ${TZ} > /etc/timezone

# execute CMD
if [ "$(/usr/bin/id --user)" != "0" ] || [ "$(/usr/bin/id --user)" == "${PUID}" ]; then
	# this enables running as root, by setting PUID=0
	# already running as desired (unprivileged) user
	exec "$@"
elif [ -x /usr/bin/sudo ]; then
	/usr/bin/sudo --user=${LOGIN} "$@"
#elif [ -x /usr/bin/setuidgid ]; then
else
	[ -x /usr/bin/setuidgid ] || apk --no-cache add daemontools
	# drop from root to ubuntu
	HOME=/home/ubuntu /usr/bin/setuidgid ${LOGIN} "$@"
fi
