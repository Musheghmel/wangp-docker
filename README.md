# wangp-docker

[WanGP](https://github.com/deepbeepmeep/Wan2GP) with its Python environment already installed, for
rented GPU servers. A new server skips the 5–10 minute install and only has to download the models.

- Image: `ghcr.io/musheghmel/wangp-docker:latest`, and one tag per WanGP commit (first 7 characters).
- WanGP is in `/opt/WanGP`, its environment in `/opt/WanGP/env_uv`: Python 3.11.14, PyTorch 2.10
  for CUDA 13.0, Triton 3.6.
- No models are included.
- Needs an NVIDIA driver of version 580 or newer (CUDA 13.0).

## Building

Every push to `main` builds and publishes the image. To build another WanGP commit, run the
**Build image** workflow by hand and give the commit, or change `WANGP_REF` in the `Dockerfile`.

## As a lium.io template

Docker image `ghcr.io/musheghmel/wangp-docker`, tag `latest`, internal port `22`, volume
`/workspace`, start command:

```
bash -c 'mkdir -p /root/.ssh; echo USER_PUBLIC_KEY > /root/.ssh/authorized_keys; chmod 600 /root/.ssh/authorized_keys; service ssh start; touch /root/container_ready; sleep infinity'
```
