<!-- TODO: Replace `:workflow-filename` with the name of the workflow when adding CI, then uncomment.
[![Tests](https://img.shields.io/github/actions/workflow/status/KennethTrecy/origenne_template/:workflow-filename.yml?style=for-the-badge)](https://github.com/KennethTrecy/origenne_template/actions/workflows/:workflow-filename.yml)
-->
![GitHub lines](https://img.shields.io/github/license/KennethTrecy/origenne_template?style=for-the-badge)
![GitHub release (latest SemVer)](https://img.shields.io/github/v/release/KennethTrecy/origenne_template?style=for-the-badge&display_name=tag&sort=semver)
![GitHub closed issues count](https://img.shields.io/github/issues-closed/KennethTrecy/origenne_template?style=for-the-badge)
![GitHub pull request count](https://img.shields.io/github/issues-pr-closed/KennethTrecy/origenne_template?style=for-the-badge)
![GitHub code size in bytes](https://img.shields.io/github/repo-size/KennethTrecy/origenne_template?style=for-the-badge)

# Origenne Template

> [!NOTE]
> This template continues
> **[KennethTrecy/origenne_template_sha1](https://github.com/KennethTrecy/origenne_template_sha1)**
> which was archived due to usage of old SHA1 object format. This new
> repository uses the new SHA256 object format.

This is a general template repository of Kenneth Trecy Tobias. Its purpose is
to be used for other templates/projects either by forking this repository,
copying its files, or merging its history to other existing
templates/projects.

<!--
The `origin` section may be used to indicate where the project (that is using
this template) came from or based from.

## Origin
Some parts of repository was based from [`master`] branch of [Origenne
Template].

-->

## Usage

### Initialization (for developers)
If you want to contribute, the repository should be initialized to adhere in
[Conventional Commits specification] for organize commits and automated
generation of change log.

#### Prerequisites
- [Node.js environment]
- [PowerShell] (for the `release`, `setup_codebase`, `merge_from_template` and
  `revert_commits_to` scripts)
- [pnpm] (optional)

#### Instructions
1. By running the command below, all your commits will be linted to follow the
   [Conventional Commits specification].
   ```
   $ npm install
   ```

   Or if you have installed [pnpm], run the following command:
   ```
   $ pnpm install
   ```
2. To generate the change log automatically, run the command below:
   ```
   $ npx changelogen --from=[tag name or branch name or commit itself] --to=master
   ```
   Or use the `release` script in `package.json` to create the release tag and
   print the change log to the console. It runs `release.ps1`, which computes
   the next version from the latest release tag in the current tree and the
   extracted commit messages, names the tag `v[version][-[pre-release name]]`,
   and annotates it with `Release of v[version][-[pre-release name]]`. No
   commit, GitHub release, or push is made:
   ```
   $ pnpm release
   ```

   The pre-release name is optional and independent from versioning. Pass it
   as an argument to use it for the tag (`-` prefix is optional), for example:
   ```
   $ pnpm release -- --name rc0
   ```
   If it is not passed, `release.ps1` reuses the pre-release name of the
   latest release tag, or else the one in the most recent `release:` commit
   message. The `name` in `package.json` (or the repository name) is excluded
   from this lookup; if nothing resolves, the tag has no pre-release name.

   The version is computed from the latest release tag and the commit
   messages by default. Pass it as an argument to override the computation:
   ```
   $ pnpm release -- --version 1.2.3
   ```
   It combines with `--name` (`pnpm release -- --version 1.2.3 --name rc0`
   creates `v1.2.3-rc0`). A version that already carries a pre-release suffix
   is used as-is and is not given another. An existing tag with the same name
   is removed and recreated from the current commit.

### Syncing template

#### For Newly-Created Repositories
To synchronize the files in this repository's history from the template:
1. Reset/rebase the local target branch on any desired branch. Usually, this
   is the `master` branch.
2. Run `./setup_codebase.ps1 [remote template branch]`.
3. When there are new changes from the remote template branch later, update
   the codebase with `./merge_from_template.ps1 [remote template branch]`
   which merges the template changes with `master` branch as target branch in
   downstream repository. Should the developer want to use another local
   branch as target branch, just run:
   `./merge_from_template.ps1 [remote template branch] [local target branch]`

#### For Old Repositories or New Developers
In case the reference to template repository was removed, follow the
instructions below to restore the linkage:
1. Locate the commit where that applied the changes from the template
   repository.
2. Create a branch in the located commit. Treat as the local target branch.
3. Add the remote using `git remote add template [template URL]`.
4. Fetch the branch with `git fetch template [remote template branch]`.
5. Checkout the branch directly:
   `git checkout template/[remote template branch]`.
6. Checkout and create a local template branch on the current commit by
   running: `git checkout -b template--[remote template branch]`.
7. Checkout and create a `merged_template` branch on the current commit by
   running: `git checkout -b merged_template`.
8. Run `git merge [local target branch] --allow-unrelated-histories` while on
   the `merged_template` branch. Resolve the conflicts if necessary.
9. Checkout the local target branch.
10. Apply the template changes with:
    `./merge_from_template.ps1 [remote template branch] [local target branch]`

### Specializing this template
When creating a specialized template/project from this repository, review the
following:
- `package.json`: update `license` and `engines`; keep `private` as a boolean
  `true` for private packages; adjust the `release` script if needed.
- `README.md`: replace the badges (including the commented-out CI badge),
  remove the "Origin" comment markers if you want to attribute this template,
  and remove/update the "How this name came up" section.
- Releases: there is no committed `CHANGELOG.md`; `release.ps1` prints the
  change log and creates the tag `v[version]` plus an optional pre-release
  name (`pnpm release -- --name [pre-release name]`). The `name` in
  `package.json` (falling back to the `origin` remote or the directory name)
  is excluded when inferring the pre-release name, so set `package.json`
  `name` to the project's own name.
- `commitlint.config.js` and `changelog.config.js`: adjust allowed types and
  changelog titles.
- `.vscode/tasks.json` and `.vscode/helper.code-snippets`: fill in
  project-specific commands and snippets.
- `setup_codebase.ps1` and `revert_commits_to.ps1`: update `$template_url` and
  the license commit hash (see "License" below), or remove the scripts if the
  project does not need them.
- If a package manager is used, regenerate and decide whether to commit its
  lockfile; root lockfiles are intentionally ignored in `.gitignore` (see
  below).

## Notes
It is optional to attribute this repository in other template/projects.

### Ignored files
The following are intentionally ignored by `.gitignore` and are not committed:
- `package-lock.json` and `pnpm-lock.yaml`: regenerate them with your package
  manager.
- Files matching `*hidden*`: local-only scratch files.

### License
The repository is licensed under [MIT-0]. Since this is a template repository,
you can remove license file if you want to use other license, or you can use
the template repository for a private template/project. You can run one of the
following commands below:
- Run `./revert_commits_to.ps1 strict` to restore the license back to MIT
  license.
- Run `./revert_commits_to.ps1 remove` to remove the license completely.
- Run `./revert_commits_to.ps1 retain` does nothing aside from informing you
  that license will be retained.

After that, *revert_commits_to.ps1* will be removed.

The script looks up the original `Create LICENSE` commit by message, then
restores or removes `LICENSE` from that commit in a single commit, so later
edits (year bumps, title changes) are overwritten and it keeps working on a
copy of the repository with different commit hashes.

### Want to contribute?
Read the [contributing guide] for different ways to contribute in the project.

### How this name came up
- Orig = ORIGin. Where the other projects would start.
- Gen = GENeral. It is for general purpose.
- Enne = kENNEth. Name of the author.

### Author
Coded by Kenneth Trecy Tobias.

### Disclaimer
This personal project may contain references to trademarks, which are included
in good faith. However, it is important to note that such references do not
indicate any endorsement, affiliation, or sponsorship by the respective
trademark holders unless explicitly stated.

<!--

[`master`]: https://github.com/KennethTrecy/origenne_template
[Origenne Template]: https://github.com/KennethTrecy/origenne_template

-->

[MIT-0]: https://github.com/KennethTrecy/origenne_template/blob/master/LICENSE
[Node.js environment]: https://nodejs.org/en/
[PowerShell]: https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell
[pnpm]: https://pnpm.io/installation
[Conventional Commits specification]: https://www.conventionalcommits.org/en/v1.0.0/
[contributing guide]: ./CONTRIBUTING.md
