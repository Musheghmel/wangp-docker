# WanGP with its Python environment, ready to render on a rented GPU server.
# No model is included: they are downloaded when the server starts.
#
# CUDA 13.0 needs an NVIDIA driver of version 580 or newer on the server.
FROM nvidia/cuda:13.0.2-devel-ubuntu24.04

ARG WANGP_REF=58c475d3f6b97bc7d1cc31c12b58a9091423954c

ENV DEBIAN_FRONTEND=noninteractive \
    UV_NO_CACHE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_INSTALL_DIR=/opt/python \
    UV_HTTP_TIMEOUT=60 \
    HF_XET_HIGH_PERFORMANCE=1

# Tools the setup and the render workers use (the setup's small scripts run on the system python3), and an SSH server: GPU hosts such as lium.io
# start it from the template's start command, with the renter's key.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      tmux git git-lfs ffmpeg curl ca-certificates openssh-server build-essential python3 \
      libgl1 libglib2.0-0 \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /run/sshd /root/.ssh \
 && chmod 700 /root/.ssh

COPY --from=ghcr.io/astral-sh/uv:0.9 /uv /uvx /usr/local/bin/

# WanGP at one fixed commit, so every server gets the same version.
RUN git init -q /opt/WanGP \
 && cd /opt/WanGP \
 && git remote add origin https://github.com/deepbeepmeep/Wan2GP.git \
 && git fetch -q --depth 1 origin "$WANGP_REF" \
 && git checkout -q FETCH_HEAD

WORKDIR /opt/WanGP

# The same stack the studio installs by hand: Python 3.11.14, PyTorch 2.10 for CUDA 13.0,
# WanGP's requirements and Triton 3.6. The environment is called env_uv, as WanGP expects.
# huggingface_hub stays at the version WanGP's requirements pick: WanGP patches its download
# functions, and a newer one breaks them ("_xet_get() got an unexpected keyword argument 'tqdm_class'").
RUN uv python install 3.11.14 \
 && uv venv --python 3.11.14 env_uv \
 && uv pip install --python env_uv/bin/python \
      torch==2.10.0 torchvision==0.25.0 torchaudio==2.10.0 \
      --index-url https://download.pytorch.org/whl/cu130 \
 && uv pip install --python env_uv/bin/python -r requirements.txt \
 && uv pip install --python env_uv/bin/python -U "triton>=3.6,<3.7" \
 && env_uv/bin/python -c "import torch, triton; print('torch', torch.__version__, 'cuda', torch.version.cuda, 'triton', triton.__version__)" \
 && echo "$WANGP_REF" > /opt/WanGP/.wangp_ref \
 && touch env_uv/.wangp_install_ok

CMD ["sleep", "infinity"]
