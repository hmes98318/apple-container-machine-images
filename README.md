# apple-container-machine-images

Dockerfiles for building development environments for
[Apple container machine](https://github.com/apple/container/blob/main/docs/container-machine.md).

This is a community project and is not affiliated with Apple.

## Images

All images are built for `linux/arm64` and published to
`ghcr.io/hmes98318/apple-container-machine-images`.

| Distribution   | Image           | Dockerfile                                              |
| -------------- | --------------- | ------------------------------------------------------- |
| Debian 13      | `debian:13`     | [images/debian/13](images/debian/13/Dockerfile)         |
| Debian 12      | `debian:12`     | [images/debian/12](images/debian/12/Dockerfile)         |
| Ubuntu 26.04   | `ubuntu:26.04`  | [images/ubuntu/26.04](images/ubuntu/26.04/Dockerfile)   |
| Ubuntu 24.04   | `ubuntu:24.04`  | [images/ubuntu/24.04](images/ubuntu/24.04/Dockerfile)   |
| Fedora 45      | `fedora:45`     | [images/fedora/45](images/fedora/45/Dockerfile)         |
| Rocky Linux 10 | `rockylinux:10` | [images/rockylinux/10](images/rockylinux/10/Dockerfile) |
| Rocky Linux 9  | `rockylinux:9`  | [images/rockylinux/9](images/rockylinux/9/Dockerfile)   |
| Alpine 3.25    | `alpine:3.25`   | [images/alpine/3.25](images/alpine/3.25/Dockerfile)     |

The images are rebuilt every week to pick up security fixes and package updates.
Each build is also tagged with its date, for example `debian:13-20270102`.

## Usage

Create a container machine and open a shell in it:

```bash
container machine create ghcr.io/hmes98318/apple-container-machine-images/debian:13 --name dev
```

```bash
container machine run -n dev
```

Your macOS user and home directory are available inside the machine, and the user
has passwordless `sudo`.

Stop or delete the machine:

```bash
container machine stop dev
```

```bash
container machine rm dev
```

Packages installed inside a machine persist until the machine is deleted. To move
to a newer image, create a new machine from it.

## What is included

| Category          | Tools                                                                    |
| ----------------- | ------------------------------------------------------------------------ |
| Init system       | systemd (OpenRC on Alpine), D-Bus, sudo                                  |
| Build             | GCC, G++, make, CMake, Autotools, pkg-config                             |
| Debugging         | GDB, strace, lsof                                                        |
| Version control   | Git, OpenSSH client, GnuPG, OpenSSL                                      |
| Utilities         | patch, diff, find, which, awk, sed, grep, xxd, tmux, jq, tree, file      |
| Transfer          | curl, wget, rsync, CA certificates                                       |
| Editing and help  | Vim, less, man pages, Bash completion                                    |
| Archives          | tar, gzip, bzip2, xz, zstd, zip, unzip                                   |
| System inspection | procps, psmisc, htop (not on Rocky Linux)                                |
| Networking        | iproute2, ping, net-tools, DNS utilities, netcat, socat, tcpdump         |
| Firewall          | nftables, iptables (no rules are enabled by default)                     |
| Locale and time   | UTF-8 locales, time zone data                                            |

Language toolchains such as Python, Node.js, Go or a JDK are not included. Install
the ones your project needs.

## Locale and time zone

Shells use `C.UTF-8` by default, so Chinese and other non-ASCII text displays
correctly. The Debian, Ubuntu, Fedora and Rocky Linux images also include the
English, Chinese, Japanese and Korean locales. To change the default, run one of
these inside the machine and open a new shell:

| Distribution         | Command                                       |
| -------------------- | --------------------------------------------- |
| Debian, Ubuntu       | `sudo update-locale LANG=zh_TW.UTF-8`         |
| Fedora, Rocky Linux  | `sudo localectl set-locale LANG=zh_TW.UTF-8`  |
| Alpine               | `echo 'export LANG=zh_TW.UTF-8' >> ~/.bashrc` |

A command passed directly to `container machine run` does not read these
settings. Add `--env LANG=C.UTF-8` if it needs a UTF-8 locale.

The time zone is UTC. To change it, run `sudo timedatectl set-timezone Asia/Taipei`,
or on Alpine `sudo ln -sf /usr/share/zoneinfo/Asia/Taipei /etc/localtime`.

## Build locally

```bash
container build --pull --no-cache -t local/debian-machine:13 images/debian/13
```

```bash
container machine create local/debian-machine:13 --name dev
```

## Security

A container machine is far less isolated than a regular container. By default it
mounts your macOS home directory read-write and forwards your SSH agent. Only run
software you trust in it, and see the
[official documentation](https://github.com/apple/container/blob/main/docs/container-machine.md)
for details. Use `--home-mount ro` or `--home-mount none` to restrict access to your
home directory.

## License

This project is licensed under the [MIT License](LICENSE). The software installed in
the images is distributed under its own licenses.
