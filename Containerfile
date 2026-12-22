FROM postgres:18.7-trixie@sha256:64c8b0d31e4ab6ea665e8426ea406a94bf52de3c05b3a4a8bf713704eefa9328 AS pg

FROM debian:13.8@sha256:3cda3ca472ce45507a5109c6a3907093e24d9ae67d55954c9a07a45665dafba2

RUN apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
  && curl -fsSL https://pgp.mongodb.com/server-9.asc | gpg --dearmor -o /usr/share/keyrings/mongodb-server-9.gpg \
  && echo "deb [ signed-by=/usr/share/keyrings/mongodb-server-9.gpg arch=amd64 ] https://repo.mongodb.org/apt/debian trixie/mongodb-org/9.0 main" > /etc/apt/sources.list.d/mongodb-org-9.0.list \
  && apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    atop \
    bash-completion \
    bind9-dnsutils \
    bind9-host \
    bpftool \
    default-mysql-client \
    ca-certificates \
    conntrack \
    dirmngr \
    dsniff \
    groff-base \
    htop \
    httping \
    inetutils-telnet \
    iproute2 \
    iptables \
    iputils-ping \
    jq \
    kcat \
    lsof \
    man-db \
    manpages \
    mongodb-database-tools \
    mongodb-mongosh \
    mtr-tiny \
    ncat \
    net-tools \
    nftables \
    openssl \
    pcp \
    perl \
    procps \
    psmisc \
    python3 \
    python3-pcp \
    redis-tools \
    screen \
    sqlite3 \
    sqv \
    strace \
    tar \
    tcpdump \
    telnet \
    termshark \
    traceroute \
    tshark \
    vim \
    wget \
    xdp-tools \
    xxd \
  && cd /var/lib/pcp/pmns && ./Rebuild \
  && apt-get clean

# renovate: datasource=github-releases depName=kubernetes-sigs/cri-tools
ARG CRICTL_VERSION=1.37.0
RUN curl -fsSL \
  "https://github.com/kubernetes-sigs/cri-tools/releases/download/v${CRICTL_VERSION}/crictl-v${CRICTL_VERSION}-linux-amd64.tar.gz" \
  -o /tmp/crictl.tar.gz \
  && tar -xzf /tmp/crictl.tar.gz -C /usr/local/bin crictl \
  && rm /tmp/crictl.tar.gz


# renovate: datasource=github-releases depName=rabbitmq/rabbitmqadmin-ng
ARG RABBITMQADMIN_VERSION=2.35.0
RUN curl -fsSL \
  "https://github.com/rabbitmq/rabbitmqadmin-ng/releases/download/v${RABBITMQADMIN_VERSION}/rabbitmqadmin-${RABBITMQADMIN_VERSION}-x86_64-unknown-linux-gnu" \
  -o /usr/local/bin/rabbitmqadmin \
  && chmod 0755 /usr/local/bin/rabbitmqadmin

# renovate: datasource=github-releases depName=cilium/hubble
ARG HUBBLE_VERSION=1.20.5
RUN curl -fsSL \
  "https://github.com/cilium/hubble/releases/download/v${HUBBLE_VERSION}/hubble-linux-amd64.tar.gz" \
  -o /tmp/hubble.tar.gz \
  && tar -xzf /tmp/hubble.tar.gz -C /usr/local/bin hubble \
  && rm /tmp/hubble.tar.gz

COPY --from=pg /usr/lib/postgresql/18/bin/psql /usr/lib/postgresql/18/bin/pg_dump /usr/lib/postgresql/18/bin/pg_restore /usr/lib/postgresql/18/bin/pgbench /usr/lib/postgresql/18/bin/pg_isready /usr/local/bin/
COPY --from=pg /usr/lib/x86_64-linux-gnu/libpq.so.5 /usr/lib/x86_64-linux-gnu/libpq.so.5
RUN ldconfig

# doks-debug parity: plain bash, no entrypoint.
CMD ["/bin/bash"]
