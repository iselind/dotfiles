# Pi configuration

The settings, models and Ollama connection details that steer how Pi works for me. `setup.sh`
symlinks them into `~/.pi/agent/`, so they are version-controlled and follow me
between machines.

## How to install Pi

Pi is installed via the official installer. The dotfiles repo only manages the
config files — not the binary itself.

### Install Pi

```bash
curl -fsSL https://pi.dev/install.sh | sh
```

### Install pi-ollama (Ollama provider for Pi)

```bash
pi install npm:pi-ollama
```

### Verify

```bash
pi --version
```
