"""Run both native implementations on independent copies of one publication."""
from pathlib import Path
import os
import sys
import subprocess
import tempfile
import difflib

ROOT = Path(__file__).resolve().parents[1]
CREXX = ([ROOT / 'crexx/build'] if '--native' in sys.argv else
         ['crexx', ROOT / 'crexx/build.crexx', '--args'])
COMMANDS = (['rexx', ROOT / 'build.rexx'], CREXX)
CHAPTER = r"""# Test

Rexx cRexx cREXX Rexx- cREXX- here café.

<!--index-->Alpha and <!--index-->Beta end

<!--index:One!Two--> after

An <!--index-->entry here[^simple].

[^simple]: Simple note.

First[^one] then second[^two] here. Retained sentence.

[^one]: Note.
[^two]: <!--cite-->[Book]

<!--cite-->[Book] or <!--cite-->[Other.Key].

\hyperlink{Mixed}{Read Me}

Before
```rexx <!--My_File.rexx-->
say 'First'
```
After

````rexx <!--My_File.rexx-->
say 'Second'
```
````

```
echo Hello
```

<!--splice--echo Mixed_Case-->

<!--listasm--File_A.rxas-->
"""

def run(command, base, env):
    source = base / 'My Book'
    work = source / 'tex/book'
    work.mkdir(parents=True)
    (source / 'My Book.tex').write_text('driver')
    (source / 'Part.1 A.md').write_text(CHAPTER)
    (source / 'Part.1 A.tex').write_text('stale')
    (source / 'images/sub').mkdir(parents=True)
    (source / 'images/sub/picture.bin').write_bytes(bytes(range(256)))
    (source / 'Another.md').write_text('# Second chapter')
    dest = base / 'Cloud Drive'
    dest.mkdir()
    env = dict(env, CLOUDDRIVE=str(dest))
    subprocess.run(command + ['prepare'], cwd=work, env=env, check=True)
    assert not (work / 'tools').exists()
    assert (work / 'Another.tex').is_file()
    subprocess.run(command + ['-copy'], cwd=work, env=env, check=True)
    assert (dest / 'My Book.pdf').read_bytes() == b'PDF\n'
    files = {str(p.relative_to(work)): p.read_bytes() for p in work.rglob('*') if p.is_file()}
    tex = files['Part.1 A.tex'].decode()
    for snippet in (r'\index{Alpha}', r'here\footnote{Simple note.}.', r'\index{One!Two}', r'\footnote{\cite{Book}} here. Retained sentence.',
                    r'\cite{Book} or \cite{Other.Key}.',
                    r'\pageref{Mixed}', 'echo Mixed_Case', 'File_A.rxas',
                    r'\crexx{}-', 'Part.1 A-code-2.txt'):
        assert snippet in tex, snippet
    assert files['My_File.rexx'] == b"say 'Second'\n```\n"
    assert files['Part.1 A-code-1.txt'] == b"say 'First'\n"
    assert files['images/sub/picture.bin'] == bytes(range(256))
    assert files['tools'].splitlines() == [b'xelatex', b'makeindex', b'biber'] * 2 + [b'xelatex', b'xdvipdfmx']
    if sys.platform == 'darwin':
        opened = work / 'opened'
        for path in (str(dest).replace(' ', r'\ '), str(base / 'missing'), ''):
            target = dest / 'My Book.pdf'
            target.unlink(missing_ok=True)
            result = subprocess.run(command + ['-copy', '-show'], cwd=work,
                                    env=dict(env, CLOUDDRIVE=path))
            assert (result.returncode == 0) == target.exists() == (r'\ ' in path)
            assert Path(opened.read_text().strip()).samefile(work / 'My Book.pdf')
            opened.unlink()
    failed = dict(env, FAIL_TOOL='makeindex')
    assert subprocess.run(command, cwd=work, env=failed).returncode == 1
    assert not (work / 'My Book.pdf').exists()
    (source / 'Part.1 A.md').write_text('```rexx\nmissing end')
    assert subprocess.run(command + ['prepare'], cwd=work, env=env).returncode == 1
    return files

with tempfile.TemporaryDirectory() as tmp:
    tools = Path(tmp)
    for name in ('xelatex', 'makeindex', 'biber', 'xdvipdfmx', 'open'):
        tool = tools / name
        tool.write_text("""#!/bin/sh
echo "${0##*/}" >>tools
if [ "$FAIL_TOOL" = "${0##*/}" ]; then exit 7; fi
case ${0##*/} in
  open) echo "$1" >opened ;;
  xelatex) echo settled >'My Book.log' ;;
  makeindex) echo '1 accepted, 0 rejected).' >'My Book.ilg' ;;
  xdvipdfmx) echo PDF >'My Book.pdf' ;;
esac
""")
        tool.chmod(0o755)
    env = dict(os.environ, PATH=tmp + ':' + os.environ['PATH'])
    a, b = [run(cmd, tools / str(i), env) for i, cmd in enumerate(COMMANDS)]
    assert a.keys() == b.keys(), a.keys() ^ b.keys()
    for path in a:
        assert a[path] == b[path], (path, list(difflib.diff_bytes(difflib.unified_diff, a[path].splitlines(True), b[path].splitlines(True))))
    print('Parity OK')
