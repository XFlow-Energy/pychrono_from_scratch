import math, sys
import pychrono as chrono
import pychrono.fea as fea
import pychrono.modal as modal
V = chrono.ChVector3d

E, rho = 2.0e11, 7800.0
L, b, h = 3.0, 0.05, 0.05
A = b*h; I = b*h**3/12.0; G = 8.0e10
n_el = 30

sys_ = chrono.ChSystemSMC()
sys_.SetGravitationalAcceleration(V(0,0,0))
ma = modal.ChModalAssembly()
sys_.Add(ma)
mesh = fea.ChMesh(); mesh.SetAutomaticGravity(False)
ma.AddInternalMesh(mesh)

sec = fea.ChBeamSectionEulerAdvancedGeneric()
sec.SetAxialRigidity(E*A); sec.SetBendingRigidityY(E*I); sec.SetBendingRigidityZ(E*I)
sec.SetTorsionRigidityX(G*2*I); sec.SetMassPerUnitLength(rho*A); sec.SetInertiaJxxPerUnitLength(rho*2*I)
bld = fea.ChBuilderBeamEuler()
bld.BuildBeam(mesh, sec, n_el, V(0,0,0), V(L,0,0), V(0,1,0))
bld.GetLastBeamNodes().front().SetFixed(True)
sys_.Setup(); sys_.Update()

solver = modal.ChModalSolverUndampedKrylovSchur(8)
eigvects = chrono.ChMatrixDynamicd(); eigvals = chrono.ChVectorDynamicd(); freq = chrono.ChVectorDynamicd()
n = solver.Solve(ma, eigvects, eigvals, freq)
print("Solve returned:", n, "| n_freq:", freq.GetRows() if hasattr(freq,'GetRows') else '?')

fr = [freq.GetItem(i) for i in range(n)]
fr = sorted(float(x) for x in fr if float(x) > 1e-6)
print("frequencies (Hz):", [round(x,5) for x in fr[:8]])

f1c = (1.875104**2)/(2*math.pi)*math.sqrt(E*I/(rho*A*L**4))
f1 = fr[0]; rel = abs(f1-f1c)/f1c
print(f"\n  Chrono modal f1 : {f1:.6f} Hz")
print(f"  closed form  f1 : {f1c:.6f} Hz")
print(f"  relative error  : {rel:.4%}  (tol 1%)")
print("\n*** GATE PASS ***" if rel < 0.01 else "\n!!! GATE FAIL !!!")
sys.exit(0 if rel < 0.01 else 3)
