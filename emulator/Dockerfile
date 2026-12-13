# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# check=experimental=all;error=true

ARG ANDROID_IMAGE_VERSION
ARG ANDROID_DEVICE_PROFILE=medium_phone
ARG ANDROID_DEVICE_NAME=${ANDROID_DEVICE_PROFILE}_720p
ARG ANDROID_IMAGE_VARIANT=google_atd
ARG ANDROID_IMAGE_ARCH=x86_64
ARG ANDROID_HOME=/opt/android/sdk
ARG ANDROID_USER_HOME_BASE=/opt/android/user
ARG DEFAULT_EMULATOR_RAM

FROM ghcr.io/bell-sw/liberica-runtime-container:jdk-25.0.5.1_5-glibc@sha256:73b649f621d86932b5722d84cdeb12a74632562c08eff0537e950cb2fb41cc99 AS builder

ARG ANDROID_HOME
ARG ANDROID_USER_HOME_BASE
ARG ANDROID_DEVICE_NAME
ARG ANDROID_DEVICE_PROFILE
ARG ANDROID_IMAGE_VERSION
ARG ANDROID_IMAGE_VARIANT
ARG ANDROID_IMAGE_ARCH
ARG ANDROID_CLI_VERSION

ARG ANDROID_CMDLINE_TOOLS_VERSION
ARG ANDROID_PLATFORM_TOOLS_VERSION
ARG ANDROID_EMULATOR_VERSION

ENV ANDROID_HOME=${ANDROID_HOME}
ENV ANDROID_USER_HOME=${ANDROID_USER_HOME_BASE}/.android
ENV ANDROID_EMULATOR_HOME=${ANDROID_USER_HOME}
ENV ANDROID_AVD_HOME=${ANDROID_USER_HOME}/avd
ENV PATH=${PATH}:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools

RUN --mount=type=bind,source=scripts/builder/setup-alpaquita.sh,target=/tmp/builder/setup-alpaquita.sh \
    --mount=type=bind,source=scripts/builder/setup-android-sdk.sh,target=/tmp/builder/setup-android-sdk.sh \
    --mount=type=bind,source=scripts/builder/setup-virtual-device.sh,target=/tmp/builder/setup-virtual-device.sh \
    /bin/sh /tmp/builder/setup-alpaquita.sh && \
    /bin/bash /tmp/builder/setup-android-sdk.sh \
    "${ANDROID_CLI_VERSION}" \
    "${ANDROID_CMDLINE_TOOLS_VERSION}" \
    "${ANDROID_PLATFORM_TOOLS_VERSION}" \
    "${ANDROID_EMULATOR_VERSION}" \
    "${ANDROID_IMAGE_VERSION}" \
    "${ANDROID_IMAGE_VARIANT}" \
    "${ANDROID_IMAGE_ARCH}" && \
    /bin/bash /tmp/builder/setup-virtual-device.sh \
    "${ANDROID_DEVICE_NAME}" \
    "${ANDROID_DEVICE_PROFILE}" \
    "${ANDROID_IMAGE_VERSION}" \
    "${ANDROID_IMAGE_VARIANT}" \
    "${ANDROID_IMAGE_ARCH}" && \
    mkdir -p "${ANDROID_USER_HOME}" && \
    touch "${ANDROID_EMULATOR_HOME}/emu-update-last-check.ini" && \
    chgrp -R 0 "${ANDROID_HOME}" "${ANDROID_USER_HOME_BASE}" && \
    chmod -R g=u "${ANDROID_HOME}" "${ANDROID_USER_HOME_BASE}"

# Optimize footprint for headless CI by stripping GUI toolkit (Qt), non-x86_64 and non-headless QEMU engines
RUN rm -rf \
    "${ANDROID_HOME}/emulator/lib64/qt" \
    "${ANDROID_HOME}"/emulator/qemu/linux-x86_64/qemu-system-aarch64* \
    "${ANDROID_HOME}"/emulator/qemu/linux-x86_64/qemu-system-armel* \
    "${ANDROID_HOME}"/emulator/qemu/linux-x86_64/qemu-system-i386* \
    "${ANDROID_HOME}/emulator/qemu/linux-x86_64/qemu-system-x86_64"

FROM ghcr.io/bell-sw/alpaquita-linux-base:glibc@sha256:df7d350af810cb31b94477226779c36aedb593d0d2ed54e06c80ce059e6c7232 AS emulator

ARG ANDROID_HOME
ARG ANDROID_USER_HOME_BASE
ARG ANDROID_IMAGE_VERSION
ARG ANDROID_IMAGE_VARIANT
ARG ANDROID_IMAGE_ARCH
ARG ANDROID_DEVICE_NAME
ARG DEFAULT_EMULATOR_RAM

LABEL org.opencontainers.image.description="Minimal Android Headless Emulator image (Alpaquita). Self-updating via Renovate automerge." \
      org.opencontainers.image.licenses="MIT AND LicenseRef-Android-SDK" \
      org.opencontainers.image.source="https://github.com/g00fy2/alpaquita-android" \
      org.opencontainers.image.title="Alpaquita Android Emulator"

ENV ANDROID_HOME=${ANDROID_HOME}
ENV ANDROID_USER_HOME=${ANDROID_USER_HOME_BASE}/.android
ENV ANDROID_EMULATOR_HOME=${ANDROID_USER_HOME}
ENV ANDROID_AVD_HOME=${ANDROID_USER_HOME}/avd
ENV PATH=${PATH}:${ANDROID_HOME}/emulator:${ANDROID_HOME}/platform-tools

ENV EMULATOR_NAME=${ANDROID_DEVICE_NAME}
ENV EMULATOR_RAM=${DEFAULT_EMULATOR_RAM}
ENV EMULATOR_CORES=2
ENV EMULATOR_TIMEZONE=Etc/UTC
ENV EMULATOR_DISABLE_IME=true

RUN --mount=type=bind,source=scripts/setup-alpaquita.sh,target=/tmp/setup-alpaquita.sh \
    /bin/sh /tmp/setup-alpaquita.sh

COPY --parents --from=builder \
    ${ANDROID_AVD_HOME} \
    ${ANDROID_EMULATOR_HOME}/emu-update-last-check.ini \
    ${ANDROID_HOME}/emulator \
    ${ANDROID_HOME}/platform-tools \
    ${ANDROID_HOME}/system-images/android-${ANDROID_IMAGE_VERSION}/${ANDROID_IMAGE_VARIANT}/${ANDROID_IMAGE_ARCH} \
    /

COPY --chmod=755 scripts/start-emulator.sh /usr/local/bin/start-emulator

ENTRYPOINT ["/usr/local/bin/start-emulator"]
