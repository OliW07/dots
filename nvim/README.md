# Neovim 0.12

Install plugins with `:Lazy`, tools with `:MasonToolsInstall` and parsers with
`:TSInstallCommon`. Search needs `rg`; the native sorter needs a C compiler
and CMake or Make. Use `sudoedit` for privileged files.

C/C++ needs `lldb-dap` for debugging and `cppcheck` for linting. Install Rust
tools through rustup. Python uses the active environment, project `.venv` or
`venv`, then Python on PATH.

## Everyday keys

- `Space` opens Which-key. `H/J/K/L` change windows; `gK` shows hover docs.
- `-` opens Oil. `Space ff` searches the current directory, `Space fF` the working directory.
- `Space r` runs or debugs Python and C/C++. `Space cc` configures CMake.
- `Space cf` formats. `Space q` lists buffer diagnostics, `Space xq` lists all diagnostics.
- `Space gd` opens Diffview. In `Space gl`, use `Space gD` on a commit.

## Work

`gf` opens Linear issues. Flutter's Dart takes priority when available.
SQLFluff formats ClickHouse SQL on save. `Space kq` runs the file through
`chq`; `:SqlSchemaSync` refreshes table and column completion. Sign in with
`clickhousectl cloud auth login` if needed.
