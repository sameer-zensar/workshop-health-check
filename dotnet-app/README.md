# dotnet-app

Minimal .NET 10 console app: prints a hello message and exports it to `hello.pdf`
using [PdfPig](https://github.com/UglyToad/PdfPig) (Apache-2.0).

## Install

The .NET SDK is pinned in `mise.toml`:

```sh
mise install
```

## Run and check

```sh
dotnet run                                  # run
dotnet format --verify-no-changes           # format + style check (dotnet format to fix)
```

The build uses the recommended .NET analyzers with warnings treated as errors.

Note: the NuGet package ID is `PdfPig`. `UglyToad.PdfPig` is only the code namespace;
a package with that ID also exists on NuGet but is not the official one.
