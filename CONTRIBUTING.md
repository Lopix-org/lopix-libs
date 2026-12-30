# Contributing to Lopix Libraries

Keep the library independent of applications and desktop policy. Document ownership, lifetimes and public API changes. Exercise new controls at more than one scale and add a focused test.

Use the compiler and prerequisites in the [build guide](README.md). Run
the relevant tests in a disposable environment. Keep your own X11 session,
session bus, files and hardware separate from integration tests.

```sh
make -j4 -f quick.mk quick
make check test
make -f source-package.mk package-metadata
```

Keep each change focused. Explain the behavior that changed, how to
reproduce it, which checks passed and what remains untested. For a UI
change, include a screenshot made with sample data.
