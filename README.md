![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/vale-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/vale-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/vale-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/vale-debian)

<h1>
   <p align="center">
     <a href="https://github.com/vale-cli/vale"><img src="https://github.com/dariogriffo/vale-debian/blob/main/vale-logo.svg" alt="Vale Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/vale-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>Vale for Debian
   </p>
</h1>
<p align="center">
 Vale, a markup-aware linter for prose.
</p>

# Vale for Debian

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [Vale](https://github.com/vale-cli/vale)
hosted at [deb.griffo.io](https://deb.griffo.io)

The package and the command are both called `vale`. Neither Debian nor
Ubuntu ship it in their archives.

Supported distros (one package per architecture serves all of them):
- Debian Bookworm (12), Trixie (13), Forky (14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64)
- arm64 (aarch64)

These are the Linux architectures upstream publishes. There are no i386,
armhf, armel, ppc64el, s390x, riscv64 or loong64 packages.

The package contains upstream's statically linked `vale` binary (no runtime
library dependencies) and bash, zsh and fish completions generated with
`vale completion`. Upstream ships no man page; `vale --help` lists every
command and flag.

## Styles: `vale sync`

Vale ships with no styles. Put a `.vale.ini` at the root of your project:

```ini
StylesPath = styles
MinAlertLevel = suggestion

Packages = Google

[*.{md,adoc,rst}]
BasedOnStyles = Vale, Google
```

then run `vale sync` to download the listed packages into `StylesPath`
(plus any grammars and language models the configuration needs), and
`vale README.md` or `vale docs/` to lint. Run `vale sync` again whenever
`Packages` changes. A user-wide configuration lives in
`~/.config/vale/.vale.ini`; `vale ls-dirs` prints every path Vale reads.

Optional helpers:
- `xsltproc` (Suggests): needed to lint XML files. AsciiDoc and
  reStructuredText are read natively, so asciidoctor and docutils are not
  needed.
- DITA (`dita` from the DITA Open Toolkit) and Typst (`typst2vast`) files need
  external converters that are not in the Debian or Ubuntu archives.

This is an unofficial community project to provide a package that's easy to
install on Debian and Ubuntu. If you're looking for the Vale source code,
see [Vale](https://github.com/vale-cli/vale).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-vale-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-vale-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/vale-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y vale
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/vale-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <vale_version> <build_version> <architecture>
# Example: ./build.sh 3.33.1 1 arm64
```

### Build for all architectures
```sh
./build.sh <vale_version> <build_version> all
# Example: ./build.sh 3.33.1 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64)

## Disclaimer

- This repo is not open for issues related to Vale. This repo is only for _unofficial_ Debian packaging.
