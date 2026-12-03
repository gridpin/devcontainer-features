# Dev Container Features: GridPin

A [Dev Container Feature](https://containers.dev/implementors/features/) that installs `gridpin`, a free,
open-source geocoder you run yourself: an offline alternative to a geocoding API. Forward, reverse and batch
geocoding from one local file per country, with no API key, and no address leaves the machine.

```jsonc
// .devcontainer/devcontainer.json
{
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/gridpin/devcontainer-features/gridpin:1": {}
  }
}
```

| Option | Default | Meaning |
|---|---|---|
| `version` | `latest` | Release to install, or a number such as `0.11.0`. `latest` is read when the container is built. |
| `countries` | empty | Country files to download during the build, comma separated (`rs,mc`). Empty downloads none: some files are over a gigabyte. |

After the build: `gridpin sheets list`, then `gridpin sheets fetch rs`, then calls as in
the [documentation](https://gridpin.dev/docs).

The installer takes the static Linux archive of the release for the container's architecture (x86_64 or aarch64),
checks it against `SHA256SUMS` of the same release and stops if it does not match. It works on Debian, Ubuntu and
Alpine; where `curl` is missing it installs `curl`, `ca-certificates`, `tar` and `coreutils` (and `bash` on Alpine, which the dev container tools expect) with the system's package manager.

Apache-2.0. Source of the program: <https://github.com/gridpin/gridpin>.
