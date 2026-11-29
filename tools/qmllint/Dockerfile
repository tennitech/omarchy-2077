# qmllint for tools/check: the Qt and Quickshell an Omarchy stable install has
# (upstream's own pacman config, mirrors and packaging key at compat/pin), with
# upstream's shell importable as qs.* (qs.Commons, qs.Ui). qt6-multimedia is in
# Omarchy's base package list (ADR-008).
FROM archlinux:base@sha256:375a401bb3c6376b37f40b6dfa25067db37ec78d0b7af67ae6315f43a0184a9d
ARG OMARCHY_PIN
# Omarchy's packaging key, fetched the way bin/omarchy-update-keyring does it.
ARG OMARCHY_KEY=40DFB630FF42BCFFB047046CF0134EE680CAC571
RUN curl -fsSL --retry 5 "https://codeload.github.com/basecamp/omarchy/tar.gz/${OMARCHY_PIN}" | tar -xz -C /tmp \
 && cd "/tmp/omarchy-${OMARCHY_PIN}" \
 && cp default/pacman/pacman-stable.conf /etc/pacman.conf \
 && cp default/pacman/mirrorlist-stable /etc/pacman.d/mirrorlist \
 && pacman-key --init && pacman-key --populate archlinux \
 && export GNUPGHOME=/tmp/wkd && mkdir -m 700 "$GNUPGHOME" \
 && gpg --batch --quiet --auto-key-locate clear,nodefault,wkd --locate-external-keys pkgs@omarchy.org \
 && gpg --batch --export "$OMARCHY_KEY" >/tmp/omarchy.gpg && gpgconf --kill all && unset GNUPGHOME \
 && pacman-key --add /tmp/omarchy.gpg && pacman-key --lsign-key "$OMARCHY_KEY" \
 && pacman -Syyuu --noconfirm --needed --disable-sandbox qt6-declarative qt6-multimedia quickshell \
 && pacman -Scc --noconfirm \
 && mkdir -p /opt/qml && cp -r shell /opt/qml/qs \
 && rm -rf "/tmp/omarchy-${OMARCHY_PIN}" /tmp/wkd /tmp/omarchy.gpg
ENTRYPOINT ["/usr/lib/qt6/bin/qmllint", "-I", "/opt/qml"]
