ARG BASE_IMAGE=ghcr.io/axel-kaliff/bazzite-sunshine:stable

FROM scratch AS ctx
COPY build /build

FROM ${BASE_IMAGE}
ARG BASE_IMAGE
LABEL org.opencontainers.image.base.name="${BASE_IMAGE}"

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build/10-cosmic.sh && /ctx/build/20-ghostty.sh && /ctx/build/30-keyd.sh && /ctx/build/40-cosmic-forge.sh

RUN bootc container lint
