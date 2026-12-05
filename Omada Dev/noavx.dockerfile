# 1. Get No-AVX MongoDB (AMD64 only, pinned to 7.0 to prevent silent major-version jumps)
FROM jeruntu/mongodb-no-avx:7.0 AS mongo-source

# 2. Base image (AMD64-only variant)
FROM ghcr.io/home-assistant/amd64-base-ubuntu:24.04

COPY install.sh /
COPY healthcheck.sh /

# AMD64-only image; hardcode ARCH so install.sh works regardless of buildx/HA supervisor args.
ARG ARCH=amd64

# HA supervisor passes the add-on version as BUILD_VERSION; CI passes INSTALL_VER directly.
ARG BUILD_VERSION
ARG INSTALL_VER=${BUILD_VERSION}

# install omada controller (includes standard mongo)
RUN /install.sh && rm /install.sh

# 3. Overwrite MongoDB with No-AVX binary
COPY --from=mongo-source --chmod=755 /usr/local/bin/mongod /usr/bin/mongod

COPY entrypoint.sh /

# Set s6-overlay timeouts
# S6_SERVICES_GRACETIME: time (ms) to wait for services to stop (default 3000)
ENV S6_SERVICES_GRACETIME=55000

COPY rootfs /

WORKDIR /opt/tplink/EAPController/lib
EXPOSE 8088 8043 8044 8843 29810/udp 29811 29812 29813 29814
HEALTHCHECK --start-period=6m CMD /healthcheck.sh
VOLUME ["/data"]

LABEL \
    io.hass.name="Omada Controller" \
    io.hass.type="addon" \
    io.hass.version="${BUILD_VERSION:-${INSTALL_VER}}"

ENTRYPOINT ["/init"]
