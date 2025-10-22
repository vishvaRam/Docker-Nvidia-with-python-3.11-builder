FROM nvidia/cuda:12.8.1-cudnn-runtime-ubuntu24.04

ENV DEBIAN_FRONTEND=noninteractive TZ=Etc/UTC

# Build prerequisites
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential wget curl ca-certificates gnupg \
      zlib1g-dev libncurses5-dev libgdbm-dev libnss3-dev libssl-dev \
      libreadline-dev libffi-dev libsqlite3-dev libbz2-dev && \
    rm -rf /var/lib/apt/lists/*

# Build and install Python 3.11.x
ARG PY_VER=3.11.14
RUN wget https://www.python.org/ftp/python/${PY_VER}/Python-${PY_VER}.tgz && \
    tar -xf Python-${PY_VER}.tgz && \
    cd Python-${PY_VER} && \
    ./configure --enable-optimizations --with-ensurepip=install && \
    make -j"$(nproc)" && \
    make altinstall && \
    cd / && rm -rf Python-${PY_VER}* 

# Wire python and pip to 3.11
# python3.11 is at /usr/local/bin/python3.11; pip3.11 at /usr/local/bin/pip3.11
RUN update-alternatives --install /usr/bin/python3 python3 /usr/local/bin/python3.11 30 && \
    update-alternatives --install /usr/bin/python  python  /usr/local/bin/python3.11 30 && \
    update-alternatives --install /usr/bin/pip3    pip3    /usr/local/bin/pip3.11   30 && \
    update-alternatives --install /usr/bin/pip     pip     /usr/local/bin/pip3.11   30

# Optional: uv install
RUN curl -fsSL https://astral.sh/uv/install.sh | sh && \
    cp $HOME/.local/bin/uv /usr/local/bin/uv && \
    cp $HOME/.local/bin/uvx /usr/local/bin/uvx

ENV PATH="/usr/local/bin:${PATH}" UV_LINK_MODE=copy

# Optional venv that uses 3.11; python now refers to 3.11
ENV VIRTUAL_ENV=/opt/venv
RUN python -m venv $VIRTUAL_ENV && \
    . $VIRTUAL_ENV/bin/activate && \
    python -m pip install --upgrade pip
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

WORKDIR /app
CMD ["python", "-c", "import sys, pip; print('Python', sys.version, 'pip', pip.__version__)"]
