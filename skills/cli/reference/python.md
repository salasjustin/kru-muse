# Python CLI traps

Reproduced on **Python 3.15.3** (`linux/x64`, 2026-12-25) with typer 0.29.5 (which vendors click as `typer._click` and needs Python 3.11) and platformdirs 4.16.0. The argparse color trap was reproduced on 3.14.3 (2026-10-05).

## The broken-pipe recipe
`cmd | head -1` gives a `BrokenPipeError` traceback and exit **120** (the traceback's exit 1, then the failed flush at shutdown). The Python docs' recipe (`signal` module, *Note on SIGPIPE*), around the whole `main`:
```python
try:
    main()
    sys.stdout.flush()
except BrokenPipeError:
    os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())  # the shutdown flush goes nowhere
    sys.exit(0)
```
Reproduced: empty stderr, exit 0, and `set -o pipefail` stays green. The docs' version exits 1; 0 is the `SKILL.md` contract. `signal.signal(SIGPIPE, SIG_DFL)` also silences it, and kills the process on a socket's broken pipe too.

## argparse
- **3.14 colors usage errors by stdout's TTY; 3.15 checks the stream it writes to.** On 3.14 `ArgumentParser(color=True)` is the default and its check reads `sys.stdout`; usage errors go to stderr, so `cmd --bad 2>err.log` from a terminal writes escapes into the log. A tool that runs on 3.14 sets it after construction and before `add_subparsers()`: `if sys.version_info[:2] == (3, 14): parser.color = sys.stderr.isatty()`. The `color=` argument itself is a `TypeError` before 3.14. Help then colors only when both streams are TTYs.

## Prompts
- For `input()`, write the prompt to stderr yourself (`print(q, end="", file=sys.stderr, flush=True); input()`) after checking `sys.stdin.isatty()`.
- typer/click `confirm`/`prompt` take `err=True` to put the prompt on stderr. On typer 0.29.5 and click before 8.4 (before 8.5 on Windows) one space still reaches stdout, so skip the prompt (take `--yes`) when stdout is data. With `abort=True` and no TTY, `confirm` exits 1 with `Aborted.` on stderr.
- typer's `pretty_exceptions_show_locals` is `False` by default; leave it there — locals in a traceback are tokens in a CI log.

## Exit
- `sys.exit("message")` prints the message to stderr and exits 1; `sys.exit(None)` exits 0.
