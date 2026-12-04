# aimage
AI development OCI image, with scripts that support easy use.

## How to use
Add the following to `.zshrc`:
```bash
link-script() {
    ln -sf "$1" "$HOME/bin/$(basename "$1" .sh)"
}

link-script $HOME/.../aimage/scripts/aws_export.sh
source $HOME/.../aimage/scripts/oc.sh
```

copy the config files to:
```bash
cp config/opencode.jsonc ~/.config/opencode/opencode.jsonc
cp config/opencode.jsonc ~/.config/msb/opencode-sb.yaml
```

Build the image:
```bash
podman build . -t aimage:latest
```
Save the image into the microsandbox registry:

```
podman save aimage:latest | msb load
```

Setup microsandbox to work with the registry:
```bash
cp config/microsandbox.jsonc ~/.microsandbox/config.json
```

Source the zshrc:
```bash
source ~/.zshrc
```

Now we can finally use the sandbox
```bash
cd ~/my/code/location
oc
```
