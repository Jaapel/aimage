FROM ubuntu:resolute

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update -y \
    && apt-get install -y --no-install-recommends git jq curl build-essential ca-certificates vim  \
    gfortran libfftw3-dev \
    && update-ca-certificates \
    && rm -rf /var/lib/apt/lists/*
# Create user and switch
RUN groupadd -g 1001 aigroup && \
    useradd -m -u 1001 -g aigroup aiuser
ENV PIXI_CACHE_DIR=/var/lib/pixi/cache
RUN mkdir -p -m 777 /var/lib/pixi && mkdir -m 777 /var/lib/pixi/envs
USER 1001:1001
ENV HOME=/home/aiuser
WORKDIR /home/aiuser
RUN printf '\neval "$(pixi completion --shell bash)"\n' >> "${HOME}/.bashrc"
ENV PATH="${HOME}/.pixi/bin:${PATH}"
# Add pixi config to ignore the "moved environment" errors
ENV PIXI_VERSION=0.84.2
RUN curl -fsSL "https://github.com/prefix-dev/pixi/releases/download/v${PIXI_VERSION}/pixi-$(uname -m)-unknown-linux-musl" -o pixi \
    && chmod +x pixi \
    && mkdir bin \
    && mv pixi bin/pixi
ENV PATH=$PATH:$HOME/bin
ADD config/pixi_config.toml $HOME/.pixi/config.toml
RUN curl -fsSL https://opencode.ai/v2/install | bash
ENV PATH=$PATH:$HOME/.opencode/bin
