# XFlow Chrono

- install MSVC 2026+, just the build tools should work. Make sure you check C++: https://aka.ms/vs/stable/vs_BuildTools.exe
- if you get yelled at about filenames being too long, open an admin powershell and run: (from https://stackoverflow.com/a/68353105 and https://stackoverflow.com/a/22575737)
```
Start-Process -Verb RunAs "git" "config","--system","core.longpaths","true"
```

- `uv sync` and `uv build` should build the wheel. or at least *a* wheel. It'll be the .whl file in `dist/`. Haven't made sure it works yet.

## Release wheel

The wheel the turbine design kit installs is built by `release/build_wheel.sh` and published as a GitHub Release asset; see [`release/README.md`](release/README.md).
