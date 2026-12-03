# java-app

Minimal Java 21 + Maven project: prints a hello message and exports it to `hello.pdf`
using [Apache PDFBox](https://pdfbox.apache.org/).

## Install

Java and Maven are pinned in `mise.toml`:

```sh
mise install
```

## Run and check

```sh
mvn -q compile exec:java     # run
mvn spotless:check           # google-java-format check (mvn spotless:apply to fix)
```

The compiler runs with `-Xlint:all -Werror`, so warnings fail the build.

The first run prints a batch of PDFBox font warnings while it builds a cache of
your system fonts; later runs are quiet.
