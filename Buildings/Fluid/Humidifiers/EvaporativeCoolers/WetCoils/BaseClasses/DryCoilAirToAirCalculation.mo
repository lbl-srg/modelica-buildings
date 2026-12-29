within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses;
block DryCoilAirToAirCalculation
  "Calculates outlet air temperatures of a dry air-to-air heat exchanger using the effectiveness-NTU relation"

  parameter Buildings.Fluid.Types.HeatExchangerConfiguration configuration
    "Heat exchanger configuration"
    annotation (Evaluate=true);
  parameter Boolean use_Q_flow_nominal=true
    "Set to true to specify Q_flow_nominal and temperatures, or to false to specify effectiveness"
    annotation (Evaluate=true, Dialog(group="Nominal thermal performance"));
  parameter Modelica.Units.SI.VolumeFlowRate VPri_flow_nominal(min=0)
    "Nominal primary air volume flow rate";
  parameter Modelica.Units.SI.VolumeFlowRate VSec_flow_nominal(min=0)
    "Nominal secondary air volume flow rate";
  parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal(fixed=use_Q_flow_nominal)
    "Nominal heat flow rate (positive from primary to secondary air)"
    annotation (Dialog(group="Nominal thermal performance",
      enable=use_Q_flow_nominal));
  parameter Modelica.Units.SI.Temperature T_a1_nominal(fixed=use_Q_flow_nominal)
    "Nominal primary inlet air temperature"
    annotation (Dialog(group="Nominal thermal performance",
      enable=use_Q_flow_nominal));
  parameter Modelica.Units.SI.Temperature T_a2_nominal(fixed=use_Q_flow_nominal)
    "Nominal secondary inlet air temperature"
    annotation (Dialog(group="Nominal thermal performance",
      enable=use_Q_flow_nominal));
  parameter Real eps_nominal(fixed=not use_Q_flow_nominal)
    "Nominal heat exchanger effectiveness"
    annotation (Dialog(group="Nominal thermal performance",
      enable=not use_Q_flow_nominal));
  final parameter Buildings.Fluid.Types.HeatExchangerFlowRegime flowRegime=
    if configuration ==
      Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowStream1MixedStream2Unmixed then
      (if abs(VPri_flow_nominal) < abs(VSec_flow_nominal) then
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowCMinMixedCMaxUnmixed
      else
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowCMinUnmixedCMaxMixed)
    elseif configuration ==
      Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowStream1UnmixedStream2Mixed then
      (if abs(VPri_flow_nominal) < abs(VSec_flow_nominal) then
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowCMinUnmixedCMaxMixed
      else
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowCMinMixedCMaxUnmixed)
    elseif configuration ==
      Buildings.Fluid.Types.HeatExchangerConfiguration.ParallelFlow then
      Buildings.Fluid.Types.HeatExchangerFlowRegime.ParallelFlow
    else
      if configuration ==
        Buildings.Fluid.Types.HeatExchangerConfiguration.CounterFlow then
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CounterFlow
      else
        Buildings.Fluid.Types.HeatExchangerFlowRegime.CrossFlowUnmixed
    "Nominal heat exchanger flow regime";
  final parameter Real NTU_nominal(min=0, unit="1", fixed=false)
    "Nominal number of transfer units";
  final parameter Modelica.Units.SI.ThermalConductance UA_nominal(
    min=0,
    fixed=false)
    "Nominal overall heat exchanger conductance";
  parameter Real nPri(min=1e-6, max=1, unit="1")=0.8
    "Primary air exponent for convective conductance"
    annotation (Dialog(tab="Heat transfer"));
  parameter Real nSec(min=1e-6, max=1, unit="1")=0.8
    "Secondary air exponent for convective conductance"
    annotation (Dialog(tab="Heat transfer"));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulPriIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Primary inlet air dry-bulb temperature"
    annotation (Placement(transformation(origin={-120,60},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,60}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulSecIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Secondary inlet air dry-bulb temperature"
    annotation (Placement(transformation(origin={-120,20},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,20}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VPri_flow(
    final unit="m3/s",
    final quantity="VolumeFlowRate")
    "Primary air volume flow rate"
    annotation (Placement(transformation(origin={-120,-20},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,-20}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VSec_flow(
    final unit="m3/s",
    final quantity="VolumeFlowRate")
    "Secondary air volume flow rate"
    annotation (Placement(transformation(origin={-120,-60},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,-60}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulPriOut(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Primary outlet air dry-bulb temperature"
    annotation (Placement(transformation(origin={120,60},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={120,60}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulSecOut(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Secondary outlet air dry-bulb temperature"
    annotation (Placement(transformation(origin={120,-60},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={120,-60}, extent={{-20,-20},{20,20}})));

  Real eff(min=0, max=1, unit="1")
    "Actual heat exchanger effectiveness";
  Modelica.Units.SI.ThermalConductance UA
    "Actual overall heat exchanger conductance";
  Modelica.Units.SI.HeatFlowRate Q_flow
    "Heat flow rate (positive from primary to secondary air)";
  Modelica.Units.SI.ThermalConductance CPri
    "Primary heat capacity flow rate";
  Modelica.Units.SI.ThermalConductance CSec
    "Secondary heat capacity flow rate";
  Modelica.Units.SI.ThermalConductance CMin
    "Minimum heat capacity flow rate";
  Modelica.Units.SI.ThermalConductance hAPri
    "Primary convective conductance";
  Modelica.Units.SI.ThermalConductance hASec
    "Secondary convective conductance";

protected
  constant Modelica.Units.SI.Density rhoAir=Buildings.Media.Air.dStp
    "Assumed air density";
  constant Modelica.Units.SI.SpecificHeatCapacity cpAir=Buildings.Utilities.Psychrometrics.Constants.cpAir
    "Dry-air specific heat capacity";
  parameter Real delta(unit="1")=1e-3
    "Small value used for regularization";
  parameter Modelica.Units.SI.ThermalConductance CPri_flow_nominal=
    rhoAir*abs(VPri_flow_nominal)*cpAir
    "Nominal primary heat capacity flow rate";
  parameter Modelica.Units.SI.ThermalConductance CSec_flow_nominal=
    rhoAir*abs(VSec_flow_nominal)*cpAir
    "Nominal secondary heat capacity flow rate";
  parameter Modelica.Units.SI.ThermalConductance CMin_flow_nominal=
    min(CPri_flow_nominal, CSec_flow_nominal)
    "Nominal minimum heat capacity flow rate";
  parameter Modelica.Units.SI.ThermalConductance CMax_flow_nominal=
    max(CPri_flow_nominal, CSec_flow_nominal)
    "Nominal maximum heat capacity flow rate";
  parameter Real Z_nominal(min=0, max=1, unit="1")=
    CMin_flow_nominal/CMax_flow_nominal
    "Nominal capacity flow ratio";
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
    "In " + getInstanceName() +
    ": ConstantTemperaturePhaseChange is not supported.");
  // Heat transferred from primary to secondary air at the nominal condition
  Q_flow_nominal = CPri_flow_nominal*(T_a1_nominal - T_b1_nominal);
  if use_Q_flow_nominal then
    Q_flow_nominal = -CSec_flow_nominal*(T_a2_nominal - T_b2_nominal);
    eps_nominal = abs(
      Q_flow_nominal/((T_a1_nominal - T_a2_nominal)*CMin_flow_nominal));
    assert(Q_flow_nominal/(T_a1_nominal - T_a2_nominal) >= 0,
      "In " + getInstanceName() +
      ": Q_flow_nominal has the wrong sign. Positive nominal heat transfer is " +
      "from primary to secondary air.",
      level=AssertionLevel.warning);
  else
    T_a1_nominal = Buildings.Media.Air.T_default;
    T_a2_nominal = Buildings.Media.Air.T_default;
    T_b1_nominal = Buildings.Media.Air.T_default;
    T_b2_nominal = Buildings.Media.Air.T_default;
  end if;
  assert(eps_nominal > 0 and eps_nominal < 1,
    "In " + getInstanceName() +
    ": eps_nominal must be strictly between zero and one.");
  // The test on eps_nominal avoids an error in ntu_epsilonZ for invalid input
  // arguments
  NTU_nominal =
    if (eps_nominal > 0 and eps_nominal < 1) then
      Buildings.Fluid.HeatExchangers.BaseClasses.ntu_epsilonZ(
        eps=eps_nominal,
        Z=Z_nominal,
        flowRegime=Integer(flowRegime))
    else 0;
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
  // Q_flow go smoothly to zero, and the outlet temperatures approach the inlet
  // temperatures.
  TDryBulPriOut = TDryBulPriIn - Q_flow/CPriNonZer;
  TDryBulSecOut = TDryBulSecIn + Q_flow/CSecNonZer;

  annotation (defaultComponentName="dryCoiAirToAirCal",
    preferredView="info",
    Documentation(info="<html>
<p>
Block that calculates the primary- and secondary-air outlet dry-bulb temperatures of
a dry air-to-air heat exchanger using the effectiveness-NTU method. The block
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation</a>
uses it if <code>wetMod=false</code>.
</p>
<h4>Nominal performance</h4>
<p>
The nominal performance can be specified in two ways:
</p>
<ul>
<li>
If <code>use_Q_flow_nominal=true</code>, specify the nominal heat flow rate
<code>Q_flow_nominal</code>, which is positive from primary to secondary air, and the
nominal inlet temperatures <code>T_a1_nominal</code> and <code>T_a2_nominal</code>.
The block then calculates the nominal effectiveness.
</li>
<li>
If <code>use_Q_flow_nominal=false</code>, specify the nominal effectiveness
<code>eps_nominal</code>.
</li>
</ul>
<p>
The nominal conductance <i>UA<sub>0</sub></i> follows from the nominal effectiveness,
the nominal volume flow rates and the heat exchanger configuration, as in
<a href=\"modelica://Buildings.Fluid.HeatExchangers.BaseClasses.PartialEffectivenessNTU\">
Buildings.Fluid.HeatExchangers.BaseClasses.PartialEffectivenessNTU</a>.
All configurations in
<a href=\"modelica://Buildings.Fluid.Types.HeatExchangerConfiguration\">
Buildings.Fluid.Types.HeatExchangerConfiguration</a>
are supported except <code>ConstantTemperaturePhaseChange</code>.
</p>
<h4>Off-design performance</h4>
<p>
The conductance varies with the air flow rates as
</p>
<p align=\"center\">
<i>UA = [1/(2 UA<sub>0</sub> f<sub>Pri</sub><sup>nPri</sup>) +
1/(2 UA<sub>0</sub> f<sub>Sec</sub><sup>nSec</sup>)]<sup>-1</sup>,</i>
</p>
<p>
where <i>f<sub>Pri</sub></i> and <i>f<sub>Sec</sub></i> are the ratios of actual to
nominal volume flow rate, and <code>nPri</code> and <code>nSec</code> are the
exponents for the convective heat transfer. The function
<a href=\"modelica://Buildings.Fluid.HeatExchangers.BaseClasses.epsilon_C\">
Buildings.Fluid.HeatExchangers.BaseClasses.epsilon_C</a>
calculates the effectiveness <i>&epsilon;</i>. The heat flow rate and the outlet
temperatures are
</p>
<p align=\"center\">
<i>Q&#775; = &epsilon; min(C<sub>Pri</sub>, C<sub>Sec</sub>) (T<sub>Pri,in</sub> -
T<sub>Sec,in</sub>)</i><br/>
<i>T<sub>Pri,out</sub> = T<sub>Pri,in</sub> - Q&#775;/C<sub>Pri</sub></i><br/>
<i>T<sub>Sec,out</sub> = T<sub>Sec,in</sub> + Q&#775;/C<sub>Sec</sub>,</i>
</p>
<p>
where <i>C<sub>Pri</sub></i> and <i>C<sub>Sec</sub></i> are the heat capacity flow
rates. <i>Q&#775;</i> is negative if the secondary inlet air is warmer than the
primary inlet air.
</p>
<h4>Assumptions and limitations</h4>
<ul>
<li>
The primary and secondary air-side conductances are equal at the nominal condition,
and the wall and fouling resistances are negligible. Hence, each nominal conductance
is <i>2 UA<sub>0</sub></i>. If the two sides differ substantially, for example in
surface area or fin geometry, calibrate the block or use a more detailed model.
</li>
<li>
The default exponents <code>nPri=nSec=0.8</code> are from Wetter (1999), who uses
this value for finned water-air coils. Adjust them if data for the actual coil are
available.
</li>
<li>
The air density and the specific heat capacity are constant, using the values for dry
air for the latter. Only sensible heat transfer is modeled, without condensation,
evaporation or leakage.
</li>
<li>
The flow regime is determined from the nominal flow rates and does not change during
the simulation. The direction of the air flow has no effect.
</li>
<li>
At negligible flow, the equations are regularized to avoid a division by zero. The
effectiveness approaches zero, and the outlet temperatures approach the inlet
temperatures.
</li>
</ul>
<h4>References</h4>
<p>
Wetter Michael,
<a href=\"http://www.osti.gov/energycitations/product.biblio.jsp?osti_id=7353\">
Simulation model finned water-air-coil without condensation</a>, LBNL-42355,
Lawrence Berkeley National Laboratory, Berkeley, CA, 1999.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang:<br/>
Regularized the capacity flow rates to avoid a division by zero at negligible flow
when using the CVode solver. Revised the documentation and added the source of the
default exponents.
</li>
<li>
December 21, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}}),
      graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(extent={{-150,160},{150,120}}, textString="%name", textColor={0,0,255}),
        Line(points={{-76,84},{-40,80},{0,60},{40,16}}, color={0,0,0},
          smooth=Smooth.Bezier),
        Line(points={{-80,90},{-80,10}}, color={0,0,0}),
        Line(points={{-80,10},{60,10}}, color={0,0,0}),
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
