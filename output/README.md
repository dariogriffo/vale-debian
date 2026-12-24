<div align="center">

# Vale

**A markup-aware linter for prose.**

![GitHub Release](https://img.shields.io/github/v/release/vale-cli/vale)
![GitHub License](https://img.shields.io/github/license/vale-cli/vale)

</div>

## About

Vale checks prose against a style guide. It reads Markdown, AsciiDoc,
reStructuredText, HTML, Org, XML and the comments and strings in source
code, and only lints the prose: code blocks, URLs and markup are skipped.
Rules are YAML files grouped into styles, so a team can enforce its own
voice, terminology and spelling.

## Getting started

Vale ships with no styles. Create a `.vale.ini` at the root of your project:

```ini
StylesPath = styles
MinAlertLevel = suggestion

Packages = Google

[*.{md,adoc,rst}]
BasedOnStyles = Vale, Google
```

Then download the packages it lists and lint:

```sh
vale sync          # downloads Google into ./styles, plus any grammars/models
vale README.md     # or a directory: vale docs/
```

Run `vale sync` again whenever you change `Packages`. Published styles
include Microsoft, Google, RedHat, write-good, proselint, Joblint and
alex. A user-wide configuration goes in `~/.config/vale/.vale.ini`
(`vale ls-dirs` prints every path Vale reads).

## Optional helpers

- **xsltproc** (Suggests): needed to lint XML files
  (`sudo apt install xsltproc`). AsciiDoc and reStructuredText are read
  natively, without asciidoctor or docutils.
- **DITA Open Toolkit** (`dita` command) for `.dita` files and
  **typst2vast** for Typst: neither is in the Debian or Ubuntu archives
  (Debian's `dita-ot` 1.5 has no `dita` command); install them yourself if
  you need those formats.

Shell completions for bash, zsh and fish are installed with the package.

**[Read the documentation](https://docs.vale.sh)**
