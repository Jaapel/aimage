# aimage
AI development OCI image, with scripts that support easy use.

The image uses [pixi](https://pixi.sh/) as a python package manager and general development tool.
[Microsandbox](https://microsandbox.dev/) is used as a sandbox.
[Podman](https://podman.io/) is used to build OCI images.
AWS Bedrock is used to access different GenAI models.

## Prerequisites
- Install and expose the `aws` CLI
- Install and expose microsandbox CLI as `msb`
- Install and expose the `podman` CLI
- Obtain access to AWS Bedrock

## How to use
Add the following to `.zshrc` (or `.bashrc`):
```bash
link-script() {
    ln -sf "$1" "$HOME/bin/$(basename "$1" .sh)"
}

link-script <path-to>/aimage/scripts/aws_export.sh
source <path-to>/aimage/scripts/oc.sh
```

copy the config files to:
```bash
cp config/opencode.jsonc ~/.config/opencode/opencode.jsonc
cp config/sandbox.yaml ~/.config/msb/opencode-sb.yaml
```

Build the image:
```bash
podman build . -t aimage:latest
```

Save the image into the microsandbox registry:
```bash
podman save aimage:latest | msb load
```

Source the zshrc:
```bash
source ~/.zshrc
```

Now we can finally use the sandbox
```bash
cd /my/code/location
oc
```
