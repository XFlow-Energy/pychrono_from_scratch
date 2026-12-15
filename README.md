# XFlow Chrono

- install MSVC 2026+, just the build tools should work. Make sure you check C++: https://aka.ms/vs/stable/vs_BuildTools.exe
- if you get yelled at about filenames being too long, open an admin powershell and run: (from https://stackoverflow.com/a/68353105 and https://stackoverflow.com/a/22575737)
```
Start-Process -Verb RunAs "git" "config","--system","core.longpaths","true"
```

- `uvx cibuildwheel` will build the correct wheel and leave it in `wheelhouse`. `uv sync` and `uv build` will build wheels but not good ones.
- you can build in the Visual Studio developer command prompt with `$env:CMAKE_GENERATOR = "Ninja"` for a slightly faster Ninja build, but you don't have to.
- i got close with this and never got it working. alas

## Release wheel

The wheel the turbine design kit installs is built by `release/build_wheel.sh` and published as a GitHub Release asset; see [`release/README.md`](release/README.md).
