within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses;
block DryCoilAirToAirCalculation
  "Calculates outlet air temperatures of a dry air-to-air heat exchanger using the effectiveness-NTU relation"

  parameter Buildings.Fluid.Types.HeatExchangerConfiguration configuration
    "Heat exchanger configuration" annotation(Evaluate=true);
  parameter Boolean use_Q_flow_nominal=true
    "Set to true to specify Q_flow_nominal and temperatures, or to false to specify effectiveness"
    annotation(Evaluate=true, Dialog(group="Nominal thermal performance"));
  parameter Modelica.Units.SI.VolumeFlowRate VPri_flow_nominal(min=0)
    "Nominal primary air volume flow rate";
  parameter Modelica.Units.SI.VolumeFlowRate VSec_flow_nominal(min=0)
    "Nominal secondary air volume flow rate";
  parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal(fixed=use_Q_flow_nominal)
    "Nominal heat flow rate (positive from primary to secondary air)"
    annotation(Dialog(group="Nominal thermal performance", enable=use_Q_flow_nominal));
  parameter Modelica.Units.SI.Temperature T_a1_nominal(fixed=use_Q_flow_nominal)
    "Nominal primary inlet air temperature"
    annotation(Dialog(group="Nominal thermal performance", enable=use_Q_flow_nominal));
  parameter Modelica.Units.SI.Temperature T_a2_nominal(fixed=use_Q_flow_nominal)
    "Nominal secondary inlet air temperature"
    annotation(Dialog(group="Nominal thermal performance", enable=use_Q_flow_nominal));
  parameter Real eps_nominal(fixed=not use_Q_flow_nominal)
    "Nominal heat exchanger effectiveness"
    annotation(Dialog(group="Nominal thermal performance", enable=not use_Q_flow_nominal));
  final parameter Buildings.Fluid.Types.HeatExchangerFlowRegime flowRegime=
    if configuration == Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowStream1MixedStream2Unmixed then
      (if abs(VPri_flow_nominal) < abs(VSec_flow_nominal) then
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowCMinMixedCMaxUnmixed else
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowCMinUnmixedCMaxMixed)
    elseif configuration == Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowStream1UnmixedStream2Mixed then
      (if abs(VPri_flow_nominal) < abs(VSec_flow_nominal) then
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowCMinUnmixedCMaxMixed else
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowCMinMixedCMaxUnmixed)
    elseif configuration == Buildings.Fluid.Types.HeatExchangerConfiguration.ParallelFlow then
      Buildings.Fluid.Types.HeatExchangerFlowRegime.ParallelFlow else
    if configuration == Buildings.Fluid.Types.HeatExchangerConfiguration.CounterFlow then
      Buildings.Fluid.Types.HeatExchangerFlowRegime.CounterFlow else
      Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowUnmixed
    "Nominal heat exchanger flow regime";
  final parameter Real NTU_nominal(min=0, unit="1", fixed=false)
    "Nominal number of transfer units";
  final parameter Modelica.Units.SI.ThermalConductance UA_nominal(min=0, fixed=false)
    "Nominal overall heat exchanger conductance";
  parameter Real nPri(min=1e-6, max=1, unit="1") = 0.8
    "Primary air exponent for convective conductance"
    annotation(Dialog(tab="Heat transfer"));
  parameter Real nSec(min=1e-6, max=1, unit="1") = 0.8
    "Secondary air exponent for convective conductance"
    annotation(Dialog(tab="Heat transfer"));
  Real eff(min=0, max=1, unit="1") "Actual heat exchanger effectiveness";
  Modelica.Units.SI.ThermalConductance UA "Actual overall heat exchanger conductance";
  Modelica.Units.SI.HeatFlowRate Q_flow
    "Heat transfer rate from the hotter to the colder air stream";
  Modelica.Units.SI.ThermalConductance CPri "Primary heat capacity flow rate";
  Modelica.Units.SI.ThermalConductance CSec "Secondary heat capacity flow rate";
  Modelica.Units.SI.ThermalConductance CMin "Minimum heat capacity flow rate";
  Modelica.Units.SI.ThermalConductance hAPri "Primary convective conductance";
  Modelica.Units.SI.ThermalConductance hASec "Secondary convective conductance";

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulPriIn(
    final unit="K", displayUnit="degC", final quantity="ThermodynamicTemperature")
    "Primary inlet air dry-bulb temperature"
    annotation(Placement(transformation(origin={-120,60},  extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,60},  extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulSecIn(
    final unit="K", displayUnit="degC", final quantity="ThermodynamicTemperature")
    "Secondary inlet air dry-bulb temperature"
    annotation(Placement(transformation(origin={-120,20}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,20}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VPri_flow(
    final unit="m3/s", final quantity="VolumeFlowRate")
    "Primary air volume flow rate"
    annotation(Placement(transformation(origin={-120,-20}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,-20}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VSec_flow(
    final unit="m3/s", final quantity="VolumeFlowRate")
    "Secondary air volume flow rate"
    annotation(Placement(transformation(origin={-120,-60},  extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,-60},  extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulPriOut(
    final unit="K", displayUnit="degC", final quantity="ThermodynamicTemperature")
    "Primary outlet air dry-bulb temperature"
    annotation(Placement(transformation(origin={120,60}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={120,60}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulSecOut(
    final unit="K", displayUnit="degC", final quantity="ThermodynamicTemperature")
    "Secondary outlet air dry-bulb temperature"
    annotation(Placement(transformation(origin={120,-60}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={120,-60}, extent={{-20,-20},{20,20}})));

protected
  constant Modelica.Units.SI.Density rhoAir=Buildings.Media.Air.dStp
    "Assumed air density";
  constant Modelica.Units.SI.SpecificHeatCapacity cpAir=
    Buildings.Utilities.Psychrometrics.Constants.cpAir "Dry-air specific heat capacity";
  parameter Real delta(unit="1")=1e-3 "Small value used for regularization";
  parameter Modelica.Units.SI.ThermalConductance CPri_flow_nominal=
    rhoAir*abs(VPri_flow_nominal)*cpAir "Nominal primary heat capacity flow rate";
  parameter Modelica.Units.SI.ThermalConductance CSec_flow_nominal=
    rhoAir*abs(VSec_flow_nominal)*cpAir "Nominal secondary heat capacity flow rate";
  parameter Modelica.Units.SI.ThermalConductance CMin_flow_nominal=
    min(CPri_flow_nominal, CSec_flow_nominal) "Nominal minimum heat capacity flow rate";
  parameter Modelica.Units.SI.ThermalConductance CMax_flow_nominal=
    max(CPri_flow_nominal, CSec_flow_nominal) "Nominal maximum heat capacity flow rate";
  parameter Real Z_nominal(min=0, max=1, unit="1")=
    CMin_flow_nominal/CMax_flow_nominal "Nominal capacity flow ratio";
  parameter Modelica.Units.SI.Temperature T_b1_nominal(fixed=false)
    "Nominal primary outlet air temperature";
  parameter Modelica.Units.SI.Temperature T_b2_nominal(fixed=false)
    "Nominal secondary outlet air temperature";
  Modelica.Units.SI.ThermalConductance CPriNonZer(min=Modelica.Constants.eps)=
    Buildings.Utilities.Math.Functions.smoothMax(
      x1=CPri,
      x2=delta*CPri_flow_nominal,
      deltaX=0.25*delta*CPri_flow_nominal)
    "Primary heat capacity flow rate, bounded away from zero";
  Modelica.Units.SI.ThermalConductance CSecNonZer(min=Modelica.Constants.eps)=
    Buildings.Utilities.Math.Functions.smoothMax(
      x1=CSec,
      x2=delta*CSec_flow_nominal,
      deltaX=0.25*delta*CSec_flow_nominal)
    "Secondary heat capacity flow rate, bounded away from zero";

initial equation
  assert(VPri_flow_nominal > Modelica.Constants.eps,
    "In " + getInstanceName() + ": VPri_flow_nominal must be positive.");
  assert(VSec_flow_nominal > Modelica.Constants.eps,
    "In " + getInstanceName() + ": VSec_flow_nominal must be positive.");
  assert(configuration <> Buildings.Fluid.Types.HeatExchangerConfiguration.ConstantTemperaturePhaseChange,
    "In " + getInstanceName() + ": ConstantTemperaturePhaseChange is not supported.");
  // Heat transferred from primary to secondary air at the nominal condition
  Q_flow_nominal = CPri_flow_nominal*(T_a1_nominal - T_b1_nominal);
  if use_Q_flow_nominal then
    Q_flow_nominal = -CSec_flow_nominal*(T_a2_nominal - T_b2_nominal);
    eps_nominal = abs(Q_flow_nominal/((T_a1_nominal - T_a2_nominal)*
      CMin_flow_nominal));
    assert(Q_flow_nominal/(T_a1_nominal - T_a2_nominal) >= 0,
      "In " + getInstanceName() + ": Q_flow_nominal has the wrong sign. " +
      "Positive nominal heat transfer is from primary to secondary air.",
      level=AssertionLevel.warning);
  else
    T_a1_nominal = Buildings.Media.Air.T_default;
    T_a2_nominal = Buildings.Media.Air.T_default;
    T_b1_nominal = Buildings.Media.Air.T_default;
    T_b2_nominal = Buildings.Media.Air.T_default;
  end if;
  assert(eps_nominal > 0 and eps_nominal < 1,
    "In " + getInstanceName() + ": eps_nominal must be strictly between zero and one.");
  // The test on eps_nominal avoids an error in ntu_epsilonZ for invalid input arguments
  NTU_nominal = if (eps_nominal > 0 and eps_nominal < 1) then
    Buildings.Fluid.HeatExchangers.BaseClasses.ntu_epsilonZ(
      eps=eps_nominal,
      Z=Z_nominal,
      flowRegime=Integer(flowRegime)) else 0;
  UA_nominal = NTU_nominal*CMin_flow_nominal;

equation
  CPri = rhoAir*abs(VPri_flow)*cpAir;
  CSec = rhoAir*abs(VSec_flow)*cpAir;
  CMin = min(CPri, CSec);
  hAPri = 2*UA_nominal*Buildings.Utilities.Math.Functions.regNonZeroPower(
    abs(VPri_flow)/VPri_flow_nominal, nPri, 0.1);
  hASec = 2*UA_nominal*Buildings.Utilities.Math.Functions.regNonZeroPower(
    abs(VSec_flow)/VSec_flow_nominal, nSec, 0.1);
  UA = 1/(1/hAPri + 1/hASec);
  eff = Buildings.Fluid.HeatExchangers.BaseClasses.epsilon_C(
    UA=UA,
    C1_flow=CPri,
    C2_flow=CSec,
    flowRegime=Integer(flowRegime),
    CMin_flow_nominal=CMin_flow_nominal,
    CMax_flow_nominal=CMax_flow_nominal,
    delta=delta);

  Q_flow = eff*CMin*(TDryBulPriIn - TDryBulSecIn);

  // The denominators are bounded away from zero. At negligible flow, eff and hence
  // Q_flow go smoothly to zero, and the outlet temperatures approach the inlet temperatures.
  TDryBulPriOut = TDryBulPriIn - Q_flow/CPriNonZer;
  TDryBulSecOut = TDryBulSecIn + Q_flow/CSecNonZer;

  annotation(defaultComponentName="dryCoiAirToAirCal", preferredView="info",
    Documentation(info="<html>
<p>
Block that calculates the primary- and secondary-air outlet dry-bulb temperatures of a
dry air-to-air heat exchanger using the effectiveness-NTU method.
</p>
<h4>Nominal performance</h4>
<p>
If <code>use_Q_flow_nominal=true</code>, the user specifies the nominal heat transfer rate
and the two nominal inlet temperatures. A positive <code>Q_flow_nominal</code>
denotes heat transfer from primary to secondary air. The nominal outlet temperatures,
the nominal effectiveness
</p>
<p align=\"center\" style=\"font-style:italic;\">
&epsilon;<sub>0</sub> = |Q&#775;<sub>0</sub>/[(T<sub>a1,0</sub> -
T<sub>a2,0</sub>) C<sub>min,0</sub>]|
</p>
<p>
and from it the nominal NTU and UA value are then computed during initialization,
following the approach of
<a href=\"modelica://Buildings.Fluid.HeatExchangers.BaseClasses.PartialEffectivenessNTU\">
Buildings.Fluid.HeatExchangers.BaseClasses.PartialEffectivenessNTU</a>, which declares
these parameters with <code>fixed=use_Q_flow_nominal</code>, <code>fixed=not use_Q_flow_nominal</code>
or <code>fixed=false</code> and solves them in the <code>initial equation</code> section.
This ensures that <code>eps_nominal</code> and <code>NTU_nominal</code> are always
consistent with the specified nominal heat transfer rate and temperatures.
</p>
<p>
If <code>use_Q_flow_nominal=false</code>, <code>eps_nominal</code> is specified directly.
In this case, <code>Q_flow_nominal</code> is set to zero and the nominal inlet and outlet
temperatures are set to <code>Buildings.Media.Air.T_default</code>.
The nominal NTU is calculated with
<a href=\"modelica://Buildings.Fluid.HeatExchangers.BaseClasses.ntu_epsilonZ\">
Buildings.Fluid.HeatExchangers.BaseClasses.ntu_epsilonZ</a>, and
<code>UA_nominal=NTU_nominal*CMin_flow_nominal</code>. The nominal and instantaneous
capacity flow rates are <i>C<sub>i</sub>=&rho;<sub>air</sub>|V&#775;<sub>i</sub>|
c<sub>p,air</sub></i>, using <code>Buildings.Media.Air.dStp</code> and dry-air specific heat
capacity. <code>Z_nominal=CMin_flow_nominal/CMax_flow_nominal</code>.
</p>
<p>
All configurations in
<a href=\"modelica://Buildings.Fluid.Types.HeatExchangerConfiguration\">
Buildings.Fluid.Types.HeatExchangerConfiguration</a> are supported except
<code>ConstantTemperaturePhaseChange</code>. Mixed/unmixed cross-flow regimes are selected
from the nominal capacity flow rates. Absolute flow rates are used, and the flow regime
does not change during a simulation. Both nominal volume flow rates and the nominal
performance must be physically consistent; assertions check these requirements.
</p>
<h4>Off-design conductance and heat transfer</h4>
<p>
Equal nominal primary and secondary air-side conductances are assumed. With negligible
wall and fouling resistances, <code>hAPri_nominal=hASec_nominal=2*UA_nominal</code>.
The actual conductances vary with the absolute volume flow ratios raised to the exposed
exponents <code>nPri</code> and <code>nSec</code>, both of which default to 0.8:
</p>
<p align=\"center\" style=\"font-style:italic;\">
UA = [1/(2 UA<sub>0</sub> f<sub>Pri</sub><sup>nPri</sup>) +
1/(2 UA<sub>0</sub> f<sub>Sec</sub><sup>nSec</sup>)]<sup>-1</sup>
</p>
<p>
The power laws are regularized below 10% of nominal flow. The equal-conductance assumption
is a modeling approximation, not a universal property of air-to-air heat exchangers.
For substantially different surface areas, fin geometries or thermal resistances, the
model should be calibrated or replaced by a more detailed component model. Constant air
properties, sensible heat transfer only, no condensation or evaporation, and no leakage
are assumed.
</p>
<p>
The instantaneous effectiveness is computed with
<a href=\"modelica://Buildings.Fluid.HeatExchangers.BaseClasses.epsilon_C\">
Buildings.Fluid.HeatExchangers.BaseClasses.epsilon_C</a>. Heat transfer and temperatures
are then calculated as
</p>
<p align=\"center\" style=\"font-style:italic;\">
Q&#775; = &epsilon; min(C<sub>Pri</sub>, C<sub>Sec</sub>)
(T<sub>hot,in</sub> - T<sub>cold,in</sub>)<br/>
T<sub>hot,out</sub> = T<sub>hot,in</sub> - Q&#775;/C<sub>hot</sub><br/>
T<sub>cold,out</sub> = T<sub>cold,in</sub> + Q&#775;/C<sub>cold</sub>
</p>
<p>
Either inlet stream can be hotter. At negligible flow the effectiveness is regularized
to zero and the outlet temperatures equal their respective inlet temperatures.
To avoid a division by zero, the capacity flow rates in the denominators of the outlet
temperature equations are bounded from below, using a once continuously differentiable
function, at <code>delta=0.1%</code> of their nominal values. This only affects the
results if a flow rate is below <i>0.125%</i> of its nominal value, and it does not
trigger state events.
<code>eff</code>, <code>UA</code> and <code>Q_flow</code> are public diagnostic variables;
there is no effectiveness input connector.
</p>
</html>", revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang:<br/>
Replaced the <code>if-then-else</code> switch for negligible flow with regularized
capacity flow rates to avoid a division by zero when using the CVode solver.
</li>
<li>
December 21, 2026 by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"), Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={
      Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0},
        fillColor={255,255,255}, fillPattern=FillPattern.Solid),
      Text(extent={{-150,160},{150,120}}, textString="%name", textColor={0,0,255}),
      Line(points={{-76,84},{-40,80},{0,60},{40,16}},
        color={0,0,0}, smooth=Smooth.Bezier),
      Line(points={{-80,90},{-80,10}},    color={0,0,0}),
      Line(points={{-80,10},{60,10}},  color={0,0,0}),
  Rectangle(
    extent={{-44,-12},{-34,-92}},
    fillColor={95,95,95},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None),
  Rectangle(
    extent={{-24,-12},{-14,-92}},
    fillColor={95,95,95},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None),
  Rectangle(
    extent={{-14,-12},{-4,-92}},
    fillColor={0,127,0},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None,
    lineColor={0,0,0}),
  Rectangle(
    extent={{-34,-12},{-24,-92}},
    fillColor={0,127,0},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None,
    lineColor={0,0,0}),
  Rectangle(
    extent={{-4,-12},{6,-92}},
    fillColor={95,95,95},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None)}),
    Diagram(coordinateSystem(extent={{-100,-100},{100,100}})));
end DryCoilAirToAirCalculation;
