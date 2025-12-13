# Common environment variables
ARG NOMAD_VERSION=1.11.1
ARG PODMAN_DRIVER_VERSION=0.6.3
ARG HASHICORP_RELEASES=https://releases.hashicorp.com
ARG GITHUB_RELEASES=https://github.com/hashicorp/nomad-driver-podman/releases

# ============================================================================
# Minimal stage - lightweight version without Docker
# ============================================================================
FROM registry.fedoraproject.org/fedora-minimal:43 AS minimal

ENV NOMAD_VERSION=${NOMAD_VERSION} \
    PODMAN_DRIVER_VERSION=${PODMAN_DRIVER_VERSION} \
    HASHICORP_RELEASES=${HASHICORP_RELEASES} \
    GITHUB_RELEASES=${GITHUB_RELEASES}

RUN microdnf -y --nodocs install gnupg2 iproute unzip shadow-utils dmidecode && \
    case "$(arch)" in \
       aarch64|arm64|arm64e) \
         ARCHITECTURE='arm64'; \
         ;; \
       x86_64|amd64|i386) \
         ARCHITECTURE='amd64'; \
         ;; \
       *) \
         echo "Unsupported architecture"; \
         exit 1; \
         ;; \
    esac; \
    useradd -u 100 -r -d /nomad nomad && \
    gpg --batch --keyserver keyserver.ubuntu.com --recv-keys 51852D87348FFC4C 34365D9472D7468F && \
    mkdir -p /tmp/build /nomad/data/plugins /nomad/config && \
    cd /tmp/build && \
    curl -s -O ${HASHICORP_RELEASES}/nomad/${NOMAD_VERSION}/nomad_${NOMAD_VERSION}_linux_${ARCHITECTURE}.zip && \
    curl -s -O ${HASHICORP_RELEASES}/nomad/${NOMAD_VERSION}/nomad_${NOMAD_VERSION}_SHA256SUMS && \
    curl -s -O ${HASHICORP_RELEASES}/nomad/${NOMAD_VERSION}/nomad_${NOMAD_VERSION}_SHA256SUMS.sig && \
    gpg --batch --verify nomad_${NOMAD_VERSION}_SHA256SUMS.sig nomad_${NOMAD_VERSION}_SHA256SUMS && \
    grep nomad_${NOMAD_VERSION}_linux_${ARCHITECTURE}.zip nomad_${NOMAD_VERSION}_SHA256SUMS | sha256sum -c && \
    unzip -d /bin nomad_${NOMAD_VERSION}_linux_${ARCHITECTURE}.zip && \
    curl -s -O ${HASHICORP_RELEASES}/nomad-driver-podman/${PODMAN_DRIVER_VERSION}/nomad-driver-podman_${PODMAN_DRIVER_VERSION}_linux_${ARCHITECTURE}.zip && \
    curl -s -O ${HASHICORP_RELEASES}/nomad-driver-podman/${PODMAN_DRIVER_VERSION}/nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS && \
    curl -s -O ${HASHICORP_RELEASES}/nomad-driver-podman/${PODMAN_DRIVER_VERSION}/nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS.sig && \
    gpg --batch --verify nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS.sig nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS && \
    grep nomad-driver-podman_${PODMAN_DRIVER_VERSION}_linux_${ARCHITECTURE}.zip nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS | sha256sum -c && \
    unzip -d /nomad/data/plugins nomad-driver-podman_${PODMAN_DRIVER_VERSION}_linux_${ARCHITECTURE}.zip && \
    microdnf -y remove unzip shadow-utils libsemanage && microdnf clean all && \
    rm -f /etc/fedora-release /etc/redhat-release /etc/system-release /etc/system-release-cpe && \
    rm -rf /tmp/* /var/tmp/* /var/log/*.log /var/cache/yum/* /var/lib/dnf/* /var/lib/rpm/* /root/.gnupg && \
    chown -R nomad:nomad /nomad

EXPOSE 4646 4647 4648 4648/udp

COPY entrypoint-minimal.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["entrypoint.sh"]
CMD ["agent", "-dev"]

# ============================================================================
# Full stage - with Docker-in-Docker support
# ============================================================================
FROM registry.fedoraproject.org/fedora:43 AS full

ENV NOMAD_VERSION=${NOMAD_VERSION} \
    PODMAN_DRIVER_VERSION=${PODMAN_DRIVER_VERSION} \
    HASHICORP_RELEASES=${HASHICORP_RELEASES} \
    GITHUB_RELEASES=${GITHUB_RELEASES} \
    DOCKER_VERSION=27.4.1

# Install base packages
RUN dnf -y install \
    gnupg2 \
    iproute \
    unzip \
    shadow-utils \
    dmidecode \
    iptables \
    procps-ng \
    findutils \
    ca-certificates \
    curl \
    tar && \
    dnf clean all

# Install Docker static binaries
RUN case "$(arch)" in \
       aarch64|arm64|arm64e) \
         DOCKER_ARCH='aarch64'; \
         ;; \
       x86_64|amd64|i386) \
         DOCKER_ARCH='x86_64'; \
         ;; \
       *) \
         echo "Unsupported architecture"; \
         exit 1; \
         ;; \
    esac; \
    cd /tmp && \
    curl -fsSL "https://download.docker.com/linux/static/stable/${DOCKER_ARCH}/docker-${DOCKER_VERSION}.tgz" -o docker.tgz && \
    tar -xzf docker.tgz --strip-components=1 -C /usr/local/bin/ && \
    rm docker.tgz && \
    chmod +x /usr/local/bin/docker /usr/local/bin/dockerd

# Install Nomad and Podman driver
RUN case "$(arch)" in \
       aarch64|arm64|arm64e) \
         ARCHITECTURE='arm64'; \
         ;; \
       x86_64|amd64|i386) \
         ARCHITECTURE='amd64'; \
         ;; \
       *) \
         echo "Unsupported architecture"; \
         exit 1; \
         ;; \
    esac; \
    useradd -u 100 -r -d /nomad nomad && \
    gpg --batch --keyserver keyserver.ubuntu.com --recv-keys 51852D87348FFC4C 34365D9472D7468F && \
    mkdir -p /tmp/build /nomad/data/plugins /nomad/config && \
    cd /tmp/build && \
    curl -s -O ${HASHICORP_RELEASES}/nomad/${NOMAD_VERSION}/nomad_${NOMAD_VERSION}_linux_${ARCHITECTURE}.zip && \
    curl -s -O ${HASHICORP_RELEASES}/nomad/${NOMAD_VERSION}/nomad_${NOMAD_VERSION}_SHA256SUMS && \
    curl -s -O ${HASHICORP_RELEASES}/nomad/${NOMAD_VERSION}/nomad_${NOMAD_VERSION}_SHA256SUMS.sig && \
    gpg --batch --verify nomad_${NOMAD_VERSION}_SHA256SUMS.sig nomad_${NOMAD_VERSION}_SHA256SUMS && \
    grep nomad_${NOMAD_VERSION}_linux_${ARCHITECTURE}.zip nomad_${NOMAD_VERSION}_SHA256SUMS | sha256sum -c && \
    unzip -d /bin nomad_${NOMAD_VERSION}_linux_${ARCHITECTURE}.zip && \
    curl -s -O ${HASHICORP_RELEASES}/nomad-driver-podman/${PODMAN_DRIVER_VERSION}/nomad-driver-podman_${PODMAN_DRIVER_VERSION}_linux_${ARCHITECTURE}.zip && \
    curl -s -O ${HASHICORP_RELEASES}/nomad-driver-podman/${PODMAN_DRIVER_VERSION}/nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS && \
    curl -s -O ${HASHICORP_RELEASES}/nomad-driver-podman/${PODMAN_DRIVER_VERSION}/nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS.sig && \
    gpg --batch --verify nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS.sig nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS && \
    grep nomad-driver-podman_${PODMAN_DRIVER_VERSION}_linux_${ARCHITECTURE}.zip nomad-driver-podman_${PODMAN_DRIVER_VERSION}_SHA256SUMS | sha256sum -c && \
    unzip -d /nomad/data/plugins nomad-driver-podman_${PODMAN_DRIVER_VERSION}_linux_${ARCHITECTURE}.zip && \
    rm -rf /tmp/build && \
    chown -R nomad:nomad /nomad

# Create docker group and add nomad user, create necessary directories
RUN groupadd -f docker && \
    usermod -aG docker nomad && \
    mkdir -p /var/lib/docker /var/log

EXPOSE 4646 4647 4648 4648/udp

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["entrypoint.sh"]
CMD ["agent", "-dev"]
