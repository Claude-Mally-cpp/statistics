# Build and test

Run these workflows from the repository root. They use the configure, build, and
test presets in `CMakePresets.json`, so the same selections work in VS Code and
from a terminal.

## Choose an environment

Use a C++23 toolchain, CMake 3.25 or newer, and Ninja. Native MSVC builds also
require the Windows SDK. See [LLVM and platform setup](llvm-setup.md) for compiler
installation and tool selection.

| Environment | Debug preset | Release preset |
| --- | --- | --- |
| Linux / WSL, Clang | `linux-clang-debug` | `linux-clang-release` |
| Linux / WSL, GCC | `linux-gcc-debug` | `linux-gcc-release` |
| macOS, Apple Clang | `macos-appleclang-debug` | `macos-appleclang-release` |
| Windows, MSVC x64 | `msvc-x64-debug` | `msvc-x64-release` |
| Windows, Clang x64 | `windows-clang-x64-debug` | `windows-clang-x64-release` |

For each workflow, select the same preset name for configure, build, and test.
The build files and executables are under `out/build/<preset>`. Each platform and
configuration has its own directory.

## Open the project in VS Code

Install Microsoft's **CMake Tools** (`ms-vscode.cmake-tools`) extension. The
**C/C++** extension (`ms-vscode.cpptools`) provides C++ editing and debugging.

For Linux development through WSL, install Microsoft's **WSL** extension in
Windows VS Code. Open an Ubuntu terminal, navigate to the checkout, and run:

```bash
code .
```

Confirm the window's remote indicator shows the intended WSL distribution.
Install CMake Tools and C/C++ in that WSL environment when prompted. The build
tools must be available inside that distribution. See the
[VS Code WSL guide](https://code.visualstudio.com/docs/remote/wsl).

For native Windows development, open the checkout in a local VS Code window.
An x64 Visual Studio Developer PowerShell initializes the compiler, linker, and
SDK environment. Running `code .` there gives a newly started VS Code process
that environment. An already running VS Code process can retain its earlier
environment. CMake Tools also supports Visual C++ environment discovery.

### macOS over Remote SSH

1. Install Microsoft's **Remote - SSH** extension on the computer running
   VS Code. Run **Remote-SSH: Connect to Host…**, select the Mac, and open the
   repository folder on the Mac. Confirm the status bar shows the SSH host.
2. In **Extensions**, search for `@id:ms-vscode.cmake-tools` and choose
   `Install in SSH: <host>` if offered. Install **C/C++** on the host too
   if you want editing and debugging support. CMake and Ninja must be available
   on the Mac. See the [VS Code Remote SSH guide](https://code.visualstudio.com/docs/remote/ssh).
3. If the Command Palette has no CMake commands, check that CMake Tools is
   enabled in the `SSH: <host>` section of Extensions and that the open
   folder contains `CMakePresets.json`. Reload the window after enabling it
   if the commands are still missing.

### IntelliSense configuration

The repository's `CMake` C/C++ configuration uses CMake Tools as its provider.
It follows the selected CMake targets without forcing a Linux compiler path or
IntelliSense mode on Windows or macOS.

For `examples/import-std/example.cpp`, enable and build the optional module
example first; see [its toolchain requirements and commands](llvm-setup.md#optional-c23-standard-library-module-example).

For the optional `import std` example on Windows, select
`C/C++: Select a Configuration...` → `MSVC x64 Debug (compile commands)`.
This configuration reads `out/build/msvc-x64-debug/compile_commands.json`
directly and is specific to the `msvc-x64-debug` build. Enable
`STATISTICS_BUILD_STD_MODULE_EXAMPLE=ON` in that build, configure, and build the
example first; see the [module example instructions](llvm-setup.md#optional-c23-standard-library-module-example).
The database includes the generated module-map response file used by MSVC.
In the verified VS 2022 setup, this resolved the missing `std` module diagnostic
that remained with the CMake provider. No global error suppression is needed.

Choose `CMake` again when using other platforms or build directories; the MSVC
Debug database does not follow a switch to Release or another preset. If editor
errors remain, run `C/C++: Log Diagnostics` with the source file active and
compare its compiler, standard, and module arguments to the actual build.
A successful compiler build alone does not establish IntelliSense correctness.

## Configure, build, and test in VS Code

Open the Command Palette with **Ctrl+Shift+P** and follow this sequence. The
example selections below use Linux Clang Debug. For Windows MSVC Debug, select
`msvc-x64-debug` in all three preset commands. On macOS, select
`macos-appleclang-debug` in all three.

| Command | Selection or result |
| --- | --- |
| `CMake: Select Configure Preset` | `linux-clang-debug` |
| `CMake: Select Build Preset` | `linux-clang-debug` |
| `CMake: Select Test Preset` | `linux-clang-debug` |
| `CMake: Configure` | Generate build files and obtain dependencies on the first run |
| `CMake: Set Build Target` | Select `all` for the full project |
| `CMake: Build` | Compile the library consumers, including `statistics_test` |
| `CMake: Run Tests` | Run the configured CTest suite |

The CMake sidebar's Project Status view shows the active configure, build, and
test presets. CMake Tools normally detects `CMakePresets.json` automatically.
If needed, set `cmake.useCMakePresets` to `always` in VS Code settings.

After a successful build, open the **Testing** view (the beaker icon). The
repository uses `gtest_discover_tests` to expose its GoogleTests through CTest.
Run the whole suite or use the run button beside a test. Read failures in Test
Results. Use **CMake: Refresh Tests** if discovery needs refreshing.
If the beaker is missing, run **View: Open View…** and select **Testing**.
If the view is empty, check that the active test preset matches the build
preset and that the build included `statistics_test`. Run **CMake: Run Tests**
to check the full suite, or use the terminal commands below.

In the remote terminal, `git status --short --branch` shows the checked-out
branch. In Source Control, **1↑** indicates one outgoing commit relative to
the configured upstream.

After source edits, save, build, and run the relevant tests. After changing CMake
configuration, configure again before building. This repository sets
`cmake.configureOnEdit` to `false`. Repeat the sequence with the matching Release
presets to check that configuration. See
[CMake Tools preset integration](https://github.com/microsoft/vscode-cmake-tools/blob/main/docs/cmake-presets.md).

## Equivalent terminal commands

Linux / WSL with the configured Clang toolchain:

```bash
cmake --preset linux-clang-debug
cmake --build --preset linux-clang-debug
ctest --preset linux-clang-debug --output-on-failure
```

Native Windows in an initialized x64 developer shell:

```powershell
cmake --preset msvc-x64-debug
cmake --build --preset msvc-x64-debug
ctest --preset msvc-x64-debug --output-on-failure
```

Native macOS with Apple Clang. Install Xcode or the Xcode Command Line Tools
and make CMake 3.25 or newer and Ninja available on PATH. The presets use
`/usr/bin/clang` and `/usr/bin/clang++`.

```zsh
cmake --preset macos-appleclang-debug
cmake --build --preset macos-appleclang-debug
ctest --preset macos-appleclang-debug --output-on-failure
```

From the repository root in a macOS Remote SSH terminal, use
`./verify.sh quick` to check formatting. Use `./verify.sh full` to check
formatting, run the native Apple Clang Debug and Release builds and tests, and
run Doxygen and cppcheck when installed. Docker is optional and adds Linux
checks. Local cppcheck can use the macOS Debug build tree.

For local tooling with MacPorts LLVM 23, check the versioned commands:

```zsh
/opt/local/bin/clang-format-mp-23 --version
/opt/local/bin/clang-tidy-mp-23 --version
CLANG_FORMAT=/opt/local/bin/clang-format-mp-23 ./verify.sh quick
```

Use the same `CLANG_FORMAT` assignment with `./verify.sh full` if the MacPorts
formatter is available only under its versioned name. In the Remote SSH
window, the Clang-Format extension can also use this absolute path through
its `clang-format.executable` setting. CI pins clang-format 23.1.7. If your
MacPorts installation reports a different patch version, use CI's result for
any disputed formatting. See [LLVM and platform setup](llvm-setup.md).

To run analysis against the Apple Clang Debug compilation database and check
the Doxygen output locally:

```zsh
cmake --preset macos-appleclang-debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
/opt/local/bin/clang-tidy-mp-23 -p out/build/macos-appleclang-debug \
  statistics-cli/statistics-cli.cpp
./doxygen-docs.sh --verify-all
```

Doxygen generates `out/docs/doxygen/html/index.html` on the Mac. To browse it
on the Remote SSH client, copy the entire `html` directory to the client and
open `index.html` in its browser.

Use the corresponding names from the table for Release, GCC, or Windows Clang.
Configuration must complete successfully before building, and the test executable
must be built before running CTest. A successful test run reports zero failures.

## Run individual tests

List the tests registered for the active build:

```bash
ctest --preset linux-clang-debug -N
```

Then filter by a test name. The regular expression below selects one existing
test:

```bash
ctest --preset linux-clang-debug -R '^StatisticsTest.Summary_ForwardList$' --output-on-failure
```

For native Windows, use the same `-N` or `-R` arguments with `msvc-x64-debug`.

The `linux-clang-debug-cli` and `linux-clang-release-cli` build presets target
only the CLI. Use the regular build preset or the `statistics_test` target when
preparing to run the unit tests.

## Required CI before merging to main

The repository's **Protected Main** branch ruleset requires a pull request and
these GitHub Actions checks:

| Workflow | Required check names |
| --- | --- |
| Clang | `clang (debug)`, `clang (release)` |
| GCC | `gcc (debug)`, `gcc (release)` |
| MSVC | `msvc (Debug)`, `msvc (Release)` |
| macOS | `macOS Apple Clang (debug)`, `macOS Apple Clang (release)` |
| Formatting | `format-check` |
| Documentation validation | `docs-check` |

The PR branch must be up to date with main. Approvals are set to zero for solo
maintenance, and the bypass list is empty. Direct pushes, force pushes, and
deleting main are blocked. Documentation publication and deployment run after
merging and are not required PR checks.

Maintain these settings under **Settings → Rules → Rulesets → Protected Main**.
They live on GitHub; changing this documentation or a workflow alone does not
change enforcement. When renaming CI jobs, coordinate the exact check names and
GitHub Actions source in the ruleset. A check stuck at **Expected** can indicate
a stale name, a different source, or a workflow that never ran for the PR.

Use `gh pr checks <number> --required` to inspect a real PR's required results.
Merging should wait while they are pending or failed and become available after
they pass and the branch is current. Update the branch and rerun CI when main
advances. Do not bypass the rule to work around a configuration mismatch.

For a read-only view of the rules actually applied to main, run:

```bash
gh api repos/Claude-Mally-cpp/statistics/rules/branches/main
```

## Related workflows

- [LLVM and platform setup](llvm-setup.md) includes the optional `import std`
  example, which has additional CMake requirements.
- The [README](../README.md) documents Docker builds, sanitizers, coverage, and
  repository verification helpers.

When changing compilers or moving between host and container source paths,
configure a separate build directory so CMake discovers the intended toolchain
and source location.
