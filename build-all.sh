#!/bin/bash

docker image build \
    --build-arg INSTALL_CPP=1 \
    --build-arg INSTALL_GOLANG=1 \
    --build-arg INSTALL_JAVA=1 \
    --build-arg INSTALL_RUST=1 \
    --build-arg INSTALL_PHP=1 \
    --build-arg INSTALL_MERCURIAL=1 \
    --build-arg INSTALL_IMAGEMAGICK=1 \
    --build-arg INSTALL_LIBREOFFICE=1 \
    --build-arg INSTALL_FFMPEG=1 \
    --build-arg INSTALL_PANDOC=1 \
    --build-arg INSTALL_POSTGRES_STEWARD_MCP=1 \
    --build-arg INSTALL_DBHUB=1 \
    --build-arg INSTALL_DDGS=1 \
    --build-arg INSTALL_GRAPHIFY=1 \
    --build-arg INSTALL_REA=1 \
    --build-arg INSTALL_GHIDRA=1 \
    --build-arg INSTALL_RIZIN=1 \
    --build-arg INSTALL_MARKITDOWN=1 \
    --build-arg INSTALL_REDIS_MCP_SERVER=1 \
    --build-arg INSTALL_MONGODB_LENS=1 \
    --build-arg INSTALL_PLAYWRIGHT_MCP=1 \
    --build-arg INSTALL_PLAYWRIGHT_CLI=1 \
    --build-arg INSTALL_SERENA=1 \
    --build-arg INSTALL_UV=1 \
    --build-arg INSTALL_RUST_ANALYZER=1 \
    --build-arg INSTALL_CONTEXT_MODE=1 \
    -t opencode:latest .
