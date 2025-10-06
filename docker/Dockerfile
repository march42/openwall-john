# Ubuntu 24.04 LTS Noble Numbat
FROM ubuntu:24.04
LABEL version="1.0"
LABEL org.opencontainers.image.title="John The Ripper"
LABEL org.opencontainers.image.description="John The Ripper (from openwall project) docker container"
LABEL org.opencontainers.image.vendor="Marc Hefter"
LABEL org.opencontainers.image.authors="marchefter@march42.net"
LABEL org.opencontainers.image.url="https://github.com/march42/openwall-john"
LABEL org.opencontainers.image.documentation="https://www.openwall.com/john/"
#LABEL org.opencontainers.image.version=""
LABEL org.opencontainers.image.licenses="GNU General Public License version 2"

# git repository setting
ARG GIT_REPOSITORY="https://github.com/openwall/john"
ARG GIT_BRANCH="bleeding-jumbo"
LABEL org.opencontainers.image.source="${GIT_REPOSITORY}"

# LOGIN user name
# ubuntu=1000
ARG LOGIN=john
ENV LOGIN=${LOGIN}
# UID/GID will set the UID/GID at build time (Dockerfile)
ARG UID=1000
ARG GID=1000
# PUID/PGID will set the UID/GID at run time (entrypoint.sh)
ENV PUID=${UID}
ENV PGID=${GID}

# default ENV
ENV TERM=xterm-color
ENV TZ=

RUN apt-get update --yes \
  && apt-get install --yes --no-install-recommends \
    tzdata \
    daemontools sudo \
    git curl ca-certificates \
    build-essential libssl-dev zlib1g-dev \
    yasm pkg-config libgomp1 libgmp-dev libpcap-dev libbz2-dev \
    nvidia-opencl-dev \
    ocl-icd-opencl-dev opencl-headers \
    python3
# prepare timezone, and it's better to link via volumes
RUN test -n ${TZ} \
  && ln -sf /usr/share/zoneinfo/${TZ} /etc/localtime \
  && echo ${TZ} > /etc/timezone \
  || /bin/true
# build JohnTheRipper
RUN git clone ${GIT_BRANCH:+--branch} ${GIT_BRANCH} ${GIT_REPOSITORY} /johntheripper \
  && cd /johntheripper/src \
  && rm -rf /johntheripper/.git \
  && ./configure --disable-openmp && make -s clean && make -sj4 \
  && ../run/john --test=0 \
  && make install \
  && mv ../run/john ../run/john-non-omp \
  && ./configure CPPFLAGS='-DOMP_FALLBACK -DOMP_FALLBACK_BINARY="\"john-non-omp\""' \
  && make -s clean && make -sj4 \
  && ../run/john --test=0 \
  && make install

WORKDIR /johntheripper/run
RUN chown -R ubuntu:ubuntu /johntheripper/run \
  && chmod 0775 /johntheripper/run

# clean up
RUN apt-get -y remove --purge git build-essential libssl-dev zlib1g-dev yasm libgmp-dev libpcap-dev libbz2-dev \
  && apt-get -y autoremove \
  && apt-get -y clean

RUN mkdir --parents /data && chown -R ubuntu:ubuntu /data && chmod -R 0775 /data
VOLUME /data

# change user name
RUN test "${LOGIN}" != "ubuntu" && groupmod --new-name ${LOGIN} ubuntu && usermod --login ${LOGIN} ubuntu

COPY --chown=root:root --chmod=0755 entrypoint.sh /
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]
