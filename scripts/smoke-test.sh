#!/usr/bin/env bash
#
# Boots an image with its own init, roughly as a container machine does, and
# checks that the resulting system is usable. It needs Docker and is meant for
# CI, where Apple container is not available.
#
# Usage: scripts/smoke-test.sh <image>

set -euo pipefail

image=${1:?usage: smoke-test.sh <image>}
name="smoke-test-$$"

cleanup() {
    docker rm -f "$name" >/dev/null 2>&1 || true
}
trap cleanup EXIT

guest() {
    docker exec "$name" /bin/sh -c "$1"
}

fail() {
    echo "FAIL: $1" >&2
    docker logs "$name" 2>&1 | tail -n 50 >&2 || true
    exit 1
}

echo "==> Booting $image"
docker run -d --tty --name "$name" --privileged --env container=docker \
    --tmpfs /run --tmpfs /tmp "$image" /sbin/init >/dev/null

echo "==> Waiting for the init system"
state=""
for _ in $(seq 1 60); do
    if guest 'command -v systemctl' >/dev/null 2>&1; then
        state=$(guest 'systemctl is-system-running' 2>/dev/null || true)
        [[ $state == running || $state == degraded ]] && break
    else
        state=$(guest 'cat /run/openrc/softlevel' 2>/dev/null || true)
        [[ $state == default ]] && break
    fi
    sleep 1
done

case $state in
    running | default) ;;
    degraded)
        guest 'systemctl --failed --no-pager' >&2
        fail "some systemd units failed"
        ;;
    *) fail "the init system did not finish booting (state: ${state:-unknown})" ;;
esac

echo "==> Checking required commands"
# The first line is what container machine needs to provision the host user.
# shellcheck disable=SC2016 # Expanded inside the guest.
guest '
    for cmd in sh getent date chown mkdir cp tr \
        sudo bash curl wget git ssh rsync make gcc gdb cmake patch \
        diff find which awk xxd vim nft iptables; do
        command -v "$cmd" >/dev/null || { echo "missing command: $cmd" >&2; exit 1; }
    done
' || fail "required commands are missing"

echo "==> Checking locales and time zones"
# musl needs no generated locales, so only the glibc images are checked for them.
# shellcheck disable=SC2016 # Expanded inside the guest.
guest '
    if command -v systemctl >/dev/null; then
        for name in en_US zh_TW zh_CN zh_HK ja_JP ko_KR; do
            [ "$(LC_ALL=$name.UTF-8 locale charmap)" = UTF-8 ] ||
                { echo "missing locale: $name.UTF-8" >&2; exit 1; }
        done
    fi
    for charset in BIG5 GB18030; do
        echo test | iconv -f "$charset" -t UTF-8 >/dev/null ||
            { echo "missing charset: $charset" >&2; exit 1; }
    done
    [ "$(TZ=Asia/Taipei date +%z)" = +0800 ] || { echo "missing time zone data" >&2; exit 1; }
' || fail "locales, charsets or time zone data are missing"

echo "==> Checking passwordless sudo for a macOS-like user"
# Ubuntu hosts, such as GitHub's runners, confine unix_chkpwd with AppArmor so
# that it cannot read a mode 000 /etc/shadow, and sudo then fails on Rocky Linux.
# Let the owner read it in this throwaway container. A container machine runs in
# its own VM without that profile.
# shellcheck disable=SC2016 # Expanded inside the guest.
guest '
    chmod u+r /etc/shadow
    getent group 20 >/dev/null || echo "smoke:x:20:" >>/etc/group
    echo "smoke:x:501:20::/home/smoke:/bin/bash" >>/etc/passwd
    echo "smoke:!:$(($(date +%s) / 86400)):0:99999:7:::" >>/etc/shadow
    mkdir -p /etc/sudoers.d
    echo "smoke ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/smoke
    chmod 440 /etc/sudoers.d/smoke
'
docker exec --user 501:20 "$name" sudo -n true || fail "sudo does not work"

echo "==> Stopping with the image stop signal"
docker stop --timeout 30 "$name" >/dev/null
exit_code=$(docker inspect --format '{{.State.ExitCode}}' "$name")
[[ $exit_code != 137 ]] || fail "the init system ignored the stop signal"

echo "PASS: $image"
