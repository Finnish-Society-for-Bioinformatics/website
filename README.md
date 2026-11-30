# How to build and preview the website

_Note_: The following instructions have been tested on desktop Linux. They
should work on Windows Subsystem for Linux and macOS.

1. Install [Quarto](https://docs.posit.co/resources/install-quarto.html) and
   [R](https://www.r-project.org/).
   1. [Install](https://git-scm.com/downloads/linux) git.
   2. [Generate](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent)
      and
      [add](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account)
      an SSH key to your GitHub account.
   3. Clone this repo to your machine: `git clone
git@github.com:Finnish-Society-for-Bioinformatics/website.git`
   4. Enter the repository `cd website`.
   5. When the website code updates, you only need to run `git pull` from the
      repository to receive new updates.
   6. Run `quarto preview`. The website should open in browser.
   7. If needed, install required packages:
      - Enter R console with `R` command.
      - Run `install.packages(c("knitr", "rmarkdown", "yaml"))`.

# Checks before approving a pull request

Every pull request runs the **render-check** job from
`.github/workflows/publish.yml`. It installs the R dependencies and renders the
whole site with Quarto, so a broken page or R chunk fails the check.

Maintainers should approve and merge a pull request only after the
`Quarto Publish / render-check` check has passed. To enforce this in GitHub,
open **Settings → Branches → Branch protection rules** for `main`, enable
**Require status checks to pass before merging**, and select
**Quarto Publish / render-check**.

To run the same check locally before opening a pull request:

```bash
quarto render
```

# Publishing a branch preview on GitHub Pages

The `Website preview` workflow renders a branch and copies it to a
subdirectory of `gh-pages`, leaving the live site at the repository root
untouched. The preview path is derived from the branch name, with characters
that are not URL-friendly replaced by `-`:

```text
https://bioinf.fi/preview/<branch-name>/
```

For example, `bioconductor-communities` is published at:

```text
https://bioinf.fi/preview/bioconductor-communities/
```

The workflow runs automatically when any branch other than `main` is pushed.
To run it manually or choose a custom preview path, open
**Actions → Website preview → Run workflow**. The workflow must exist on the
default branch before the manual trigger is available.

A later deployment of `main` force-pushes `gh-pages` and removes the preview.
Re-run the preview workflow when you need it again.
