# tcc_cc

A small C compiler that can compile the
[Tiny C Compiler](https://en.wikipedia.org/wiki/Tiny_C_Compiler) 0.9.26, for x86_64 and aarch64
Linux. It is meant for bootstrapping: it is built from source with
[stage0-posix](https://github.com/oriansj/stage0-posix), without an existing C compiler or shell.

It started as a part of [MES-replacement](https://github.com/FransFaase/MES-replacement) by Frans
Faase, and is developed separately. That repository has the background, and replaces more of
[live-bootstrap](https://github.com/fosslinux/live-bootstrap).

There are two programs:

* `tcc_cc` compiles C to [Stack-C](Stack_C.md), a language for a stack machine. See
  [tcc_cc.md](tcc_cc.md).
* `stack_c` translates Stack-C to M1 assembly.

`src/stdlib.c` is the C library for programs compiled with `tcc_cc`.

## Build

With a shell, `curl` and `tar`:

```sh
ci/stage0.sh stage0
./build.sh stage0/stage0-posix-1.9.1 out
```

This creates `out/bin/tcc_cc` and `out/bin/stack_c`. The first command builds stage0-posix from its
release tarball, which includes M2-Planet 1.13.1.

Without a shell, run `build.kaem` with the `kaem` of stage0-posix. The variables it needs are
described in that file.

To compile a program, see `tests/run.sh`.

## Releases

Releases have a tarball that is created by `ci/dist.sh`. The `ungz` and `untar` of stage0-posix can
unpack it, and `build.kaem` is all it takes to build it.

## How it is checked

`tcc_cc` is first compiled by M2-Planet, and then by itself. Both have to translate `tcc_cc.c` to
the same output, of which the checksum is in `src/tcc_cc.<arch>.sl64.sha256`. A `tcc_cc` that is
built by GCC or Clang has to give the same output too (`tests/compilers.sh`).

`tests/run.sh` compares programs compiled by `tcc_cc` and the C compiler of the system. The CI also
uses `tcc_cc` to build tcc 0.9.26, musl and tcc 0.9.27.

After a change to `tcc_cc.c`, `stdlib.c` or `sys_syscall.h`, update both checksums:

```sh
cd src
cc -w -o /tmp/tcc_cc tcc_cc.c
for arch in amd64 aarch64; do
    /tmp/tcc_cc -a $arch -o /tmp/tcc_cc.sl64 stdlib.c tcc_cc.c
    (cd /tmp && sha256sum tcc_cc.sl64) > tcc_cc.$arch.sl64.sha256
done
```

## Changing tcc_cc.c

`tcc_cc.c` is limited to what M2-Planet 1.13.1 compiles correctly. Some C is accepted but
miscompiled:

* `&&` and `||` always evaluate both sides. Use nested `if`s when the right side dereferences a
  pointer or has side effects.
* `++` and `--` only work on local variables. Use `+= 1` elsewhere.
* Local arrays can't be passed to a function, and elements of a local or member `char` array are
  read as a wider type. Use `malloc`.
* `f(x)->member`, `&p->member` and a `char* v[10]` member give wrong results.
* `0xFFFFFFFF` is sign extended.
