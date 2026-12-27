# Alpine 3.25 development environment for Apple container machine.
FROM docker.io/library/alpine:3.25

# BusyBox init powers off on SIGUSR2.
STOPSIGNAL SIGUSR2

# The "docs" package pulls in the man pages of every installed package.
RUN apk upgrade --no-cache \
    && apk add --no-cache \
        openrc sudo \
        bash bash-completion ca-certificates curl wget git gnupg openssh-client openssl rsync \
        build-base linux-headers pkgconf cmake autoconf automake libtool gdb \
        patch diffutils findutils which gawk sed grep coreutils util-linux tmux \
        vim less mandoc man-pages docs \
        musl-locales musl-locales-lang icu-data-full tzdata \
        tar gzip bzip2 xz zstd zip unzip \
        procps-ng psmisc htop lsof strace file tree jq \
        iproute2 iputils net-tools bind-tools netcat-openbsd socat tcpdump \
        nftables iptables

# Apple container picks the account's login shell from this file.
RUN mkdir -p /etc/default \
    && echo 'SHELL=/bin/bash' > /etc/default/useradd

# Shells in a container machine start without a locale, so default to UTF-8.
RUN echo 'export LANG="${LANG:-C.UTF-8}"' > /etc/bash/utf8.sh

# Keep Chinese and other non-ASCII text readable: Vim uses UTF-8 whatever the
# locale is and still opens Big5 and GB18030 files, and Git prints such file names
# as they are.
RUN printf '%s\n' \
        'set encoding=utf-8 termencoding=utf-8' \
        'set fileencodings=ucs-bom,utf-8,big5,gb18030,latin1' \
        >/etc/vim/vimrc.local \
    && git config --system core.quotepath false
