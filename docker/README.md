# John The Ripper Docker Image
Containers built with this Dockerfile build as source from main github repository.

## User/Group

The image runs under unprivileged user and group.
Default uid and gid are 1000.
Default login name is john.

- uid and gid can be specified at build time with `--build-arg UID={uid}` and `--build-arg GID={gid}`
- user name can be specified at build time `--build-arg LOGIN={username}`
- uid and gid can be specified at runtime with `--env PUID={uid}` and `--env PGID={gid}`
- changing of uid/gid will fail, if uid/gid already used

## building

Build using current users uid/gid.

`docker build --no-cache --build-arg UID=$(id --user) --build-arg GID=$(id --group) --build-arg LOGIN=$(id --user --name) --tag johntheripper:march42 .`

### Building from different git repository

Default build uses https://github.com/openwall/john repositories default branch `bleeding-jumbo`.

This can be changed via build arguments `GIT_REPOSITORY` and `GIT_BRANCH`.
For example `--build-arg GIT_REPOSITORY=https://github.com/march42/openwall-john --build-arg GIT_BRANCH=core`

## running

Running using current users uid/gid.

`docker run --interactive --tty --env PUID=$(id --user) --env PGID=$(id --group) --rm --volume ~/Downloads:/data johntheripper:march42`

## local timezone

Most probably you can ignore the local timezone.

Best practice would be setting `--env TZ=${TZ}`
and linking volume with `--volume /etc/localtime:/etc/localtime:readonly`
and `--volume /etc/timezone:/etc/timezone:readonly`
