# Patches on Chrono

The wheel (build 10) is Chrono 11.0.0-beta.3 (`148ca728a08ccc1216cc1c8cefc5c9518a4551ac`) with the eight patches of this folder, applied in
number order. The numbers are those of build 9, so they have gaps.

State on Chrono main `eda8503dd7df4b36c7d4fd31ffe4ca19270b9943` (2026-12-29). It was checked by applying the patches in number order and by
looking at which commits of main touch their files; no program was run on main for this table.

| No. | What it does | Needed on main | Applies on main | Off by default |
|---|---|---|---|---|
| 0001 | Python: usable tapered Timoshenko element classes, element matrices | yes | yes | no |
| 0002 | Python: the modal module | yes | yes | no |
| 0003 | Consistent mass matrix of the tapered Timoshenko beam | yes | yes | no |
| 0004 | A time step whose matrix cannot be factored stops with an error | yes | yes | no |
| 0008 | Static analyses report whether they converged (Chrono's own b9539ac2) | no, main has it | no | no |
| 0017 | Stiffness of ANCF cables and IGA beams by central differences | yes | IGA part only | no |
| 0018 | Tangent stiffness of mate links, second body turned (results change for joints with a free translation) | yes | yes | yes |
| 0019 | Exact tangent stiffness of Euler and tapered Timoshenko beams | yes | yes | yes |

"Off by default: yes" means that nothing changes until a switch is turned on: `SetUseTangentStiffness` of a link (0018),
`SetUseExactTangentStiffness` of a beam element (0019).

When Chrono moves, run `git apply --check` for each patch in number order on a clean copy of its new head, applying each one that passes
before checking the next, read what Chrono changed in the files of every patch that fails or whose files moved, and update this table and the
last lines of each patch header.

## Not in the wheel

`not_in_wheel/` keeps eleven patches that build 9 had and build 10 leaves out. The build does not read that folder. Build 9 stays published with
all nineteen. They apply on beta.3 in number order together with the eight; alone they were not tried.

| No. | What it does | Needed on main | Applies on main | Off by default |
|---|---|---|---|---|
| 0005 | Shear centre measured from the node line | yes | yes | no |
| 0006 | Rotary inertia in section axes | yes | yes | no |
| 0007 | Loads on beam elements | yes | yes | no |
| 0009 | Static analyses: stopping tests, missing callback, uninitialized acceleration | yes | yes | no |
| 0010 | Damping setters of Timoshenko sections | yes | yes | no |
| 0011 | Beam reference axes follow the Y direction given to BuildBeam | yes | yes | no |
| 0012 | Shear rotation of IGA beam sections | yes | yes | no |
| 0013 | Removal of redundant constraints loads the Jacobians first | yes | yes | no |
| 0014 | A matrix file that cannot be opened raises an error | yes | yes | no |
| 0015 | Python: custom load Jacobians, NumPy conversion | yes | yes | no |
| 0016 | Modal analysis of models with massless parts | yes | yes | no |
