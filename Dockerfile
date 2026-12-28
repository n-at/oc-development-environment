FROM ubuntu:26.04

ARG OPENCODE_UID="1000"
ARG OPENCODE_GID="1000"

ARG INSTALL_CPP="0"
ARG INSTALL_GOLANG="0"
ARG INSTALL_JAVA="0"
ARG INSTALL_RUST="0"
ARG INSTALL_RUST_ANALYZER="0"
ARG INSTALL_PHP="0"
ARG INSTALL_MERCURIAL="0"
ARG INSTALL_IMAGEMAGICK="0"
ARG INSTALL_LIBREOFFICE="0"
ARG INSTALL_FFMPEG="0"
ARG INSTALL_PANDOC="0"
ARG INSTALL_UV="0"
ARG INSTALL_POSTGRES_STEWARD_MCP="0"
ARG INSTALL_DBHUB="0"
ARG INSTALL_DDGS="0"
ARG INSTALL_GRAPHIFY="0"
ARG INSTALL_MARKITDOWN="0"
ARG INSTALL_REDIS_MCP_SERVER="0"
ARG INSTALL_MONGODB_LENS="0"
ARG INSTALL_REA="0"
ARG INSTALL_GHIDRA="0"
ARG INSTALL_RIZIN="0"
ARG INSTALL_PLAYWRIGHT_MCP="0"
ARG INSTALL_PLAYWRIGHT_CLI="0"
ARG INSTALL_SERENA="0"
ARG INSTALL_CONTEXT_MODE="0"
ARG INSTALL_CODEGRAPH="0"
ARG INSTALL_ADDITIONAL=""

ARG OPENCODE_VERSION="2.6.7"
ARG GOLANG_VERSION="1.27"
ARG NODE_MAJOR="26"
ARG POSTGRES_STEWARD_MCP_VERSION="1.1.0"
ARG DBHUB_VERSION="2.9.0"
ARG DDGS_VERSION="9.16.1"
ARG GRAPHIFY_VERSION="0.9.137"
ARG MARKITDOWN_VERSION="0.1.10"
ARG MARKITDOWN_MCP_VERSION="0.0.1a9"
ARG REDIS_MCP_SERVER_VERSION="0.5.1"
ARG MONGODB_LENS_VERSION="9.2.0"
ARG REA_VERSION="7.1.0"
ARG GHIDRA_VERSION="Ghidra_12.2_build/ghidra_12.2_PUBLIC_20261016"
ARG PLAYWRIGHT_MCP_VERSION="0.0.88"
ARG PLAYWRIGHT_CLI_VERSION="0.1.27"
ARG SERENA_VERSION="2.1.0"
ARG RUST_ANALYZER_VERSION="2026-12-14"
ARG CONTEXT_MODE_VERSION="2.2.24"
ARG CODEGRAPH_VERSION="1.6.7"

###############################################################################
# general dependencies
###############################################################################

RUN apt-get update &&\
    apt-get install -y \
        git \
        python3 \
        pipx \
        mc \
        nano \
        micro \
        cloc \
        jq \
        yq \
        7zip \
        bzip2 \
        gzip \
        xz-utils \
        zip \
        ca-certificates \
        curl \
        wget \
        openssl \
        iputils-ping \
        net-tools \
        gnupg \
        pkg-config \
        software-properties-common \
        locales \
        sudo \
        ${INSTALL_ADDITIONAL} \
        &&\
    \
    if [ ${INSTALL_CPP} -ne 0 ]; then \
        apt-get install -y gcc g++ gdb binutils make cmake; \
    fi &&\
    \
    if [ ${INSTALL_MERCURIAL} -ne 0 ]; then \
        apt-get install -y mercurial; \
    fi &&\
    \
    if [ ${INSTALL_RUST} -ne 0 ]; then \
        apt-get install -y rustc cargo; \
    fi &&\
    \
    if [ ${INSTALL_JAVA} -ne 0 ]; then \
        apt-get install -y openjdk-25-jdk maven gradle; \
    fi &&\
    \
    if [ ${INSTALL_PHP} -ne 0 ]; then \
        apt-get install -y \
            php-cli \
            php-curl \
            php-intl \
            php-gd \
            php-json \
            php-mbstring \
            php-pgsql \
            php-mysql \
            php-redis \
            php-xml \
            php-yaml \
            php-zip \
            composer; \
    fi &&\
    \
    if [ ${INSTALL_IMAGEMAGICK} -ne 0 ]; then \
        apt-get install -y imagemagick; \
    fi &&\
    \
    if [ ${INSTALL_LIBREOFFICE} -ne 0 ]; then \
        apt-get install -y libreoffice; \
    fi &&\
    \
    if [ ${INSTALL_FFMPEG} -ne 0 ]; then \
        apt-get install -y ffmpeg; \
    fi &&\
    \
    if [ ${INSTALL_PANDOC} -ne 0 ]; then \
        apt-get install -y \
            pandoc \
            librsvg2-bin \
            texlive-latex-extra \
            texlive-latex-recommended \
            texlive-xetex \
            texlive-luatex \
            libjs-mathjax \
            libjs-katex \
            citation-style-language-styles; \
    fi &&\
    \
    if [ ${INSTALL_UV} -ne 0 ]; then \
        pipx install --global uv; \
    fi &&\
    rm -rf /var/lib/apt/lists/* &&\
    \
    locale-gen en_US.UTF-8

###############################################################################
# env
###############################################################################

ENV LANG="en_US.UTF-8" \
    JAVA_HOME="/usr/lib/jvm/java-25-openjdk-amd64" \
    GHIDRA_INSTALL_DIR="/opt/ghidra_12.2_PUBLIC"

###############################################################################
# user & group    
###############################################################################
    
RUN userdel -r ubuntu &&\
    \
    groupadd --gid ${OPENCODE_GID} opencode &&\
    useradd --home /home/opencode --uid ${OPENCODE_UID} --gid ${OPENCODE_GID} --shell /bin/bash opencode &&\
    \
    cd /home &&\
    mkdir opencode &&\
    chown opencode:opencode opencode &&\
    \
    echo "opencode ALL=(ALL:ALL) NOPASSWD: ALL" | tee /etc/sudoers.d/opencode &&\
    chmod 0440 /etc/sudoers.d/opencode

###############################################################################
# nodejs    
###############################################################################

RUN mkdir -p /etc/apt/keyrings &&\
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg &&\
    echo \
"Types: deb \n\
URIs: https://deb.nodesource.com/node_${NODE_MAJOR}.x/ \n\
Suites: nodistro \n\
Components: main \n\
Signed-By: /etc/apt/keyrings/nodesource.gpg" | tee /etc/apt/sources.list.d/nodesource.sources &&\
    apt-get update &&\
    apt-get install -y nodejs &&\
    rm -rf /var/lib/apt/lists/*

###############################################################################
# golang    
###############################################################################

RUN if [ ${INSTALL_GOLANG} -ne 0 ]; then \
        add-apt-repository -y ppa:longsleep/golang-backports &&\
        apt-get update &&\
        apt-get install -y golang gopls "golang-${GOLANG_VERSION}" &&\
        rm -rf /var/lib/apt/lists/*; \
    fi

###############################################################################
# postgres-steward-mcp
###############################################################################

RUN if [ ${INSTALL_POSTGRES_STEWARD_MCP} -ne 0 ]; then \
        cd /tmp &&\
        mkdir postgres-steward-mcp &&\
        cd postgres-steward-mcp &&\
        wget -O postgres-steward-mcp.tar.gz "https://github.com/a-lafon/postgres-steward-mcp/releases/download/v${POSTGRES_STEWARD_MCP_VERSION}/postgres-steward-mcp_${POSTGRES_STEWARD_MCP_VERSION}_linux_amd64.tar.gz" &&\
        tar -xvf postgres-steward-mcp.tar.gz &&\
        mv postgres-steward-mcp /usr/local/bin/ &&\
        cd / &&\
        rm -rf /tmp/postgres-steward-mcp; \
    fi

###############################################################################
# ddgs[mcp]
###############################################################################

RUN if [ ${INSTALL_DDGS} -ne 0 ]; then \
        pipx install --global "ddgs[mcp]==${DDGS_VERSION}"; \
    fi

###############################################################################
# dbhub
###############################################################################

RUN if [ ${INSTALL_DBHUB} -ne 0 ]; then \
        npm install -g "@bytebase/dbhub@${DBHUB_VERSION}"; \
    fi

###############################################################################
# graphify
###############################################################################

RUN if [ ${INSTALL_GRAPHIFY} -ne 0 ]; then \
        pipx install --global "graphifyy[pdf, office, svg, mcp, sql, postgres]==${GRAPHIFY_VERSION}"; \
    fi

###############################################################################
# rea
###############################################################################

RUN if [ ${INSTALL_REA} -ne 0 ]; then \
        npm install -g "rea-agents@${REA_VERSION}"; \
    fi

###############################################################################
# ghidra
###############################################################################

RUN if [ ${INSTALL_GHIDRA} -ne 0 ]; then \
        cd /opt &&\
        wget -O ghidra.zip "https://github.com/NationalSecurityAgency/ghidra/releases/download/${GHIDRA_VERSION}.zip" &&\
        unzip ghidra.zip &&\
        rm ghidra.zip; \
    fi

###############################################################################
# rizin
###############################################################################

RUN if [ ${INSTALL_RIZIN} -ne 0 ]; then \
        echo 'deb http://download.opensuse.org/repositories/home:/RizinOrg/xUbuntu_24.04/ /' | tee /etc/apt/sources.list.d/home:RizinOrg.list &&\
        curl -fsSL https://download.opensuse.org/repositories/home:RizinOrg/xUbuntu_24.04/Release.key | gpg --dearmor | tee /etc/apt/trusted.gpg.d/home_RizinOrg.gpg > /dev/null &&\
        apt-get update &&\
        apt-get install -y rizin; \
    fi

###############################################################################
# markitdown
###############################################################################

RUN if [ ${INSTALL_MARKITDOWN} -ne 0 ]; then \
    pipx install --global \
        "markitdown[all]==${MARKITDOWN_VERSION}" \
        "markitdown-mcp==${MARKITDOWN_MCP_VERSION}"; \
    fi

###############################################################################
# redis-mcp-server
###############################################################################

RUN if [ ${INSTALL_REDIS_MCP_SERVER} -ne 0 ]; then \
        pipx install --global "redis-mcp-server==${REDIS_MCP_SERVER_VERSION}"; \
    fi

###############################################################################
# mongodb-lens
###############################################################################

RUN if [ ${INSTALL_MONGODB_LENS} -ne 0 ]; then \
        npm install -g "mongodb-lens@${MONGODB_LENS_VERSION}"; \
    fi

###############################################################################
# playwright-cli
###############################################################################

RUN if [ ${INSTALL_PLAYWRIGHT_CLI} -ne 0 ]; then \
        npm install -g "@playwright/cli@${PLAYWRIGHT_CLI_VERSION}"; \
    fi

###############################################################################
# playwright-mcp
###############################################################################

RUN if [ ${INSTALL_PLAYWRIGHT_MCP} -ne 0 ]; then \
        npm install -g "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}"; \
    fi

###############################################################################
# serena
###############################################################################

RUN if [ ${INSTALL_SERENA} -ne 0 ]; then \
        pipx install --global "serena-agent==${SERENA_VERSION}"; \
    fi

###############################################################################
# rust-analyzer
###############################################################################

RUN if [ ${INSTALL_RUST_ANALYZER} -ne 0 ]; then \
        cd /opt &&\
        wget -O rust-analyzer.gz "https://github.com/rust-lang/rust-analyzer/releases/download/${RUST_ANALYZER_VERSION}/rust-analyzer-x86_64-unknown-linux-gnu.gz" &&\
        gunzip rust-analyzer.gz &&\
        chmod +x rust-analyzer &&\
        mv rust-analyzer /usr/local/bin; \
    fi

###############################################################################
# context-mode
###############################################################################

RUN if [ ${INSTALL_CONTEXT_MODE} -ne 0 ]; then \
        npm install -g "context-mode@${CONTEXT_MODE_VERSION}"; \
    fi

###############################################################################
# codegraph
###############################################################################

RUN if [ ${INSTALL_CODEGRAPH} -ne 0 ]; then \
        npm install -g "@colbymchenry/codegraph@${CODEGRAPH_VERSION}"; \
    fi

###############################################################################
# opencode
###############################################################################

RUN npm install -g "@opencode/cli@${OPENCODE_VERSION}"

###############################################################################
# run configuration
###############################################################################

USER opencode

WORKDIR /home/opencode

CMD ["/bin/bash", "-c", "opencode serve --hostname 0.0.0.0 --port 4096"]
