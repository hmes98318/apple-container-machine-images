# Ubuntu 24.04 development environment for Apple container machine.
FROM docker.io/library/ubuntu:24.04

# systemd powers off on SIGRTMIN+4; the default SIGTERM only makes it re-execute.
STOPSIGNAL SIGRTMIN+4

ENV DEBIAN_FRONTEND=noninteractive

# unminimize restores the man pages and documentation stripped from the base image.
# apt-get update fails the build rather than upgrade from an incomplete index.
RUN apt-get update --error-on=any \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        systemd systemd-sysv dbus sudo \
        bash-completion ca-certificates curl wget git gnupg openssh-client openssl rsync \
        build-essential pkg-config cmake autoconf automake libtool gdb \
        patch diffutils findutils gawk xxd tmux \
        vim less man-db manpages manpages-dev \
        locales tzdata tzdata-legacy \
        tar gzip bzip2 xz-utils zstd zip unzip \
        procps psmisc htop lsof strace file tree jq \
        iproute2 iputils-ping net-tools bind9-dnsutils netcat-openbsd socat tcpdump \
        nftables iptables \
        unminimize \
    && yes | unminimize \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Remove the preset "ubuntu" account so that it cannot collide with the host user.
RUN userdel --remove ubuntu

# Each machine generates its own ID on first boot.
RUN : > /etc/machine-id \
    && ln -sf /etc/machine-id /var/lib/dbus/machine-id

# The VM has no loadable modules and no virtual console.
RUN systemctl set-default multi-user.target \
    && systemctl mask \
        console-getty.service \
        getty@tty1.service \
        systemd-modules-load.service

# Generate the English, Chinese, Japanese and Korean UTF-8 locales.
RUN sed -i -E 's/^# (en_US|zh_TW|zh_CN|zh_HK|ja_JP|ko_KR)\.UTF-8 UTF-8/\1.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen

# Shells in a container machine start without a locale. Use the system default set
# with update-locale, or UTF-8 if there is none.
RUN printf '%s\n' \
        'if [ -z "${LANG:-}" ] && [ -r /etc/default/locale ]; then' \
        '    set -a; . /etc/default/locale; set +a' \
        'fi' \
        'export LANG="${LANG:-C.UTF-8}"' \
        >>/etc/bash.bashrc

# Keep Chinese and other non-ASCII text readable: Vim uses UTF-8 whatever the
# locale is and still opens Big5 and GB18030 files, and Git prints such file names
# as they are.
RUN printf '%s\n' \
        'set encoding=utf-8 termencoding=utf-8' \
        'set fileencodings=ucs-bom,utf-8,big5,gb18030,latin1' \
        >/etc/vim/vimrc.local \
    && git config --system core.quotepath false
