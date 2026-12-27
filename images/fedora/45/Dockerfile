# Fedora 45 development environment for Apple container machine.
FROM registry.fedoraproject.org/fedora:45

# systemd powers off on SIGRTMIN+4; the default SIGTERM only makes it re-execute.
STOPSIGNAL SIGRTMIN+4

# --allowerasing replaces the minimal variants shipped in the base image.
# Keep documentation and translations, and reinstall the preset packages to restore
# their man pages and messages.
# glibc-gconv-extra provides the Big5 and GB18030 converters.
# --refresh downloads current metadata, and an unreachable repository fails the build.
RUN sed -i '/^tsflags=nodocs/d' /etc/dnf/dnf.conf \
    && rm -f /etc/rpm/macros.image-language-conf \
    && dnf upgrade -y --refresh --setopt=skip_if_unavailable=False \
    && dnf reinstall -y '*' \
    && dnf install -y --allowerasing --setopt=install_weak_deps=False \
        systemd sudo dbus coreutils util-linux \
        bash-completion ca-certificates curl wget git gnupg2 openssh-clients openssl rsync \
        gcc gcc-c++ make pkgconf-pkg-config cmake autoconf automake libtool gdb \
        patch diffutils findutils which gawk sed grep tmux \
        vim-enhanced less man-db man-pages \
        glibc-langpack-en glibc-langpack-zh glibc-langpack-ja glibc-langpack-ko glibc-gconv-extra tzdata \
        tar gzip bzip2 xz zstd zip unzip hostname \
        procps-ng psmisc htop lsof strace file tree jq \
        iproute iputils net-tools bind-utils nmap-ncat socat tcpdump \
        nftables iptables-nft \
    && dnf clean all

# Each machine generates its own ID on first boot.
RUN : > /etc/machine-id

# The VM has no loadable modules and no virtual console.
RUN systemctl set-default multi-user.target \
    && systemctl mask \
        console-getty.service \
        getty@tty1.service \
        systemd-modules-load.service

# Shells in a container machine start without a locale, so default to UTF-8.
RUN echo 'export LANG="${LANG:-C.UTF-8}"' > /etc/profile.d/utf8.sh

# Keep Chinese and other non-ASCII text readable: Vim uses UTF-8 whatever the
# locale is and still opens Big5 and GB18030 files, and Git prints such file names
# as they are.
RUN printf '%s\n' \
        'set encoding=utf-8 termencoding=utf-8' \
        'set fileencodings=ucs-bom,utf-8,big5,gb18030,latin1' \
        >/etc/vimrc.local \
    && git config --system core.quotepath false
