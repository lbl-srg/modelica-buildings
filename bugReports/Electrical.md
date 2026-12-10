# Physics and Mathematics Bug Report for `Buildings.Electrical`

This report documents 116 physics, mathematics, dimensional, numerical, and documentation issues identified and corrected across 113 Modelica files in `Buildings.Electrical`. Independent verification was performed using a separate LLM model (`pro`) alongside OpenModelica MCP `checkModel` checks and OpenModelica CLI simulations of all 117 `Examples` and `Validation` models in `Buildings.Electrical`.

## 1. `Buildings.Electrical.AC.OnePhase.Conversion.ACACConverter`

- **File**: [ACACConverter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Conversion/ACACConverter.mo)
- **Summary**: Incorrect efficiency factor 1/(2 - eta), reactive power scaling, and zero-voltage singularity in ACACConverter
- **Issue**: The converter originally scaled both terminal current components by `spliceFunction(eta - 2, 1/(eta - 2), P_p[1], deltax=0.1)`, which yielded an active-power efficiency of `1/(2 - eta)` instead of `eta` and scaled reactive power by the active loss factor while the documentation claimed zero reactive power. In addition, a pure power-balance equation `P_n + P_p = LossPower` becomes singular when `terminal_n.v = {0, 0}` because both terminal powers vanish identically for all currents.
- **Fix**: Formulated the nonsingular phasor current relation `terminal_n.i + conversionFactor*terminal_p.i = ((1 - eta)*P_tr/(terminal_n.v*terminal_n.v + 1e-12))*terminal_n.v` with `P_tr = spliceFunction(P_p[1], P_n[1], P_p[1] - P_n[1], deltax=0.1)`, set `LossPower = P_n + P_p`, asserted `eta > 0`, and updated the documentation to state that reactive power is conserved without losses.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification, OpenModelica MCP model checking, and zero-voltage simulation testing.

## 2. `Buildings.Electrical.AC.OnePhase.Conversion.ACACTransformer`

- **File**: [ACACTransformer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Conversion/ACACTransformer.mo)
- **Summary**: Apparent-power efficiency calculation, reciprocal blending, and artificial division by zero at Zperc = 0 in ACACTransformer
- **Issue**: Transformer efficiency `eta` was computed from apparent power instead of active power, misclassifying reactive power drop in the leakage reactance as energy dissipation, and blended `eta` with `1/eta` via `smoothMin`. Furthermore, primary and secondary impedance magnitudes were computed via `IscHigh = IHigh/Zperc` and `Zp = VHigh/IscHigh`, causing an artificial division by zero when `Zperc = 0`.
- **Fix**: Computed smooth non-negative active powers `PIn` and `POut` from `P_n[1]` and `P_p[1]` with `eta = POut/(PIn + 1e-6)`, evaluated `Zp = Zperc*VHigh^2/VABase` and `Zs = Zperc*VLow^2/VABase` directly as protected parameters, and asserted valid non-zero nominal voltages and positive base apparent power.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 3. `Buildings.Electrical.AC.OnePhase.Conversion.ACACTransformerFull`

- **File**: [ACACTransformerFull.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Conversion/ACACTransformerFull.mo)
- **Summary**: Apparent-power efficiency, non-differentiable error assertion, and unguarded magnetization parameters in ACACTransformerFull
- **Issue**: Transformer efficiency `eta` was computed from apparent power instead of active power, misclassifying magnetizing and leakage reactive power as energy loss. In addition, the overload check used an unregularized square root at zero load with `AssertionLevel.error`, and `Rm` and `Lm` lacked positivity assertions when `magEffects` was enabled.
- **Fix**: Computed `eta` from active powers `PIn` and `POut` as `POut/(PIn + 1e-6)`, replaced the square-root overload check with `P_p[1]^2 + P_p[2]^2 <= (VABase*1.01)^2` at `AssertionLevel.warning`, and asserted `Rm > 0 and Lm > 0` when `magEffects` is `true`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 4. `Buildings.Electrical.AC.OnePhase.Conversion.ACDCConverter`

- **File**: [ACDCConverter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Conversion/ACDCConverter.mo)
- **Summary**: Mismatched phase power vector addition and zero-voltage Jacobian singularity in ACDCConverter
- **Issue**: Writing `P_n + P_p = {PLoss, 0}` mixed AC active and reactive powers with two-conductor DC components when `ground_DC` was `false`, and a pure power-balance equation becomes singular at `terminal_n.v = {0, 0}` where all power components vanish identically.
- **Fix**: Expressed `terminal_n.i` directly along `terminal_n.v` using `-conversionFactor*v_n*terminal_p.i[1]*spliceFunction(eta, 1/eta, P_p[1] - P_n[1], deltax=0.1)*terminal_n.v/(terminal_n.v*terminal_n.v + 1e-12)`, set `PLoss = P_n[1] + sum(P_p)`, and asserted `eta > 0`. This enforces `P_n[2] = 0` identically, achieves active-power efficiency `eta` in both directions, and maintains an identity Jacobian at zero voltage.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification, OpenModelica MCP model checking, and zero-voltage simulation testing.

## 5. `Buildings.Electrical.AC.OnePhase.Examples.GridDCLoad`

- **File**: [GridDCLoad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Examples/GridDCLoad.mo)
- **Summary**: Unrelated copy-pasted RL load description in GridDCLoad documentation
- **Issue**: The HTML documentation described a comparison of two inductive AC loads instead of the AC grid, AC/DC converter, and DC resistive load modeled in `GridDCLoad`.
- **Fix**: Replaced the HTML documentation with an accurate description of the AC grid, AC/DC converter, and DC resistive load circuit.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 6. `Buildings.Electrical.AC.OnePhase.Lines.Line`

- **File**: [Line.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Lines/Line.mo)
- **Summary**: Disconnected thermal port and ignored shunt capacitance parameters in OnePhase Line
- **Issue**: Modifiers `useHeatPort=true`, `M=M`, and `T_ref=T_ref` were placed only inside the `constrainedby` clause of `line`, leaving `line.useHeatPort` `false` and disconnecting `line.heatPort` from `cableTemp.port`. In addition, `line` was instantiated as `TwoPortRL` instead of `TwoPortRLC`, ignoring `use_C` and `C`.
- **Fix**: Changed `line` to `TwoPortRLC` with `C = if use_C then C else 0` and `V_nominal = V_nominal`, and passed `useHeatPort=true`, `M=M`, and `T_ref=T_ref` directly on `line`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 7. `Buildings.Electrical.AC.OnePhase.Lines.Network`

- **File**: [Network.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Lines/Network.mo)
- **Summary**: Dialog annotation disables modelMode when use_C is false in OnePhase Network
- **Issue**: Parameter `modelMode` set `enable=use_C` in its `Dialog` annotation, preventing selection of `modelMode` in network subclasses whose lines have inductive dynamics when `use_C` is `false`.
- **Fix**: Removed `enable=use_C` from the `Dialog` annotation of `modelMode`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica model checking.

## 8. `Buildings.Electrical.AC.OnePhase.Lines.TwoPortRLC`

- **File**: [TwoPortRLC.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Lines/TwoPortRLC.mo)
- **Summary**: Singular equation system at zero series impedance when C <= 0 in TwoPortRLC
- **Issue**: When `C <= 0`, the model enforced `Vc = (terminal_p.v + terminal_n.v)/2` instead of setting shunt capacitor current `Ic` to zero. When both `R_actual` and `omega*L` were zero, that voltage equation became linearly dependent on the two half-branch voltage equations while leaving `Ic` unconstrained.
- **Fix**: Replaced `Vc = (terminal_p.v + terminal_n.v)/2` with `Ic = zeros(2)` in the `C <= 0` branch.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 9. `Buildings.Electrical.AC.OnePhase.Loads.Capacitive`

- **File**: [Capacitive.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Loads/Capacitive.mo)
- **Summary**: Unnecessary 0/0 division in Y[1], unguarded dynamic pf bounds, and missing minus signs in Capacitive documentation
- **Issue**: In `FixedZ_dynamic` mode, `Y[1] = -(P_nominal/pf)*pf/V_nominal^2` divided and multiplied by `pf`, and `pf` was not guarded away from `0` and `1` where `Y[2]` divides by `0` or degenerates `q` to zero states against `initial equation der(q) = zeros(2)`. In addition, the HTML documentation omitted the minus signs in `S = -V*conj(i)` and in the current equations `i_1` and `i_2`, and referred to an inductive load.
- **Fix**: Simplified `Y[1]` to `-P_nominal/V_nominal^2`, asserted `0 < pf < 1` when `mode == FixedZ_dynamic`, and corrected the complex power and current sign conventions in the documentation.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 10. `Buildings.Electrical.AC.OnePhase.Loads.Inductive`

- **File**: [Inductive.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Loads/Inductive.mo)
- **Summary**: Artificial division by zero at pf = 0 in FixedZ_dynamic, unguarded dynamic bounds, and missing minus signs in Inductive documentation
- **Issue**: In `FixedZ_dynamic` mode, `Z[1]` and `Z[2]` divided by `(P_nominal/pf)`, creating an artificial `0/0` singularity at `pf = 0`, and omitted assertions requiring `abs(P_nominal) > 0` and `pf < 1` (since `pf = 1` sets `Z[2] = 0` and leaves `der(psi) = zeros(2)` overdetermined). The HTML documentation also omitted the minus signs in `S = -V*conj(i)` and in `i_1` and `i_2`.
- **Fix**: Reformulated `Z[1] = -(pf^2)*(V_nominal^2)/P_nominal` and `Z[2] = -pf*regRoot(1 - pf^2, delta=0.001)*(V_nominal^2)/P_nominal`, asserted `abs(P_nominal) > 0` and `pf < 1` in `FixedZ_dynamic` mode, and corrected the current sign conventions in the documentation.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 11. `Buildings.Electrical.AC.OnePhase.Loads.Resistive`

- **File**: [Resistive.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Loads/Resistive.mo)
- **Summary**: Missing minus signs and erroneous inductive power-factor text in Resistive documentation
- **Issue**: The HTML documentation omitted the leading minus signs in `S = -V*conj(i)` and in the nonlinear and linearized current equations `i_1` and `i_2`, and stated that the resistive load takes power factor `pf = cos(phi)` of an inductive load as input.
- **Fix**: Added the missing minus signs to all documented power and current equations and corrected the prose to describe a resistive load.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 12. `Buildings.Electrical.AC.OnePhase.Sensors.Probe`

- **File**: [Probe.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Sensors/Probe.mo)
- **Summary**: Missing Evaluate=true on perUnit and unguarded division by zero when V_nominal = 0 in Probe
- **Issue**: Output `V` has a parameter-dependent unit `if perUnit then "1" else "V"`, but `perUnit` lacked `annotation(Evaluate=true)`. In addition, `V_nominal(min=0)` allowed division by zero when `perUnit = true`.
- **Fix**: Added `annotation(Evaluate=true)` to `perUnit` and asserted `V_nominal > 0` when `perUnit` is `true`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 13. `Buildings.Electrical.AC.OnePhase.Sources.Generator`

- **File**: [Generator.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Sources/Generator.mo)
- **Summary**: Missing Watt unit on active power input P in Generator
- **Issue**: Input `Modelica.Blocks.Interfaces.RealInput P` lacked `unit="W"`, causing a unit mismatch in `0 = PhaseSystem.activePower(terminal.v, terminal.i) + P`.
- **Fix**: Added `unit="W"` to `P`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 14. `Buildings.Electrical.AC.OnePhase.Sources.PVSimple`

- **File**: [PVSimple.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Sources/PVSimple.mo)
- **Summary**: Missing minus sign in reactive power equation in PVSimple documentation
- **Issue**: The HTML documentation wrote `Q = P tan(acos(pf))`, whereas `PVSimple` instantiates `Loads.Capacitive` with `P > 0`, which computes `Q = -P tan(acos(pf))`.
- **Fix**: Updated the reactive power formula in `Documentation` to `Q = -P tan(acos(pf))`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 15. `Buildings.Electrical.AC.OnePhase.Sources.PVSimpleOriented`

- **File**: [PVSimpleOriented.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Sources/PVSimpleOriented.mo)
- **Summary**: Missing minus sign in reactive power equation in PVSimpleOriented documentation
- **Issue**: The HTML documentation wrote `Q = P tan(acos(pf))` instead of `Q = -P tan(acos(pf))`.
- **Fix**: Updated the reactive power formula in `Documentation` to `Q = -P tan(acos(pf))`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 16. `Buildings.Electrical.AC.OnePhase.Sources.WindTurbine`

- **File**: [WindTurbine.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Sources/WindTurbine.mo)
- **Summary**: Output port P omits DC/AC conversion efficiency eta_DCAC and tableOnFile = true extrapolates linearly in AC WindTurbine
- **Issue**: `WindTurbine` previously inherited `connect(gain.y, P)` from `PartialWindTurbine`, causing output `P` to omit `eta_DCAC`. In addition, `per` lacked `HoldLastPoint` extrapolation, cut-in/cut-out bounds `powTab` for `tableOnFile = true`, and empty-table guards.
- **Fix**: Extended `PartialWindTurbineBase` directly, connected `gain_DCAC.y` to `P`, set `extrapolation = HoldLastPoint` on `per`, added `powTab` to output zero power outside `[per.u_min, per.u_max]` when `tableOnFile` is `true`, guarded the initial table assertion with `if not tableOnFile`, and added numerical tolerance to the non-negativity check on `gain.y`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 17. `Buildings.Electrical.AC.OnePhase.Storage.Battery`

- **File**: [Battery.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/OnePhase/Storage/Battery.mo)
- **Summary**: Modifiers placed only in constrainedby disconnect AC terminal power and discharge gain uses 2 - eta_DCAC instead of 1/eta_DCAC in AC Battery
- **Issue**: Load modifiers `mode=VariableZ_P_input`, `V_nominal=V_nominal`, `linearized=linearized`, and `initMode=initMode` were placed only on the `constrainedby` clause of `bat` instead of on `bat` itself, leaving `bat` in default `FixedZ_steady_state` mode with zero AC terminal power exchange (`0 W`) in `OnePhase.Storage.Battery`. Furthermore, during discharge (`P < 0`), `acdc_con_dis` used gain `2 - eta_DCAC` instead of `1/eta_DCAC`, violating energy conservation, and `eta_DCAC`, `etaDis`, `EMax`, and `V_nominal` lacked positive lower bounds.
- **Fix**: Passed `initMode`, `mode=VariableZ_P_input`, `V_nominal`, and `linearized` directly on `bat` (with default `initMode = InitMode.linearized`), set `acdc_con_dis.k = 1/eta_DCAC`, added positive lower bounds on `eta_DCAC`, `etaDis`, `EMax`, and `V_nominal`, added `unit="1"` on `SOC`, and documented that reactive power exchange is zero.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification, OpenModelica MCP model checking, and simulation of `AcBattery` verifying exact `-1500 W` / `+1500 W` AC grid power exchange.

## 18. `Buildings.Electrical.AC.ThreePhasesBalanced.Lines.Examples.ACSimpleGrid`

- **File**: [ACSimpleGrid.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Lines/Examples/ACSimpleGrid.mo)
- **Summary**: Unused P_nominal warning and documentation mismatch with StopTime in ACSimpleGrid
- **Issue**: Component `load` set `P_nominal=2500` in `VariableZ_P_input` mode, triggering an initialization warning, and the documentation stated that the load produces power at the end of the simulation even though `StopTime=1.0` ends while power consumption is `-750 W`.
- **Fix**: Removed the unused `P_nominal=2500` modifier and updated the documentation to match the `[0, 1.0]` simulation interval.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 19. `Buildings.Electrical.AC.ThreePhasesBalanced.Lines.Examples.ACSimpleGridMedium`

- **File**: [ACSimpleGridMedium.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Lines/Examples/ACSimpleGridMedium.mo)
- **Summary**: Unused P_nominal warning and documentation mismatch with StopTime in ACSimpleGridMedium
- **Issue**: Component `load` set `P_nominal=250000` in `VariableZ_P_input` mode, triggering an initialization warning, and the documentation stated that the load produces power at the end of the simulation despite `StopTime=1.0`.
- **Fix**: Removed the unused `P_nominal=250000` modifier and updated the documentation to match the `[0, 1.0]` simulation interval.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 20. `Buildings.Electrical.AC.ThreePhasesBalanced.Lines.Line`

- **File**: [Line.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Lines/Line.mo)
- **Summary**: Missing 1/sqrt(3) factor in automatic cable sizing and dropped modifiers in ThreePhasesBalanced Line
- **Issue**: `ThreePhasesBalanced.Lines.Line` inherited `selectCable_low(P_nominal, V_nominal)` from `OnePhase.Lines.Line`, overestimating per-conductor three-phase current by `sqrt(3)`, and its `redeclare TwoPortRLC line` clause passed `C` unconditionally while dropping `mode=modelMode`, `useHeatPort=true`, `M=M`, and `T_ref=T_ref`.
- **Fix**: Overrode `commercialCable` with `selectCable_low(P_nominal/sqrt(3), V_nominal)` and propagated `C = if use_C then C else 0`, `mode=modelMode`, `useHeatPort=true`, `M=M`, and `T_ref=T_ref` in `redeclare TwoPortRLC line`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 21. `Buildings.Electrical.AC.ThreePhasesBalanced.Lines.TwoPortRLC`

- **File**: [TwoPortRLC.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Lines/TwoPortRLC.mo)
- **Summary**: Missing 480 V start value on V_nominal in ThreePhasesBalanced TwoPortRLC
- **Issue**: Unlike all other `ThreePhasesBalanced` models, `TwoPortRLC` omitted `V_nominal(start=480)` and inherited `start=110` from `OnePhase.Lines.TwoPortRLC`.
- **Fix**: Added `V_nominal(start=480)` in the `extends` clause.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica model checking.

## 22. `Buildings.Electrical.AC.ThreePhasesBalanced.Loads.Impedance`

- **File**: [Impedance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Loads/Impedance.mo)
- **Summary**: Contradictory delta-connection power statement and inaccurate description string in ThreePhasesBalanced Impedance
- **Issue**: The documentation stated that switching `star` from `true` to `false` recomputes impedance so consumed power does not change, whereas dividing each branch impedance by `3` triples power consumption at a fixed line-to-line voltage. The model description string also labeled the class a resistive load.
- **Fix**: Updated the model description string and documentation to explain that `R`, `L`, and `C` represent individual branch parameters and that `star=false` uses the equivalent wye impedance `Z/3`, tripling consumed complex power at a given line-to-line voltage.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 23. `Buildings.Electrical.AC.ThreePhasesBalanced.Sensors.GeneralizedSensor`

- **File**: [GeneralizedSensor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Sensors/GeneralizedSensor.mo)
- **Summary**: Undocumented power-invariant dq scaling of voltage, current, and power in ThreePhasesBalanced GeneralizedSensor
- **Issue**: Under the power-invariant Park representation used in `ThreePhasesBalanced`, output `V` is the RMS line-to-line voltage and output `I` equals `sqrt(3)` times the RMS phase current, which was undocumented and could lead users to misinterpret `I` as single-conductor phase current.
- **Fix**: Updated the description of `S` and documented the exact three-phase scaling of `V`, `I`, and `S`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 24. `Buildings.Electrical.AC.ThreePhasesBalanced.Sensors.Probe`

- **File**: [Probe.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Sensors/Probe.mo)
- **Summary**: Undocumented line-to-line RMS voltage convention in ThreePhasesBalanced Probe
- **Issue**: The documentation did not specify whether `V` measures line-to-line or line-to-neutral RMS voltage.
- **Fix**: Clarified in `Documentation` that `V` measures the RMS line-to-line voltage.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 25. `Buildings.Electrical.AC.ThreePhasesBalanced.Sources.PVSimpleOriented`

- **File**: [PVSimpleOriented.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Sources/PVSimpleOriented.mo)
- **Summary**: Dropped pf, eta_DCAC, and linearized bindings in PVSimpleOriented panel redeclaration
- **Issue**: Redeclaring `panel` as `ThreePhasesBalanced.Sources.PVSimple(V_nominal=V_nominal)` discarded the non-constraining modifiers `pf=pf`, `eta_DCAC=eta_DCAC`, and `linearized=linearized` from `OnePhase.Sources.PVSimpleOriented`.
- **Fix**: Propagated `pf=pf`, `eta_DCAC=eta_DCAC`, `V_nominal=V_nominal`, and `linearized=linearized` in the `redeclare` clause of `panel`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 26. `Buildings.Electrical.AC.ThreePhasesBalanced.Storage.Battery`

- **File**: [Battery.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesBalanced/Storage/Battery.mo)
- **Summary**: Explicit propagation of load modifiers in ThreePhasesBalanced Battery bat redeclaration
- **Issue**: Redeclaring `bat` as `ThreePhasesBalanced.Loads.Resistive` relied solely on `constrainedby` modifiers in `OnePhase.Storage.Battery`.
- **Fix**: Explicitly propagated `initMode=initMode`, `mode=Buildings.Electrical.Types.Load.VariableZ_P_input`, `V_nominal=V_nominal`, and `linearized=linearized` in `redeclare ... bat`.
- **Verification**: Confirmed by OpenModelica MCP model checking and `ThreePhasesBalanced.Storage.Examples.AcBattery` simulation.

## 27. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Conversion.ACACConverter`

- **File**: [ACACConverter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Conversion/ACACConverter.mo)
- **Summary**: Missing positive lower bounds on conversionFactor and eta and inaccurate reactive power documentation in ThreePhasesUnbalanced ACACConverter
- **Issue**: Parameters `conversionFactor` and `eta` lacked positive lower bounds, and the documentation inaccurately described `P_tr` and reactive power behavior across the underlying `OnePhase.Conversion.ACACConverter` phase models.
- **Fix**: Added `min=Modelica.Constants.eps` on `conversionFactor` and `eta`, and updated the documentation to state that `P_tr` is the active power entering from the sending side and that reactive power is conserved without losses across each phase converter.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 28. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Conversion.ACACTransformerFull`

- **File**: [ACACTransformerFull.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Conversion/ACACTransformerFull.mo)
- **Summary**: Full three-phase VABase passed to single-phase windings and zero initial phase angles on phases 2 and 3 in ACACTransformerFull
- **Issue**: The wye-wye three-phase transformer passed total three-phase `VABase` instead of `VABase/3` to each single-phase winding alongside `VHigh/sqrt(3)` and `VLow/sqrt(3)`, making per-phase base impedances three times too small. Initial voltage angles `phi_1` on phases 2 and 3 were also left at zero.
- **Fix**: Passed `VABase/3` to `conv1`, `conv2`, and `conv3`, and set `phi_1` to `0`, `-2*Modelica.Constants.pi/3`, and `2*Modelica.Constants.pi/3`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 29. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Conversion.ACACTransformerStepDownDY`

- **File**: [ACACTransformerStepDownDY.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Conversion/ACACTransformerStepDownDY.mo)
- **Summary**: Wrong Y-Delta label and misspelled parameter names in ACACTransformerStepDownDY documentation
- **Issue**: The documentation described the Delta-Y step-down transformer as having a Y-Delta connection and listed `Vhigh`, `Vlow`, and `VAbase` instead of `VHigh`, `VLow`, and `VABase`.
- **Fix**: Corrected the connection description to Delta-Y and updated the parameter names in `Documentation`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 30. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.Line`

- **File**: [Line.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/Line.mo)
- **Summary**: Missing 1/sqrt(3) factor in automatic cable sizing and ignored shunt capacitance use_C in ThreePhasesUnbalanced Line
- **Issue**: Automatic cable selection called `selectCable_low(P_nominal, V_nominal)`, overestimating per-conductor design current by `sqrt(3)`, and `use_C` and `C` from `PartialBaseLine` were ignored because `phase1`, `phase2`, and `phase3` instantiate `TwoPortRL`.
- **Fix**: Passed `P_nominal/sqrt(3)` to `selectCable_low` and added protected conditional pi-section half-capacitances `cap_n[3]` and `cap_p[3]` (`C/2` at each terminal when `use_C and C > 0`) while preserving the public `phase1..3` components.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 31. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.Line_N`

- **File**: [Line_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/Line_N.mo)
- **Summary**: Missing 1/sqrt(3) factor in automatic cable sizing and ignored shunt capacitance use_C in ThreePhasesUnbalanced Line_N
- **Issue**: Automatic cable selection called `selectCable_low(P_nominal, V_nominal)` without `1/sqrt(3)`, and `use_C` and `C` were ignored in the four-wire cable model.
- **Fix**: Passed `P_nominal/sqrt(3)` to `selectCable_low` and added protected conditional pi-section half-capacitances `cap_n[4]` and `cap_p[4]` (`C/2` at each terminal when `use_C and C > 0`) while preserving the public `phase1..3` and `neutral` components.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 32. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortMatrixRLC`

- **File**: [TwoPortMatrixRLC.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/TwoPortMatrixRLC.mo)
- **Summary**: Series impedance voltage drop uses port current instead of series branch current in TwoPortMatrixRLC
- **Issue**: The series impedance matrix `Z` multiplied the port currents `terminal_n.phase[1..3].i` instead of the series branch currents `Isr[1..3,:]`, routing shunt capacitive current at `terminal_n` through `Z` and violating Kirchhoff voltage law and port symmetry.
- **Fix**: Replaced `terminal_n.phase[1..3].i` with `Isr[1..3,:]` in the three series voltage drop equations.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 33. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortMatrixRLC_N`

- **File**: [TwoPortMatrixRLC_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/TwoPortMatrixRLC_N.mo)
- **Summary**: Series impedance voltage drop uses port current instead of series branch current in TwoPortMatrixRLC_N
- **Issue**: The four-wire series impedance matrix `Z` multiplied `terminal_n.phase[1..4].i` instead of `Isr[1..4,:]`, violating Kirchhoff voltage law and port symmetry.
- **Fix**: Replaced `terminal_n.phase[1..4].i` with `Isr[1..4,:]` in all four series voltage drop equations.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 34. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortRL`

- **File**: [TwoPortRL.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/TwoPortRL.mo)
- **Summary**: Elementary ConditionalHeatPort conflict and Kelvin/Celsius formula mismatch in TwoPortRL
- **Issue**: Extending elementary `ConditionalHeatPort` while connecting `phase1..3.heatPort` to `heatPort` overconstrained `heatPort.Q_flow` when `useHeatPort=true` and left `T` unpropagated when `useHeatPort=false`. The description of `M` also omitted `to_degC`.
- **Fix**: Replaced `extends ConditionalHeatPort` with composite-compatible declarations propagating `final T=T` to `phase1..3`, and updated the description string of `M`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 35. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortRLC`

- **File**: [TwoPortRLC.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/TwoPortRLC.mo)
- **Summary**: Elementary ConditionalHeatPort conflict and Kelvin/Celsius formula mismatch in TwoPortRLC
- **Issue**: Extending elementary `ConditionalHeatPort` conflicted with subcomponent `heatPort` connections when `useHeatPort=true` and failed to propagate `T` when `useHeatPort=false`, while `M`'s description omitted `to_degC`.
- **Fix**: Replaced `extends ConditionalHeatPort` with composite-compatible declarations propagating `final T=T` to `phase1..3`, and updated the description string of `M`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 36–37. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortRLC_N`

- **File**: [TwoPortRLC_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/TwoPortRLC_N.mo)
- **Summary**: Elementary ConditionalHeatPort conflict, unphysical negative-sum initial neutral capacitor voltage, and Kelvin/Celsius formula mismatch in TwoPortRLC_N
- **Issue**: Extending elementary `ConditionalHeatPort` conflicted with subcomponent `heatPort` connections and failed to propagate `T`. In addition, the neutral capacitor initialized `Vc_start = -Vc1_start - Vc2_start - Vc3_start`, imposing minus three times the zero-sequence voltage under unbalanced initial phase voltages, and `M`'s description omitted `to_degC`.
- **Fix**: Replaced `extends ConditionalHeatPort` with composite-compatible declarations propagating `final T=T` to all four conductors, set `Vc_start = {0, 0}` on `neutral`, and updated the description string of `M`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 38. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortRL_N`

- **File**: [TwoPortRL_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/TwoPortRL_N.mo)
- **Summary**: Elementary ConditionalHeatPort conflict and Kelvin/Celsius formula mismatch in TwoPortRL_N
- **Issue**: Extending elementary `ConditionalHeatPort` conflicted with subcomponent `heatPort` connections when `useHeatPort=true` and left `T` unpropagated when `useHeatPort=false`, while `M`'s description omitted `to_degC`.
- **Fix**: Replaced `extends ConditionalHeatPort` with composite-compatible declarations propagating `final T=T` to all four conductors, and updated the description string of `M`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 39. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortResistance`

- **File**: [TwoPortResistance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/TwoPortResistance.mo)
- **Summary**: Elementary ConditionalHeatPort conflict and Kelvin/Celsius formula mismatch in TwoPortResistance
- **Issue**: Extending elementary `ConditionalHeatPort` conflicted with subcomponent `heatPort` connections when `useHeatPort=true` and left `T` unpropagated when `useHeatPort=false`, while `M`'s description omitted `to_degC`.
- **Fix**: Replaced `extends ConditionalHeatPort` with composite-compatible declarations propagating `final T=T` to `phase1..3`, and updated the description string of `M`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 40. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortResistance_N`

- **File**: [TwoPortResistance_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Lines/TwoPortResistance_N.mo)
- **Summary**: Elementary ConditionalHeatPort conflict and Kelvin/Celsius formula mismatch in TwoPortResistance_N
- **Issue**: Extending elementary `ConditionalHeatPort` conflicted with subcomponent `heatPort` connections when `useHeatPort=true` and left `T` unpropagated when `useHeatPort=false`, while `M`'s description omitted `to_degC`.
- **Fix**: Replaced `extends ConditionalHeatPort` with composite-compatible declarations propagating `final T=T` to all four conductors, and updated the description string of `M`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 41–42. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Loads.BaseClasses.BaseLoadCtrl`

- **File**: [BaseLoadCtrl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Loads/BaseClasses/BaseLoadCtrl.mo)
- **Summary**: Wrong branch nominal voltage in delta connection and unconnected cmd1..3 inputs when voltageCtrl = true in FixedZ_steady_state
- **Issue**: `BaseLoadCtrl` passed `V_nominal/sqrt(3)` instead of `V_nominal` to `load1..3` and `vCTRL_1..3` when `loadConn == wye_to_delta`, causing a 3x power error in linearized/dynamic modes and false overvoltage tripping. Furthermore, when `voltageCtrl = true` in the default `mode == FixedZ_steady_state`, `cmd1..3.u2` and `cmd1..3.y` were left unconnected, failing compilation, and `mode` lacked `Evaluate=true`.
- **Fix**: Added `V_load_nominal` equal to `V_nominal` for delta and `V_nominal/sqrt(3)` for wye, added `Evaluate=true` on `mode`, routed `voltageCtrl = true` in `FixedZ_steady_state` through protected unit input `uniLoad` and `VariableZ_y_input` on `load1..3`, asserted `mode <> FixedZ_dynamic` when `voltageCtrl` is `true`, and clarified per-branch `P_nominal` and line-to-line `V_nominal` descriptions.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 43. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sensors.BaseClasses.GeneralizedProbe`

- **File**: [GeneralizedProbe.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sensors/BaseClasses/GeneralizedProbe.mo)
- **Summary**: Hardcoded dimensionless unit on V[3], missing Evaluate=true on perUnit, and unguarded V_nominal = 0 in GeneralizedProbe
- **Issue**: `GeneralizedProbe` hardcoded `unit="1"` on `V[3]` even when `perUnit = false` (where output is in Volts), omitted `Evaluate=true` on `perUnit`, and did not assert `V_nominal > 0` when `perUnit = true`.
- **Fix**: Set `each unit=if perUnit then "1" else "V"` on `V[3]`, added `annotation(Evaluate=true)` on `perUnit`, and asserted `not perUnit or V_nominal > 0`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 44. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sensors.ProbeDelta`

- **File**: [ProbeDelta.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sensors/ProbeDelta.mo)
- **Summary**: Documentation falsely states Wye grounded configuration in ProbeDelta
- **Issue**: Copy-pasted documentation stated that the probes are connected in the Wye (Y) grounded configuration instead of the Delta (D) configuration.
- **Fix**: Updated `Documentation` to state that `ProbeDelta` measures line-to-line voltages in the Delta (D) configuration.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 45. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sensors.ProbeWye_N`

- **File**: [ProbeWye_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sensors/ProbeWye_N.mo)
- **Summary**: Documentation falsely states Wye grounded configuration in ProbeWye_N
- **Issue**: Copy-pasted documentation stated that the probes are connected in the Wye (Y) grounded configuration, whereas `ProbeWye_N` measures phase-to-neutral voltages relative to `term.phase[4]`.
- **Fix**: Updated `Documentation` to state that voltages are measured between each phase conductor and the neutral wire.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 46. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.BaseClasses.BaseUnbalancedPV`

- **File**: [BaseUnbalancedPV.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/BaseClasses/BaseUnbalancedPV.mo)
- **Summary**: Overly strict eps summation tolerance and unguarded areaFraction on unplugged phases in BaseUnbalancedPV
- **Issue**: Checking `abs(sum(areaFraction) - 1) < Modelica.Constants.eps` rejected valid decimal partitions such as `{0.56, 0.34, 0.1}`, and non-zero `areaFraction` on an unplugged phase silently dropped PV area from both the network and output `P`.
- **Fix**: Relaxed the summation assertion tolerance to `1e-5` and asserted `areaFraction[i] == 0` whenever phase `i` is unplugged.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 47. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.BaseClasses.BaseUnbalancedWindTurbine`

- **File**: [BaseUnbalancedWindTurbine.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/BaseClasses/BaseUnbalancedWindTurbine.mo)
- **Summary**: Overly strict eps summation tolerance and unguarded scaleFraction on unplugged phases in BaseUnbalancedWindTurbine
- **Issue**: Checking `abs(sum(scaleFraction) - 1) < Modelica.Constants.eps` rejected valid decimal partitions, and non-zero `scaleFraction` on an unplugged phase silently dropped wind turbine capacity.
- **Fix**: Relaxed the summation assertion tolerance to `1e-5` and asserted `scaleFraction[i] == 0` whenever phase `i` is unplugged.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 48. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.BaseClasses.PartialSource_N`

- **File**: [PartialSource_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/BaseClasses/PartialSource_N.mo)
- **Summary**: Missing overdetermined-connector reference angle branch on neutral phase[4].theta in PartialSource_N
- **Issue**: `PartialSource_N` connected `ground.terminal` to `terminal.phase[4]` without bridging `terminal.phase[4].theta` to `terminal.phase[1].theta`. Because `Ground` provides no root for `theta`, four-wire circuits fed by `FixedVoltage_N` or `Grid_N` without a downstream `Connection3to4` adapter left `phase[4].theta` unassigned and failed compilation.
- **Fix**: Added `Connections.branch(terminal.phase[1].theta, terminal.phase[4].theta)` and `terminal.phase[1].theta = terminal.phase[4].theta`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation with `Grid_N`, `Line_N`, and `ProbeWye_N`.

## 49. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.BaseClasses.UnbalancedPV_N`

- **File**: [UnbalancedPV_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/BaseClasses/UnbalancedPV_N.mo)
- **Summary**: Documentation falsely claims neutral wire is grounded in UnbalancedPV_N
- **Issue**: The HTML documentation stated that the neutral cable is connected to ground, whereas `UnbalancedPV_N` connects each single-phase PV source between its phase conductor and the fourth neutral conductor without grounding `terminal.phase[4]`.
- **Fix**: Updated `Documentation` to accurately describe the phase-to-neutral connection.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 50. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.BaseClasses.UnbalancedWindTurbine_N`

- **File**: [UnbalancedWindTurbine_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/BaseClasses/UnbalancedWindTurbine_N.mo)
- **Summary**: Documentation falsely claims neutral wire is grounded in UnbalancedWindTurbine_N
- **Issue**: The HTML documentation stated that the neutral cable is connected to ground, whereas `UnbalancedWindTurbine_N` connects each single-phase wind turbine between its phase conductor and the fourth neutral conductor without grounding `terminal.phase[4]`.
- **Fix**: Updated `Documentation` to accurately describe the phase-to-neutral connection.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 51. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.FixedVoltage`

- **File**: [FixedVoltage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/FixedVoltage.mo)
- **Summary**: definiteReference propagated only to phase 1 instead of all three phases in FixedVoltage
- **Issue**: `FixedVoltage` set `definiteReference={definiteReference, false, false}` on `vPhase[3]`, leaving the independent `phase[2].theta` and `phase[3].theta` connection graphs without a definite root when `definiteReference = true`.
- **Fix**: Propagated `each definiteReference=definiteReference` and `each potentialReference=potentialReference` on `vPhase[3]`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 52. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.FixedVoltage_N`

- **File**: [FixedVoltage_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/FixedVoltage_N.mo)
- **Summary**: Negative-sequence phase rotation and incomplete definiteReference propagation in FixedVoltage_N
- **Issue**: `vPhase[3]` used `{phiSou, phiSou + angle120, phiSou + 2*angle120}`, producing a negative-sequence ACB source instead of positive-sequence ABC `{phiSou, phiSou - angle120, phiSou + angle120}`, and set `definiteReference` only on phase 1.
- **Fix**: Changed `phiSou` on `vPhase[3]` to `{phiSou, phiSou - angle120, phiSou + angle120}` and propagated `each definiteReference=definiteReference`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 53. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.Grid`

- **File**: [Grid.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/Grid.mo)
- **Summary**: Unregularized square root for phase apparent power in Grid
- **Issue**: Apparent power `P[i].apparent` used an unregularized `sqrt(...)` with singular derivative at zero power.
- **Fix**: Replaced `sqrt` with `Modelica.Fluid.Utilities.regRoot(..., delta = 0.01)` to match `OnePhase.Sources.Grid`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 54. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.Grid_N`

- **File**: [Grid_N.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Sources/Grid_N.mo)
- **Summary**: Unregularized square root for phase apparent power in Grid_N
- **Issue**: Apparent power `P[i].apparent` used an unregularized `sqrt(...)` with singular derivative at zero power.
- **Fix**: Replaced `sqrt` with `Modelica.Fluid.Utilities.regRoot(..., delta = 0.01)`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 55. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.BaseClasses.IEEE4`

- **File**: [IEEE4.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/BaseClasses/IEEE4.mo)
- **Summary**: Degree values assigned to radian Angle defaults, wrong Theta2_ref divisor on nodes 3 and 4, and documentation errors in IEEE4
- **Issue**: Default values of `Modelica.Units.SI.Angle` parameters `Theta2_ref`, `Theta3_ref`, and `Theta4_ref` were given in degrees without radian conversion, `err_Theta3_percent` and `err_Theta4_percent` divided by `Theta2_ref` instead of `Theta3_ref` and `Theta4_ref`, the documented percentage formula omitted the factor of `100`, and the variable table labeled nodes 3 and 4 as node 2.
- **Fix**: Converted default `Theta2_ref`, `Theta3_ref`, and `Theta4_ref` to radians, divided `err_Theta3_percent` and `err_Theta4_percent` by `Theta3_ref` and `Theta4_ref`, and corrected the percentage formula and node labels in `Documentation`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation of all 16 IEEE 4-node feeder validation models.

## 56–63. `Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.{UnbalancedStepDown,UnbalancedStepUp}.{DD,DY,YD,YY}`

- **Files**:
  - [DD.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/UnbalancedStepDown/DD.mo)
  - [DY.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/UnbalancedStepDown/DY.mo)
  - [YD.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/UnbalancedStepDown/YD.mo)
  - [YY.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/UnbalancedStepDown/YY.mo)
  - [DD.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/UnbalancedStepUp/DD.mo)
  - [DY.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/UnbalancedStepUp/DY.mo)
  - [YD.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/UnbalancedStepUp/YD.mo)
  - [YY.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/AC/ThreePhasesUnbalanced/Validation/IEEETests/Test4NodesFeeder/UnbalancedStepUp/YY.mo)
- **Summary**: Swapped phase powers P_1 and P_3 and wrong balanced label in UnbalancedStepDown and UnbalancedStepUp documentation
- **Issue**: All eight unbalanced IEEE 4-node test feeder models labeled the load as balanced and swapped `P_1 = 2375 kW` and `P_3 = 1275 kW` relative to the Modelica code and Kersting (2001) IEEE specification (`P_1 = 1275 kW`, `P_3 = 2375 kW`).
- **Fix**: Updated the documentation in all eight files to specify an unbalanced load with `P_1 = 1275 kW` and `P_3 = 2375 kW`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 64. `Buildings.Electrical.BaseClasses.WindTurbine.PartialWindTurbine`

- **File**: [PartialWindTurbine.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/BaseClasses/WindTurbine/PartialWindTurbine.mo)
- **Summary**: Linear table extrapolation failure when tableOnFile is true in PartialWindTurbine
- **Issue**: When `tableOnFile` is `true`, `CombiTable1Ds` ignores `table` and defaulted to linear extrapolation, producing negative power below cut-in and failing to cut out above `per.u_max`. In addition, empty `table` matrices (`fill(0, 0, 2)`) failed `cat(...)` and the initial assertion, and `gain.y >= 0` had zero numerical tolerance.
- **Fix**: Set `extrapolation = HoldLastPoint` on `per`, guarded empty `table` and the initial assertion when `tableOnFile` is `true`, added `powTab` to output zero outside `[per.u_min, per.u_max]` when `tableOnFile` is `true`, and relaxed the non-negativity check to `gain.y >= -1e-5`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 65. `Buildings.Electrical.BaseClasses.WindTurbine.PartialWindTurbineBase`

- **File**: [PartialWindTurbineBase.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/BaseClasses/WindTurbine/PartialWindTurbineBase.mo)
- **Summary**: Missing SI Height type on h, missing positive lower bound on hRef, and unguarded empty table indexing in PartialWindTurbineBase
- **Issue**: Parameter `h` lacked `Modelica.Units.SI.Height(min=0)`, `hRef` lacked `min=Modelica.Constants.eps`, and `vIn` and `vOut` indexed `table[1, 1]` and `table[size(table, 1), 1]` unconditionally even when `table` is empty with `tableOnFile = true`.
- **Fix**: Declared `h` as `Modelica.Units.SI.Height(min=0)`, added `min=Modelica.Constants.eps` on `hRef`, and guarded `vIn` and `vOut` when `size(table, 1) == 0`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 66. `Buildings.Electrical.DC.Conversion.DCDCConverter`

- **File**: [DCDCConverter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Conversion/DCDCConverter.mo)
- **Summary**: Wrong converter efficiency formula 1/(2 - eta) and unguarded zero nominal voltages in DCDCConverter
- **Issue**: Dividing by `(eta - 2)` yielded effective converter efficiency `1/(2 - eta)` instead of `eta`, switching on `i_n >= 0` gave negative loss power under negative DC voltage, and `VHigh = 0` or `VLow = 0` caused unguarded division by zero.
- **Fix**: Replaced the current relation with `i_p = -eta*i_n/conversionFactor` when `P_n >= P_p` and `i_n = -eta*conversionFactor*i_p` otherwise, asserted `abs(VHigh) > 0 and abs(VLow) > 0`, and updated parameter and grounding documentation.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 67. `Buildings.Electrical.DC.Conversion.Examples.DCDCConverter`

- **File**: [DCDCConverter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Conversion/Examples/DCDCConverter.mo)
- **Summary**: Ignored P_nominal assignment triggering initialization warning in Examples.DCDCConverter
- **Issue**: Component `conductor` set `P_nominal=10e3` in `VariableZ_P_input` mode, triggering an initialization warning.
- **Fix**: Removed the unused `P_nominal=10e3` modifier on `conductor`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 68. `Buildings.Electrical.DC.Lines.Examples.DCLines`

- **File**: [DCLines.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Lines/Examples/DCLines.mo)
- **Summary**: Missing Length unit on L and unpropagated cable length in line14 of DCLines
- **Issue**: Parameter `L` lacked `Modelica.Units.SI.Length`, and `line14` hardcoded `l=100` instead of `l=L` as stated in the documentation.
- **Fix**: Declared `L` as `Modelica.Units.SI.Length` and set `l=L` on `line14`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 69. `Buildings.Electrical.DC.Lines.Examples.RCModel`

- **File**: [RCModel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Lines/Examples/RCModel.mo)
- **Summary**: Wrong Thevenin resistance factor in RCModel documentation
- **Issue**: The shunt capacitor `C` sits between two half-line resistances `R/2` connected to an ideal voltage source and a short circuit, giving equivalent resistance `0.25 R` and time constant `0.25 R C = 2 s` for `R = 8 Ohm` and `C = 1 F`, whereas the documentation wrote `0.5 R`.
- **Fix**: Updated the documented equivalent resistance and time constant formulas to `0.25 R`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 70. `Buildings.Electrical.DC.Lines.Line`

- **File**: [Line.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Lines/Line.mo)
- **Summary**: Missing two-conductor loop factors 2*R and 0.5*C in DC.Lines.Line
- **Issue**: `PartialBaseLine` computes single-conductor resistance `R` and conductor-to-neutral capacitance `C`. For a two-wire DC circuit (positive and negative conductors in series around the loop), total series resistance is `2*R` and line-to-line shunt capacitance is `0.5*C`, whereas `Line` originally passed `R` and `C` unscaled to `lineRC`.
- **Fix**: Passed `final R=2*R` and `final C=0.5*C` to `lineRC` and documented both two-conductor factors.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 71–72. `Buildings.Electrical.DC.Lines.TwoPortRCLine`

- **File**: [TwoPortRCLine.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Lines/TwoPortRCLine.mo)
- **Summary**: Omitted capacitor return current on negative conductor and singular equation at R = 0 when capacitance is disabled in TwoPortRCLine
- **Issue**: When `C > 0 and use_C`, `terminal_p.i[2] + terminal_n.i[2] = 0` omitted the capacitor return current `C*der(Vc)` on the negative conductor, violating charge and energy conservation. When `not (C > 0 and use_C)` and `R = 0`, `Vc = 0.5*(...)` became linearly dependent on the two half-branch voltage equations while leaving `terminal_p.i[1] + terminal_n.i[1]` unconstrained.
- **Fix**: Replaced `terminal_p.i[2] + terminal_n.i[2] = 0` with `sum(terminal_p.i) + sum(terminal_n.i) = 0`, and replaced the `else` branch of the capacitor equation with `terminal_p.i[1] + terminal_n.i[1] = 0`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 73. `Buildings.Electrical.DC.Loads.Conductor`

- **File**: [Conductor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Loads/Conductor.mo)
- **Summary**: Negative-polarity sign inversion and discontinuities in linearized DC Conductor, non-passive homotopy simplified model, and documentation parentheses
- **Issue**: Under negative DC polarity (`v[1] - v[2] < 0`), `linearized = true` tested `absDV` while evaluating positive-polarity Taylor expansions, causing a passive load (`P < 0`) to inject `3*|P|` of power into the grid with jump discontinuities at `-8/9 V_nominal` and `-12/11 V_nominal`. In addition, the `homotopy` simplified equation had negative incremental conductance and wrong polarity sign for `v[1] - v[2] < 0`, and the documentation table omitted parentheses around `(0.8 V_nom)^2` and `(1.2 V_nom)^2`.
- **Fix**: Made the piecewise-linearized DC load odd-symmetric in `dV = terminal.v[1] - terminal.v[2]` with a continuous passive conductance region on `absDV <= 0.4*V_nominal` (identical for all `dV >= 0.4*V_nominal`), used passive conductance `(v[1] - v[2])*P/V_nominal^2` in `homotopy`, and fixed the parentheses in `Documentation`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and negative-polarity OpenModelica simulation.

## 74. `Buildings.Electrical.DC.Loads.Resistor`

- **File**: [Resistor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Loads/Resistor.mo)
- **Summary**: Wrong sign on P_nominal in DC.Loads.Resistor
- **Issue**: `Resistor` extends `Load`, where consumed power is negative, but bound `P_nominal` to `+V_nominal^2/max(R, sqrt(Modelica.Constants.small))`.
- **Fix**: Negated `P_nominal` to `-V_nominal^2/max(R, sqrt(Modelica.Constants.small))`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 75. `Buildings.Electrical.DC.Sensors.Examples.GeneralizedSensor`

- **File**: [GeneralizedSensor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Sensors/Examples/GeneralizedSensor.mo)
- **Summary**: Constant load configured with positive P_nominal = 120 (generating instead of consuming) in DC GeneralizedSensor example
- **Issue**: Component `loa "Constant load"` set `P_nominal = 120`, causing it to inject `120 W` into the voltage source instead of consuming `120 W`.
- **Fix**: Changed `P_nominal` on `loa` to `-120`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 76. `Buildings.Electrical.DC.Sensors.GeneralizedSensor`

- **File**: [GeneralizedSensor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Sensors/GeneralizedSensor.mo)
- **Summary**: Documentation refers to nonexistent complex power vector S in DC GeneralizedSensor
- **Issue**: The HTML documentation referred to two components of `S`, whereas `DC.Sensors.GeneralizedSensor` outputs scalar `P`, `V`, and `I`.
- **Fix**: Updated `Documentation` to describe scalar DC outputs `P`, `V`, and `I`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica model checking.

## 77. `Buildings.Electrical.DC.Sources.BaseClasses.WindCorrection`

- **File**: [WindCorrection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Sources/BaseClasses/WindCorrection.mo)
- **Summary**: Missing lower bounds on h and hRef in WindCorrection
- **Issue**: Parameters `h` and `hRef` lacked `min=0` and `min=Modelica.Constants.eps` bounds in `(h/hRef)^n`, allowing division by zero or negative-base fractional exponentiation.
- **Fix**: Added `min=0` on `h` and `min=Modelica.Constants.eps` on `hRef`, and fixed author spelling `Gasch (1991)`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 78. `Buildings.Electrical.DC.Sources.ConstantVoltage`

- **File**: [ConstantVoltage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Sources/ConstantVoltage.mo)
- **Summary**: Absolute potential instead of terminal voltage difference in ConstantVoltage
- **Issue**: `ConstantVoltage` connected `terminal.v[2]` to `n.v` but enforced `terminal.v[1] = V` instead of `terminal.v[1] - terminal.v[2] = V`, producing terminal voltage `V - n.v` whenever `n.v` was non-zero.
- **Fix**: Replaced `terminal.v[1] = V` with `terminal.v[1] - terminal.v[2] = V`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 79. `Buildings.Electrical.DC.Sources.VoltageSource`

- **File**: [VoltageSource.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Sources/VoltageSource.mo)
- **Summary**: Absolute potential instead of terminal voltage difference in DC VoltageSource
- **Issue**: `VoltageSource` connected `terminal.v[2]` to `n.v` but enforced `terminal.v[1] = V_in_internal` instead of `terminal.v[1] - terminal.v[2] = V_in_internal`.
- **Fix**: Replaced `terminal.v[1] = V_in_internal` with `terminal.v[1] - terminal.v[2] = V_in_internal`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 80. `Buildings.Electrical.DC.Storage.BaseClasses.Charge`

- **File**: [Charge.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Storage/BaseClasses/Charge.mo)
- **Summary**: Unguarded division by zero on etaDis and EMax, missing units on SOC and invEMax, and missing EMax division in Charge documentation
- **Issue**: `Charge` allowed `etaDis = 0` and `EMax = 0` while evaluating `1/etaDis` and `1/EMax`, omitted `unit="1"` on `SOC` and `unit="1/J"` on `invEMax`, and wrote `d SOC / dt = P_actual` without dividing by `EMax` in `Documentation`.
- **Fix**: Added `min=Modelica.Constants.eps` on `etaDis` and `EMax`, added units on `SOC` and `invEMax`, and updated the documented differential equation to `d SOC / dt = P_actual / E_max`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 81. `Buildings.Electrical.DC.Storage.Battery`

- **File**: [Battery.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/DC/Storage/Battery.mo)
- **Summary**: Unguarded zero etaDis, EMax, and V_nominal in DC Battery
- **Issue**: Parameters `etaDis`, `EMax`, and `V_nominal` permitted zero values that cause division by zero in `cha` and `bat`.
- **Fix**: Added `min=Modelica.Constants.eps` on `etaDis`, `EMax`, and `V_nominal`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 82. `Buildings.Electrical.Interfaces.CapacitiveLoad`

- **File**: [CapacitiveLoad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/CapacitiveLoad.mo)
- **Summary**: Singularities at zero and unity power factor and unchecked pf_in bounds in CapacitiveLoad
- **Issue**: Evaluating `Q = P*tan(-acos(pf_internal))` had an infinite derivative at `pf_internal = 1` and divided by zero at `pf_internal = 0`, and `pf_internal` lacked a runtime range assertion when `use_pf_in = true`.
- **Fix**: Regularized `Q` as `-P*Modelica.Fluid.Utilities.regRoot(1 - pf_reg^2, delta=1e-6)/pf_reg` with `pf_reg(unit="1") = smoothMax(pf_internal, 1e-5, 2.5e-6)` and asserted `pf_internal` within `[-1e-5, 1 + 1e-5]`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 83. `Buildings.Electrical.Interfaces.Impedance`

- **File**: [Impedance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/Impedance.mo)
- **Summary**: Public active power P permanently stuck at 0 W and unguarded division by zero at C = 0 when inductive = false in Impedance
- **Issue**: Extending `Load(final mode = FixedZ_steady_state, final P_nominal = 0)` forced public variable `P = 0` regardless of actual power dissipated in `R_internal`, and setting `inductive = false` with default `C = 0` caused an unasserted `-1/(omega*0)` division by zero.
- **Fix**: Set protected `prescribedPower = false` so `P = -PhaseSystem.activePower(v, i)` reports actual active power, asserted `inductive or C_internal > 0`, and updated `Dialog(enable=...)` conditions on variable `L` and `C` parameters.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 84. `Buildings.Electrical.Interfaces.InductiveLoad` (**Doubt**)

- **File**: [InductiveLoad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/InductiveLoad.mo)
- **Summary**: Singularity at zero power factor, reactive power bias at unity power factor, and unchecked pf_in bounds in InductiveLoad
- **Issue**: Evaluating `Q = P*tan(acos(smoothMin(pf_internal, 0.99999, 0.0000025)))` divided by zero at `pf_internal = 0` and produced spurious reactive power `Q = 0.004472*P` instead of `0` at unity power factor `pf = 1`. In addition, `pf_internal` lacked a runtime range assertion when `use_pf_in = true`.
- **Fix**: Computed `Q = P*Modelica.Fluid.Utilities.regRoot(1 - pf_reg^2, delta=1e-6)/pf_reg` with `pf_reg = smoothMax(pf_internal, 1e-5, 2.5e-6)` and asserted `pf_internal` within `[-1e-5, 1 + 1e-5]`.
- **Verification**: **Doubt**. The equation `Q = 0` at `pf = 1` is physically and mathematically exact, and was confirmed by independent `pro` model verification. However, the existing reference result for `Buildings.Electrical.AC.ThreePhasesBalanced.Loads.Examples.ParallelLoads` was generated with the `0.99999` clamp (`RL_pf.S[2] = -8.944 W` instead of `0 W`), so that reference result file will require updating.

## 85. `Buildings.Electrical.Interfaces.Load`

- **File**: [Load.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/Load.mo)
- **Summary**: Disabled V_nominal dialog in default InitMode.linearized, unguarded V_nominal = 0, and zero-tolerance lower assertion bound on y in Load
- **Issue**: `V_nominal` was disabled in GUI dialogs under default `initMode = InitMode.linearized` even though homotopy initialization divides by `V_nominal^2`, `V_nominal = 0` was unguarded, and `assert(y_internal >= 0 ...)` had zero lower tolerance, causing ODE solver undershoot from `VoltageControl` (`y_internal ~ -1e-8`) to abort simulation.
- **Fix**: Enabled `V_nominal` in `Dialog` when `initMode == InitMode.linearized`, asserted `V_nominal > 0` when required by prescribed-power loads, relaxed the runtime check on `y_internal` to `[-1e-5, 1 + 1e-5]` while clamping `load` to `[eps, 1]`, and added protected `prescribedPower` for `Impedance`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 86. `Buildings.Electrical.Interfaces.PartialBaseTwoPort`

- **File**: [PartialBaseTwoPort.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/PartialBaseTwoPort.mo)
- **Summary**: Swapped description strings on terminal_n and terminal_p in PartialBaseTwoPort
- **Issue**: `terminal_n` was described as `"Electric terminal side p"` and `terminal_p` as `"Electric terminal side n"`.
- **Fix**: Corrected the description strings of `terminal_n` and `terminal_p`.
- **Verification**: Confirmed by independent `pro` model verification.

## 87. `Buildings.Electrical.Interfaces.PartialConversion`

- **File**: [PartialConversion.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/PartialConversion.mo)
- **Summary**: Misleading positive/negative pin descriptions on two-port system variables in PartialConversion
- **Issue**: `v_p`, `v_n`, `i_p`, and `i_n` were described as voltage drops and currents across positive and negative pins instead of system voltages and currents at `terminal_p` and `terminal_n`.
- **Fix**: Updated the description strings to state system voltage and current at `terminal_p` and `terminal_n`.
- **Verification**: Confirmed by independent `pro` model verification.

## 88. `Buildings.Electrical.Interfaces.PartialPV`

- **File**: [PartialPV.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/PartialPV.mo)
- **Summary**: Zero-tolerance non-negativity assertion on solarPower crashes on small interpolation undershoots of G in PartialPV
- **Issue**: Smooth weather-data interpolation can produce tiny negative irradiance undershoots (`-1e-12 W/m2`) at dawn or dusk, triggering `assert(solarPower.y >= 0, ...)`.
- **Fix**: Evaluated `solarPower(y = A*fAct*eta*max(0, G))` and relaxed the assertion to `G >= -1e-3`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 89. `Buildings.Electrical.Interfaces.PartialPvBase`

- **File**: [PartialPvBase.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/PartialPvBase.mo)
- **Summary**: Missing non-negative lower bound on PV area A in PartialPvBase
- **Issue**: Parameter `Modelica.Units.SI.Area A` had no `min=0` bound.
- **Fix**: Added `min=0` to `A`.
- **Verification**: Confirmed by independent `pro` model verification.

## 90. `Buildings.Electrical.Interfaces.Source`

- **File**: [Source.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Interfaces/Source.mo)
- **Summary**: Phase angle phi suffers 2*pi branch-cut jumps on shifted phases and open-circuit bias in Source
- **Issue**: Computing `phi = PhaseSystem.phase(terminal.v) - PhaseSystem.phase(-terminal.i)` subtracted two independently wrapped `atan2` values, causing `+-2*pi` jumps on phases 2 and 3 of `Grid` and `Grid_N` and producing phase-dependent spurious `cosPhi` values (`-1` or `+-0.5`) at zero current due to `atan2(-0.0, -0.0)`.
- **Fix**: Computed `phi = PhaseSystem.phase(zeros(PhaseSystem.n) - S)` from delivered complex power so `phi` wraps cleanly into `(-pi, pi]` on all phases and evaluates to `0` (`cosPhi = 1`) at open circuit.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and three-phase OpenModelica simulation.

## 91. `Buildings.Electrical.PhaseSystems.PartialPhaseSystem`

- **File**: [PartialPhaseSystem.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/PhaseSystems/PartialPhaseSystem.mo)
- **Summary**: Unscaled machine-epsilon tolerance on growing reference angles in PartialPhaseSystem
- **Issue**: `ReferenceAngle.equalityConstraint` compared `abs(theta1[i] - theta2[i]) < Modelica.Constants.eps` without scaling by angle magnitude, failing on single-ULP rounding differences once `2*pi*f*time > 1 rad`.
- **Fix**: Scaled the equality tolerance with angle magnitude as `1e-10*(1 + max(abs(theta1[i]), abs(theta2[i])))`.
- **Verification**: Confirmed mathematically by independent `pro` model verification and OpenModelica simulation.

## 92. `Buildings.Electrical.PhaseSystems.ThreePhase_dq`

- **File**: [ThreePhase_dq.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/PhaseSystems/ThreePhase_dq.mo)
- **Summary**: Unimplemented partial functions rotate, product, and divide in ThreePhase_dq
- **Issue**: `ThreePhase_dq` left `rotate`, `product`, and `divide` from `PartialPhaseSystem` unimplemented as partial functions.
- **Fix**: Implemented `rotate`, `product`, and `divide` for the two-component `dq` complex representation.
- **Verification**: Confirmed mathematically by independent `pro` model verification and OpenModelica model checking.

## 93–94. `Buildings.Electrical.PhaseSystems.TwoConductor`

- **File**: [TwoConductor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/PhaseSystems/TwoConductor.mo)
- **Summary**: Inconsistent power vector in TwoConductor.phasePowers_vi and unassigned first element in TwoConductor.rotate
- **Issue**: `phasePowers_vi` returned element-wise `{v[1]*i[1], v[2]*i[2]}` instead of `{v*i, 0}`, misreporting conductor-2 active power as reactive power whenever `v[2] <> 0`, and `rotate` assigned only `y[n] := x[n]`, leaving `y[1]` unassigned (`0`).
- **Fix**: Set `p := {v*i, 0}` in `phasePowers_vi` and `y := x` in `rotate`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 95. `Buildings.Electrical.Transmission.BaseClasses.BaseCable`

- **File**: [BaseCable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/BaseClasses/BaseCable.mo)
- **Summary**: Missing non-negative bound on Amp and documentation errors in BaseCable
- **Issue**: Parameter `Amp` lacked `min=0.0` and was misspelled `"Ampacitance"`, and the HTML documentation stated four partial functions instead of three.
- **Fix**: Added `min=0.0` on `Amp` and corrected the description string and HTML documentation.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica model checking.

## 96. `Buildings.Electrical.Transmission.BaseClasses.PartialBaseLine`

- **File**: [PartialBaseLine.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/BaseClasses/PartialBaseLine.mo)
- **Summary**: Ignored use_C flag in capacitance calculation, modelMode dialog restriction, and missing Kelvin units on T in PartialBaseLine
- **Issue**: `PartialBaseLine` computed `C` unconditionally even when `use_C = false`, disabled `modelMode` in GUI dialogs when `use_C = false`, and omitted `unit="K"` on conditional cable temperature input `T` and `T_in`.
- **Fix**: Conditioned `C` on `use_C`, removed `enable=use_C` from `modelMode`, updated `M`'s description string, and added `(unit="K", displayUnit="degC")` on `T` and `T_in`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 97. `Buildings.Electrical.Transmission.BaseClasses.PartialLine`

- **File**: [PartialLine.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/BaseClasses/PartialLine.mo)
- **Summary**: Zero-voltage division by zero and negative DC polarity sign error in VoltageLosses and unguarded nominal_i_ in PartialLine
- **Issue**: `VoltageLosses` divided by `smoothMax(Vp, Vn, 1.0)`, which evaluates to zero at `Vp = Vn = 0` and fails under negative DC polarity, and `nominal_i_ = P_nominal/V_nominal` divided by zero when `V_nominal = 0` and lacked SI units.
- **Fix**: Bounded the denominator of `VoltageLosses` away from zero using `abs(Vp)` and `abs(Vn)` scaled by `max(V_nominal, 1.0)`, guarded `nominal_i_` with `if V_nominal > 0`, and assigned `Modelica.Units.SI.Current` and `Modelica.Units.SI.Voltage`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 98. `Buildings.Electrical.Transmission.BaseClasses.PartialTwoPortRLC`

- **File**: [PartialTwoPortRLC.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/BaseClasses/PartialTwoPortRLC.mo)
- **Summary**: Kelvin-to-Celsius mismatch for material constant M and unguarded denominator in PartialTwoPortRLC.R_actual
- **Issue**: `PartialTwoPortRLC` stores `M` in Kelvin (`507.65 K` for Cu, `501.25 K` for Al) but added `M` directly to Celsius temperatures `to_degC(T_heatPort)` and `to_degC(T_ref)`, reducing the temperature coefficient of resistance by ~52%, and lacked a positivity assertion on `to_degC(M) + to_degC(T_ref)`.
- **Fix**: Converted `M` via `Modelica.Units.Conversions.to_degC(M)` in `R_actual`, asserted `to_degC(M) + to_degC(T_ref) > 0`, and updated descriptions and documentation.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 99. `Buildings.Electrical.Transmission.BaseClasses.PartialTwoPortResistance`

- **File**: [PartialTwoPortResistance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/BaseClasses/PartialTwoPortResistance.mo)
- **Summary**: Kelvin-to-Celsius mismatch for material constant M and unguarded denominator in PartialTwoPortResistance.R_actual
- **Issue**: `PartialTwoPortResistance` added Kelvin `M` directly to Celsius temperatures in `R_actual` without `to_degC(M)` and without asserting a positive denominator.
- **Fix**: Converted `M` via `Modelica.Units.Conversions.to_degC(M)` in `R_actual`, asserted `to_degC(M) + to_degC(T_ref) > 0`, and updated descriptions and documentation.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 100. `Buildings.Electrical.Transmission.Functions.computeGMD`

- **File**: [computeGMD.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/Functions/computeGMD.mo)
- **Summary**: Missing positivity assertion on conductor distances in computeGMD
- **Issue**: Non-positive `d1`, `d2`, or `d3` caused zero GMD (subsequent `log(0)`) or fractional-power domain errors in `(d1*d2*d3)^(1/3)`.
- **Fix**: Added `assert(d1 > 0 and d2 > 0 and d3 > 0, ...)`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 101. `Buildings.Electrical.Transmission.Functions.computeGMR` (**Doubt**)

- **File**: [computeGMR.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/Functions/computeGMR.mo)
- **Summary**: Missing self-GMR factor Ds, dimensional error for multi-conductor cables, and missing d > 0 guard in computeGMR
- **Issue**: For `N = 2, 3, 4`, `computeGMR` omitted `Ds = 0.5*d*0.7788` and evaluated `sqrt(d)`, `(d^2)^(1/3)`, and `1.09*(d^3)^(1/4)` with fractional length dimensions `m^(1/2)`, `m^(2/3)`, and `m^(3/4)`, and lacked `assert(d > 0, ...)`.
- **Fix**: Asserted `d > 0`, introduced `Ds = 0.5*d*0.7788`, and computed `sqrt(Ds*d)` for `N = 2`, `(Ds*d^2)^(1/3)` for `N = 3`, and `(2^(1/8))*(Ds*d^3)^(1/4)` for `N = 4`, updating the documentation table.
- **Verification**: **Doubt**. Confirmed dimensionally and mathematically by independent `pro` model verification for touching subconductors with center-to-center spacing `d` while preserving the two-input interface `(d, N)`. Overhead bundled conductors with spacing larger than `d` would require an additional spacing input.

## 102. `Buildings.Electrical.Transmission.Functions.selectCable_low`

- **File**: [selectCable_low.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/Functions/selectCable_low.mo)
- **Summary**: Illegal parameter keyword inside function and cable undersizing for negative P_nominal in selectCable_low
- **Issue**: Declaring `parameter Real safety_factor = 1.2` inside a `function` violates Modelica Language Specification Section 12.2, and negative load power `P_nominal < 0` yielded `I_nominal < 0`, silently selecting the smallest cable regardless of load magnitude.
- **Fix**: Changed `safety_factor` to `constant Real` and used `abs(P_nominal)` in `I_nominal := safety_factor*abs(P_nominal)/V_nominal`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 103. `Buildings.Electrical.Transmission.Functions.selectCable_med`

- **File**: [selectCable_med.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/Functions/selectCable_med.mo)
- **Summary**: Illegal parameter keyword inside function and cable undersizing for negative P_nominal in selectCable_med
- **Issue**: Declaring `parameter Real safety_factor = 1.2` inside a `function` violates Modelica Language Specification Section 12.2, and `P_nominal < 0` silently selected the smallest cable `Al10`.
- **Fix**: Changed `safety_factor` to `constant Real` and used `abs(P_nominal)` in `I_nominal := safety_factor*abs(P_nominal)/V_nominal`.
- **Verification**: Confirmed by independent `pro` model verification and OpenModelica simulation.

## 104. `Buildings.Electrical.Transmission.Functions.selectVoltageLevel`

- **File**: [selectVoltageLevel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/Functions/selectVoltageLevel.mo)
- **Summary**: Contradictory boundary inequalities in selectVoltageLevel documentation
- **Issue**: The HTML documentation table listed strict upper inequalities (`< 1 kV`, `< 50 kV`) contradicting the implemented `<= 1000` and `<= 50000` branches and omitted the `V <= 0` fallback.
- **Fix**: Updated the voltage bounds in the HTML table to match the algorithm.
- **Verification**: Confirmed by independent `pro` model verification.

## 105. `Buildings.Electrical.Transmission.LowVoltageCables.Cu10`

- **File**: [Cu10.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/LowVoltageCables/Cu10.mo)
- **Summary**: Malformed scientific notation 1.810-003 in Cu10 documentation
- **Issue**: Documentation wrote `RCha = 1.810-003` instead of `1.81e-003`.
- **Fix**: Corrected `RCha` in `Documentation` to `1.81e-003`.
- **Verification**: Confirmed by independent `pro` model verification.

## 106. `Buildings.Electrical.Transmission.LowVoltageCables.Generic` (**Doubt**)

- **File**: [Generic.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/LowVoltageCables/Generic.mo)
- **Summary**: Reference temperature mismatch (298.15 K vs 293.15 K IEC 60228) and unguarded zero frequency in LowVoltageCables.Generic
- **Issue**: Low-voltage metric cables specify `RCha` at `20 degC` (`293.15 K`) per IEC 60228, whereas `LowVoltageCables.Generic` inherited `T_ref = 298.15` (`25 degC`) from `BaseCable`, causing a ~2% resistance error when `use_T = true`. In addition, `lineInductance` divided by `omega` without asserting `f > 0` and was mislabeled `"resistance"`.
- **Fix**: Set `T_ref = 293.15` in `extends BaseCable(T_ref=293.15)`, added `min=0` on `RCha` and `XCha`, asserted `f > 0` in `lineInductance`, and fixed `lineInductance`'s description string.
- **Verification**: **Doubt**. Confirmed by independent `pro` model verification for IEC 60228 low-voltage cables (`Cu*` and `PvcAl*`), with zero impact when `use_T = false`. Marked with doubt because `PvcAl*_ECM` records do not explicitly cite IEC 60228 reference temperature in their comments.

## 107. `Buildings.Electrical.Transmission.LowVoltageCables.package`

- **File**: [package.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/LowVoltageCables/package.mo)
- **Summary**: Broken `modelia://` scheme and wrong `Base.BaseCable` class path in LowVoltageCables package documentation
- **Issue**: Hyperlinks used `modelia://` instead of `modelica://` and referenced nonexistent `Transmission.Base.BaseCable` instead of `Transmission.BaseClasses.BaseCable`.
- **Fix**: Corrected both `modelica://` hyperlinks.
- **Verification**: Confirmed by independent `pro` model verification.

## 108–111. `Buildings.Electrical.Transmission.MediumVoltageCables.{Annealed_Al_30, Annealed_Al_500, Annealed_Al_1000, Annealed_Al_1500}`

- **Files**:
  - [Annealed_Al_30.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/MediumVoltageCables/Annealed_Al_30.mo)
  - [Annealed_Al_500.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/MediumVoltageCables/Annealed_Al_500.mo)
  - [Annealed_Al_1000.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/MediumVoltageCables/Annealed_Al_1000.mo)
  - [Annealed_Al_1500.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/MediumVoltageCables/Annealed_Al_1500.mo)
- **Summary**: Wrong wire gauge labels (AWG 2/0 instead of AWG 3/0, and AWG instead of kcmil) in MediumVoltageCables
- **Issue**: `Annealed_Al_30` stated `AWG 2/0` in HTML documentation despite modeling `AWG 3/0`, and `Annealed_Al_500`, `Annealed_Al_1000`, and `Annealed_Al_1500` labeled circular-mil sizes as `AWG` instead of `kcmil` in their record descriptions.
- **Fix**: Updated `AWG 2/0` to `AWG 3/0` in `Annealed_Al_30` and updated `AWG` to `kcmil` in `Annealed_Al_500`, `Annealed_Al_1000`, and `Annealed_Al_1500`.
- **Verification**: Confirmed by independent `pro` model verification.

## 112. `Buildings.Electrical.Transmission.MediumVoltageCables.Generic`

- **File**: [Generic.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/MediumVoltageCables/Generic.mo)
- **Summary**: AC skin-effect applied at f = 0, unguarded logarithmic singularities, and wrong R = symbol and GMD description in MediumVoltageCables.Generic
- **Issue**: `lineResistance` applied the 60 Hz AC skin-effect factor even at `f = 0`, `lineInductance` and `lineCapacitance` lacked assertions guarding `log(GMD/GMR)` and `1/log(GMD/r)`, `lineInductance` documentation wrote `R =` instead of `L =`, and `GMD` was described as `"Geometrical Mean Diameter"`.
- **Fix**: Gated `R_AC_correction` on `f > 0`, added `min=0` bounds and geometric assertions in `lineInductance` and `lineCapacitance`, and corrected the `L =` formula symbol, function description, and `GMD` description.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 113. `Buildings.Electrical.Transmission.MediumVoltageCables.package`

- **File**: [package.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Transmission/MediumVoltageCables/package.mo)
- **Summary**: Broken `modelia://` hyperlink in MediumVoltageCables package documentation
- **Issue**: Hyperlink used `modelia://` instead of `modelica://`.
- **Fix**: Corrected the `modelica://` hyperlink.
- **Verification**: Confirmed by independent `pro` model verification.

## 114. `Buildings.Electrical.UsersGuide`

- **File**: [UsersGuide.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/UsersGuide.mo)
- **Summary**: Nonexistent InitMode.zeroCurrent identifier and unclosed HTML tag in UsersGuide
- **Issue**: `UsersGuide` listed `Buildings.Electrical.Types.InitMode.zeroCurrent` instead of `zero_current` and contained an unclosed `</span` tag.
- **Fix**: Updated `zeroCurrent` to `zero_current` and closed `</span>`.
- **Verification**: Confirmed by independent `pro` model verification.

## 115. `Buildings.Electrical.Utilities.Controllers.StateMachineVoltCtrl`

- **File**: [StateMachineVoltCtrl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Utilities/Controllers/StateMachineVoltCtrl.mo)
- **Summary**: Failure to trip on initial overvoltage, permanent deadlock at tDelay <= 0, and missing SI units on V and tSwitch in StateMachineVoltCtrl
- **Issue**: Initializing `connected := true` unconditionally prevented tripping when `V` started above `V_nominal*(1 + vThresh)` and stayed there, `tDelay <= 0` caused permanent disconnection deadlock because `time >= tSwitch + tDelay` was already `true` on the disconnect event, and `V` and `tSwitch` lacked SI units.
- **Fix**: Initialized `connected := V <= V_nominal*(1 + vThresh)` and `tSwitch := time`, added `unit="V"` on `V` and `Modelica.Units.SI.Time` on `tSwitch`, added `min=Modelica.Constants.eps` on `V_nominal` and `tDelay`, and ordered parameters before inputs.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.

## 116. `Buildings.Electrical.Utilities.VoltageControl` and `Examples.TestVoltageCTRL`

- **Files**:
  - [VoltageControl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Utilities/VoltageControl.mo)
  - [TestVoltageCTRL.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Electrical/Utilities/Examples/TestVoltageCTRL.mo)
- **Summary**: Signed DC voltage measurement, missing positive lower bounds on V_nominal, tDelay, and T, and threshold typo in VoltageControl and TestVoltageCTRL
- **Issue**: `VoltageControl` passed signed `systemVoltage(terminal.v)` to `ctrl.V` (failing to detect negative-polarity DC overvoltages), lacked positive lower bounds on `V_nominal`, `tDelay`, and `T` (`T <= 0` causes singular or unstable switching dynamics), and `TestVoltageCTRL` documentation misstated `120*(1 + 0.1)` as `123 V` instead of `132 V`.
- **Fix**: Set `ctrl.V = abs(terminal.PhaseSystem.systemVoltage(terminal.v))`, added `min=Modelica.Constants.eps` on `V_nominal`, `tDelay`, and `T`, clarified overvoltage threshold behavior in `VoltageControl`, and corrected `123 V` to `132 V` in `TestVoltageCTRL`.
- **Verification**: Confirmed physically and mathematically by independent `pro` model verification and OpenModelica simulation.
