# syntax=docker/dockerfile:1.7
#
# PCOM - DSOT - Dependency-Check
# --------------------
# OWASP Dependency-Check on the PCOM OpenJDK base.
#
# Build:
#   docker build -t pcom-dsot-dependency-check:22.04_12.1.0-v1 .

ARG base_image=docker.io/nubonativesolution/pcom-brc-openjdk
ARG base_version=21_22.04-v1

FROM ${base_image}:${base_version}

# --- OCI image metadata (populated by CI, overridable at build time) ---------
ARG BUILD_DATE
ARG VCS_REF
ARG VERSION="22.04_12.1.0-v1"

LABEL org.opencontainers.image.title="pcom-dsot-dependency-check" \
      org.opencontainers.image.description="OWASP Dependency-Check 12.1.0 on the PCOM OpenJDK 21 base." \
      org.opencontainers.image.vendor="Nubo Native Platform" \
      org.opencontainers.image.source="https://github.com/NNP-Platform-Components-PCOM/PCOM-DSOT-Dependency-Check" \
      org.opencontainers.image.url="https://github.com/NNP-Platform-Components-PCOM/PCOM-DSOT-Dependency-Check" \
      org.opencontainers.image.base.name="${base_image}:${base_version}" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${VCS_REF}" \
      org.opencontainers.image.created="${BUILD_DATE}"

USER root
ENV user=dependencycheck
ENV component_version=12.1.0
ENV download_url=https://github.com/jeremylong/DependencyCheck/releases/download

RUN apt-get update -y \
    && apt-get install -y --no-install-recommends wget ruby mono-runtime unzip jq curl python3 python3-pip \
    && gem install bundle-audit \
    && gem cleanup \
    && ln -sf /usr/bin/python3 /usr/bin/python \
    && pip install --no-cache-dir opentelemetry-sdk opentelemetry-exporter-otlp opentelemetry-api

RUN file="dependency-check-${component_version}-release.zip" \
    && wget -q "${download_url}/v${component_version}/${file}" \
    && unzip -q "${file}" \
    && rm "${file}" \
    && mv dependency-check /usr/share/ \
    && useradd -ms /bin/bash ${user} \
    && mkdir -p /usr/share/dependency-check/data /report /src \
    && chown -R ${user}:${user} /usr/share/dependency-check /report /src \
    && apt-get remove --purge -y wget unzip \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/* /tmp/*

USER ${user}
VOLUME ["/src", "/usr/share/dependency-check/data", "/report"]
WORKDIR /src

CMD ["--help"]
ENTRYPOINT ["/usr/share/dependency-check/bin/dependency-check.sh"]
