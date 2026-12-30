# TextTools

Set of Text Tools supporting different publications which use a process to build from Markdown to XeTex.

Goals:

- bridge a change from Latex source to Markdown source
- enable different and future text toolchains to run on that Markdown source 

## Added functionality
This toolset add some functionality to Markdown, using a comment escape mechanism. To limit the dependencies on `pandoc`, the latter is only used for straightforward conversion.

- tags for bibliography and citation
- tags for index generation

Use of Latex tags is still valid and possible, these will pass through and will be used for print document generation; for use as online documentation this use is discouraged.

|Tag   |Use   |Example   |   |   |
|---|---|---|---|---|
| `<!--index-->`  | add index entry for next word  | `<!--index-->`Rexx  |   |   |
| `<--index:`word,word`>`  | add index entries with level   |   |   |   |
| `<!--cite-->`  | use citation from `bibliography.bib`  |   |   |   |
| ``` | inline source will be written to a file| ```rexx (to specify language to listings)

Table: Comment-hidden tags. {#tbl:id}

Note: {#tbl:id} signals to pandoc that this table goes into the list of tables.

## Build a publication

Keep chapters in the publication root alongside a master TeX file named
after the directory, for example `Demo/Demo.tex`. Use a separate basename
for each Markdown chapter. Run either command from `Demo/tex/book`, a
disposable working directory. Both commands produce `Demo.pdf` there.

```sh
mkdir -p tex/book
cd tex/book

# ooRexx (the original entry point forwards to oorexx/build.rexx)
rexx ~/apps/TextTools/build.rexx

# cREXX VM
crexx ~/apps/TextTools/crexx/build.crexx

# Pass publication options after --args
crexx ~/apps/TextTools/crexx/build.crexx --args -copy -show

# Package once on each target platform, then rerun after source changes
crexx ~/apps/TextTools/crexx/build.crexx --native --noexec

# Run the resulting native executable
~/apps/TextTools/crexx/build -copy -show
```

Use a recent Pandoc supporting `--syntax-highlighting=none`. For PDF builds
install XeLaTeX, makeindex, Biber, xdvipdfmx and your publication's fonts
and packages. Only build trusted publications because XeLaTeX runs with
shell escape enabled. The cREXX entry point is a single Level B source file.
The driver writes build products beside the source. Use a writable checkout
and a cREXX installation with native packaging support for `--native`.
Use the appropriate local paths on each platform (for example `build.exe`
on Windows). The optional Unix `crexx/build.sh` compatibility wrapper
forwards its arguments to the driver and honors `CREXX_BIN`.

All three invocations accept the same arguments.

- `prepare` converts Markdown, extracts listings and stages assets without typesetting.
- `build` (default) also runs the PDF tools. Append `-copy` to copy the PDF
  to an existing `CLOUDDRIVE` directory, `-show` to open it on macOS, or
  `-crexx` to upload it to `netrexx@rexxla.org:files/crexx/docs`. The latter
  is a publishing option, independent of which interpreter you use.

For `CLOUDDRIVE`, both launchers accept spaces and shell-escaped spaces
such as `Mobile\ Documents`. With `-copy -show`, macOS opens the local PDF
even if copying fails. A failed copy still produces a nonzero exit status.

## Compatibility and tests

The cREXX implementation adapts `tools/texttools` from `crexx-fork`
(revision `112fc3b111b349127956f063df996083e84a7497`). The four-manual
driver, font profiles, highlighting and chapter-specific rewrites remain
in that repository. Both implementations here use the publication's own
`listings`, `terminaloutput` and `\splice` definitions.

Compared with the older ooRexx scripts, both versions regenerate all chapters,
preserve filename case, disable Pandoc wrapping and YAML metadata blocks,
and keep separate numbered snapshots for repeated listing names.
A named fence such as ```` ```rexx <!--Example.rexx--> ```` writes the latest
body to `Example.rexx` and prints each snapshot separately. Use plain filenames
without directory components. Both builds stop on tool errors and run
additional XeLaTeX passes to settle references after indexing and Biber.

Run `python3 tests/parity.py` from this checkout to compare generated files
using real Pandoc and substitute PDF tools. Add `--native` to test the packaged executable. Run `sh tests/pdf.sh` for a real
PDF comparison with `pdftotext`.

## Use as a git submodule
It is also possible to check this out as a submodule of the git repo that contains your publication.
This way, you have more control over what works for a specific publication and can do controlled upgrades and rollbacks for that publication only. You don't *have to* check that in, but generally when cooperating on a document that is the way to go; also, leaving concurrent work on other documents alone is a useful goal in itself. An alternative to this submodule approach is to locallt branch the TextTools directory for changes, and then testing the other documents before merging back into `main`. 

To use as a submodule, do:

- git submodule add 

in a repository that has this submodule defined but not checked out:

- git submodule init

- git submodule update

If you the cd into TextTools and you get the message (after doing a git status)

```
➜  TextTools git:(eab7367) git status
HEAD detached at eab7367
nothing to commit, working tree clean
```

Your head is detached. Switch to branch `main`
```
➜  TextTools git:(eab7367) git checkout main
Previous HEAD position was eab7367 add .gitignore to lose emacs backups
Switched to branch 'main'
Your branch is up to date with 'origin/main'.
```
## Remove a git submodule

When done with TextTools as a submodule (say, when the document is stable or in maintenance mode), the git submodule can easly be removed, in order to run the text conversion on a central version on your system. For this, follow the following recipe:

```
# Remove the submodule entry from .git/config
git submodule deinit -f path/to/submodule

# Remove the submodule directory from the superproject's .git/modules directory
rm -rf .git/modules/path/to/submodule

# Remove the entry in .gitmodules and remove the submodule directory located at path/to/submodule
git rm -f path/to/submodule
```
