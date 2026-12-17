# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# check=experimental=all;error=true

ARG BASE_IMAGE=jdk25

FROM ghcr.io/bell-sw/liberica-runtime-container:jdk-21.0.13.1_5-glibc@sha256:02c82339ff6401ea76b76c9a20b85159c04a021cb5eda717ec638a406aee04ab AS jdk21
FROM ghcr.io/bell-sw/liberica-runtime-container:jdk-25.0.5.1_5-glibc@sha256:934e82f80459a49d7806b94c89834beb9e57ff28e2f7b029e5fe85e2687abfb4 AS jdk25
FROM ghcr.io/bell-sw/liberica-runtime-container:jdk-27.0.1.1_5-glibc@sha256:350ee2234630f1ec5610ef20ac3e084c2cb7b86eb3cf12082264e6cf60e63305 AS jdk27

FROM ${BASE_IMAGE}

ARG ANDROID_CLI_VERSION
ARG ANDROID_CMDLINE_TOOLS_VERSION
ARG ANDROID_PLATFORM_TOOLS_VERSION
ARG ANDROID_BUILD_TOOLS_VERSION
ARG ANDROID_PLATFORM_VERSION
ARG MIMALLOC_PATH=/usr/lib/libmimalloc_stable.so
ARG ANDROID_USER_HOME_BASE=/opt/android/user

LABEL org.opencontainers.image.description="Optimized Android CI image (Alpaquita/mimalloc). Self-updating via Renovate automerge." \
      org.opencontainers.image.licenses="MIT AND LicenseRef-Android-SDK" \
      org.opencontainers.image.source="https://github.com/g00fy2/alpaquita-android" \
      org.opencontainers.image.title="Alpaquita Android"

ENV ANDROID_HOME=/opt/android/sdk
ENV ANDROID_USER_HOME=${ANDROID_USER_HOME_BASE}/.android
ENV GRADLE_USER_HOME=${ANDROID_USER_HOME_BASE}/.gradle
ENV PATH=${PATH}:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools

RUN --mount=type=bind,source=scripts/setup-alpaquita.sh,target=/tmp/setup-alpaquita.sh \
    --mount=type=bind,source=scripts/setup-android-sdk.sh,target=/tmp/setup-android-sdk.sh \
    --mount=type=bind,source=scripts/android-tools.sh,target=/tmp/android-tools.sh \
    /bin/sh /tmp/setup-alpaquita.sh "${MIMALLOC_PATH}" && \
    /bin/bash /tmp/setup-android-sdk.sh \
    "${ANDROID_CLI_VERSION}" \
    "${ANDROID_CMDLINE_TOOLS_VERSION}" \
    "${ANDROID_PLATFORM_TOOLS_VERSION}" \
    "${ANDROID_BUILD_TOOLS_VERSION}" \
    "${ANDROID_PLATFORM_VERSION}" && \
    cp /tmp/android-tools.sh /usr/local/bin/android-tools && \
    mkdir -p "${ANDROID_USER_HOME}" "${GRADLE_USER_HOME}" && \
    chgrp -R 0 "${ANDROID_HOME}" "${ANDROID_USER_HOME_BASE}" && \
    chmod -R g=u "${ANDROID_HOME}" "${ANDROID_USER_HOME_BASE}"

ENV LD_PRELOAD=$MIMALLOC_PATH

CMD ["/bin/bash"]
