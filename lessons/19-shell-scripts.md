---
title: Shell scripts
section: Shell scripts
learn: if and test, for loops, $1 and $#, command output in a script, exit codes
lab: clean
---
# Shell scripts

The exam asks for small scripts: take arguments, test something, loop over
input, use a command's output. Each script in this lesson goes in
`/usr/local/bin`, starts with the line `#!/bin/bash`, and must be
executable (`chmod +x`); the checks run it with arguments of their own, so
it has to work for any input, not only the example.

> `[ -d "$1" ]` is the `test` command: `-f` is a file, `-d` a folder,
> `-z` an empty string, `=` and `!=` compare strings, `-eq` `-lt` `-gt`
> compare numbers. Always quote variables: `"$1"` stays one argument
> even when it has spaces. `$#` is the number of arguments and `"$@"`
> all of them. `exit 2` ends the script with status 2; `echo ... >&2`
> writes to standard error. `bash -n FILE` checks a script's syntax
> without running it, and `bash -x FILE ARGS` shows each line as it
> runs.

## Greet, or say how
Write `/usr/local/bin/greet`: with one argument it prints `Hello, NAME` (the argument); with no argument it prints `usage: greet NAME` to standard error and exits with status 2. Printing usage and failing on bad input is what every good command does. Check it yourself: `greet ann`, then `greet; echo $?` prints the usage line and 2.

> A sketch of the shape (fill it in yourself):
>
> ```
> #!/bin/bash
> if [ $# -ne 1 ]; then
>     echo "usage: ..." >&2
>     exit 2
> fi
> echo "Hello, ..."
> ```
>
> `$?` holds the exit status of the last command, which is how you check
> the script's.

```hint
`$#` is how many arguments; `[ $# -lt 1 ]` tests it. `>&2` sends a line to stderr; `exit N` sets the status. chmod +x.
```

```check
# why: /usr/local/bin/greet is missing, not executable, or did not greet, or say its usage and exit 2
f=/usr/local/bin/greet
[ -x $f ] && [ "$($f Rick 2>/dev/null)" = 'Hello, Rick' ] && [ "$($f 'Ann Lee' 2>/dev/null)" = 'Hello, Ann Lee' ] &&
[ -z "$($f 2>/dev/null)" ] && [ "$($f 2>&1 >/dev/null)" = 'usage: greet NAME' ] && { $f >/dev/null 2>&1; [ $? -eq 2 ]; }
```

```solution
cat > /usr/local/bin/greet <<'X'
#!/bin/bash
if [ $# -lt 1 ]; then
    echo "usage: greet NAME" >&2
    exit 2
fi
echo "Hello, $1"
X
chmod 755 /usr/local/bin/greet
```

## Who logs in with bash
Write `/usr/local/bin/bash-users`: it prints the name of each user in `/etc/passwd` whose shell is `/bin/bash`, one name per line, in the file's order. This is reading a file field by field, which comes up often. Check it yourself: its output matches `grep '/bin/bash$' /etc/passwd | cut -d: -f1`.

> Two common ways. `read` with `IFS=:` splits each line on colons into
> variables:
>
> ```
> while IFS=: read -r name _ _ _ _ _ shell; do
>     ...
> done < /etc/passwd
> ```
>
> Or a `for` loop over a command's output, `for u in $(awk -F: ...
> /etc/passwd)`, where awk prints the first field (`$1`) of lines whose
> seventh (`$7`) is /bin/bash. Either is fine; the first copes with
> spaces, the second is shorter.

```hint
`/etc/passwd` has seven fields split by `:`. `while IFS=: read -r ...` splits a line into variables; awk -F: is another way.
```

```check
# why: /usr/local/bin/bash-users is missing or did not print the bash users in order
f=/usr/local/bin/bash-users
[ -x $f ] && [ "$($f)" = "$(awk -F: '$7 == "/bin/bash" { print $1 }' /etc/passwd)" ]
```

```solution
cat > /usr/local/bin/bash-users <<'X'
#!/bin/bash
while IFS=: read -r name _ _ _ _ _ shell; do
    if [ "$shell" = /bin/bash ]; then
        echo "$name"
    fi
done < /etc/passwd
X
chmod 755 /usr/local/bin/bash-users
```

## Count the files
Write `/usr/local/bin/count-files`: for each argument it prints `ARG: N`, where N is how many regular files are directly in that folder (not in folders inside it), or `ARG: not a folder` if it is not one. It exits with status 1 if any argument was not a folder, otherwise 0. Check it yourself: `count-files /etc /nowhere; echo $?`.

> Loop over every argument with `for d in "$@"; do ... done`. Put a
> command's output in a variable with `$( )`:
>
> ```
> n=$(find "$d" -maxdepth 1 -type f | wc -l)
> ```
>
> `-maxdepth 1` keeps find in the folder itself. Keep a variable for the
> result, set it to 1 when an argument is not a folder, and `exit "$rc"`
> after the loop, so one bad argument does not stop the others being
> counted.

```hint
`for d in "$@"` loops over the arguments; `[ -d "$d" ]` tests for a folder; `$(command)` puts output in a variable; find has a depth option.
```

```check
# why: /usr/local/bin/count-files gave the wrong lines or exit status for a test set of folders
f=/usr/local/bin/count-files
t=$(mktemp -d) && mkdir -p "$t/a/sub" "$t/b c" && touch "$t/a/1" "$t/a/2" "$t/a/sub/3" "$t/b c/x" &&
out=$($f "$t/a" "$t/b c" "$t/none"); rc=$?
want=$(printf '%s: 2\n%s: 1\n%s: not a folder' "$t/a" "$t/b c" "$t/none")
out2=$($f "$t/a"); rc2=$?
find "$t" -mindepth 1 -delete; rmdir "$t"
[ -x $f ] && [ "$out" = "$want" ] && [ $rc -eq 1 ] && [ "$out2" = "${want%%$'\n'*}" ] && [ $rc2 -eq 0 ]
```

```solution
cat > /usr/local/bin/count-files <<'X'
#!/bin/bash
rc=0
for d in "$@"; do
    if [ -d "$d" ]; then
        n=$(find "$d" -maxdepth 1 -type f | wc -l)
        echo "$d: $n"
    else
        echo "$d: not a folder"
        rc=1
    fi
done
exit "$rc"
X
chmod 755 /usr/local/bin/count-files
```
