# Architecture-matched Debian rootfs for local FFDec execution under Android PRoot.
# Build platforms: linux/arm/v7 (armhf), linux/arm64, linux/amd64.
FROM debian:trixie-slim AS runtime
ARG FFDEC_VERSION=26.6.0
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl unzip xauth xvfb \
      openjdk-21-jre \
      fontconfig fonts-dejavu-core libfreetype6 libfontconfig1 \
      libasound2t64 libcups2t64 libxt6t64 libxrandr2 libxfixes3 libxcursor1 libxinerama1 \
      libxrender1 libxtst6 libxi6 libxext6 libx11-6 \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*
# Keep a stable path used by the Android-side process supervisor across Debian ABIs.
RUN mkdir -p /opt/java/openjdk/bin /opt/ffdec /tmp/ffdec-download \
    && ln -sf /usr/bin/java /opt/java/openjdk/bin/java \
    && curl --fail --location --retry 4 --retry-delay 2 \
       "https://github.com/jindrapetrik/jpexs-decompiler/releases/download/version${FFDEC_VERSION}/ffdec_${FFDEC_VERSION}.zip" \
       -o /tmp/ffdec.zip \
    && unzip -q /tmp/ffdec.zip -d /tmp/ffdec-download \
    && JAR="$(find /tmp/ffdec-download -type f -name ffdec.jar -print -quit)" \
    && test -n "$JAR" \
    && cp -a "$(dirname "$JAR")/." /opt/ffdec/ \
    && test -s /opt/ffdec/ffdec.jar \
    && rm -rf /tmp/ffdec.zip /tmp/ffdec-download
RUN mkdir -p /root /workspace /tmp \
    && chmod 1777 /tmp \
    && xvfb-run -a -s "-screen 0 1280x900x24" \
       /opt/java/openjdk/bin/java -Xmx512m -Duser.home=/root \
       -jar /opt/ffdec/ffdec.jar -cli -help >/tmp/ffdec-healthcheck.txt

FROM runtime AS rootfs-export
RUN mkdir -p /artifact \
    && du -sbx --exclude=/proc --exclude=/sys --exclude=/dev --exclude=/run --exclude=/tmp --exclude=/artifact --exclude=/var/cache/apt/archives / | awk '{print $1}' > /tmp/rootfs-uncompressed-bytes \
    && tar --numeric-owner --one-file-system \
       --exclude='./proc/*' --exclude='./sys/*' --exclude='./dev/*' \
       --exclude='./run/*' --exclude='./tmp' --exclude='./artifact' \
       --exclude='./etc/hosts' --exclude='./etc/hostname' --exclude='./etc/resolv.conf' \
       --exclude='./var/cache/apt/archives/*' \
       -czf /tmp/rootfs.tar.gz -C / . \
    && mv /tmp/rootfs.tar.gz /artifact/rootfs.tar.gz \
    && cp /tmp/rootfs-uncompressed-bytes /artifact/rootfs-uncompressed-bytes

FROM scratch
COPY --from=rootfs-export /artifact/rootfs.tar.gz /rootfs.tar.gz
COPY --from=rootfs-export /artifact/rootfs-uncompressed-bytes /rootfs-uncompressed-bytes
