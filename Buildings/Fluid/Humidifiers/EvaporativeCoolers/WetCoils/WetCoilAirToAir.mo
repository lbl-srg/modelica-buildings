within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils;
partial model WetCoilAirToAir "Air-to-air wet coil"
  extends Buildings.Fluid.Interfaces.PartialFourPortParallel(
    redeclare final package Medium1 = Buildings.Media.Air,
    redeclare final package Medium2 = Buildings.Media.Air
    );

  /*
  redeclare final package Medium1 = Buildings.Media.Air
    "Primary air stream to be cooled";
  redeclare final package Medium2 = Buildings.Media.Air
    "Secondary air stream to which heat is rejected to outdoor air";
  */
  parameter Modelica.Units.SI.PressureDifference dp1_nominal
    "Pressure drop at nominal mass flow rate of medium being cooled";
  parameter Modelica.Units.SI.PressureDifference dp2_nominal
    "Pressure drop at nominal mass flow rate of medium rejected to outdoor air";
  parameter Modelica.Units.SI.MassFlowRate m1_flow_nominal
    "Cooled air nominal mass flow rate";
  parameter Modelica.Units.SI.MassFlowRate m2_flow_nominal
    "Rejected air nominal mass flow rate";
  parameter Buildings.Fluid.Types.HeatExchangerConfiguration configuration=
    Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed
    "Heat exchanger configuration in dry mode"
    annotation(Evaluate=true, Dialog(group="Dry coil"));
  parameter Boolean use_Q_flow_nominal=false
    "Set to true to specify Q_flow_nominal and temperatures, or to false to specify effectiveness"
    annotation(Evaluate=true, Dialog(group="Dry coil"));
  parameter Modelica.Units.SI.VolumeFlowRate VPri_flow_nominal=
    m1_flow_nominal/Buildings.Media.Air.dStp
    "Nominal primary air volume flow rate for the dry coil"
    annotation(Dialog(group="Dry coil"));
  parameter Modelica.Units.SI.VolumeFlowRate VSec_flow_nominal=
    m2_flow_nominal/Buildings.Media.Air.dStp
    "Nominal secondary air volume flow rate for the dry coil"
    annotation(Dialog(group="Dry coil"));
  parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal(fixed=use_Q_flow_nominal)
    "Nominal dry-coil heat flow rate (positive from primary to secondary air)"
    annotation(Dialog(group="Dry coil", enable=use_Q_flow_nominal));
  parameter Modelica.Units.SI.Temperature T_a1_nominal(fixed=use_Q_flow_nominal)
    "Nominal primary inlet air temperature for the dry coil"
    annotation(Dialog(group="Dry coil", enable=use_Q_flow_nominal));
  parameter Modelica.Units.SI.Temperature T_a2_nominal(fixed=use_Q_flow_nominal)
    "Nominal secondary inlet air temperature for the dry coil"
    annotation(Dialog(group="Dry coil", enable=use_Q_flow_nominal));
  parameter Real eps_nominal(
    min=0,
    max=1,
    unit="1",
    fixed=not use_Q_flow_nominal)=0.65
    "Nominal dry heat exchanger effectiveness"
    annotation(Dialog(group="Dry coil", enable=not use_Q_flow_nominal));
  parameter Real nPri(min=1e-6, max=1, unit="1")=0.8
    "Primary air exponent for dry-coil convective conductance"
    annotation(Dialog(tab="Heat transfer", group="Dry coil"));
  parameter Real nSec(min=1e-6, max=1, unit="1")=0.8
    "Secondary air exponent for dry-coil convective conductance"
    annotation(Dialog(tab="Heat transfer", group="Dry coil"));
  parameter Real maxEffWet(
    unit="1")=0.8
    "Maximum efficiency of heat exchanger coil in wet mode";
  parameter Real effRedCof(
    unit="1")=0.16
    "Effectiveness reduction coefficient for primary-to-secondary flow ratio";
  parameter Real phiSecOut(
    final unit="1",
    min=0,
    max=1)=1
    "Relative humidity of the secondary outlet air in wet mode";
  parameter Modelica.Units.SI.Temperature TWatSpray=293.15
    "Temperature of the liquid water sprayed onto the coil";
  parameter Modelica.Units.SI.MassFraction XPriIn=0.01
    "Primary inlet water mass fraction per kilogram of total moist air";
  parameter Modelica.Units.SI.Time tau=30
    "Time constant at nominal flow rate (if energyDynamics <> SteadyState)"
    annotation (Dialog(tab="Dynamics", group="Nominal condition"));

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput wetMod
    "Whether the system is operating in the wet mode"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));

protected
  parameter Medium1.ThermodynamicState staPri_default=Medium1.setState_pTX(
    T=Medium1.T_default, p=Medium1.p_default, X=Medium1.X_default)
    "Default state of medium";
  parameter Modelica.Units.SI.Density rhoPri_default=Medium1.density(staPri_default)
    "Density, used to compute fluid volume";
  parameter Medium1.ThermodynamicState staReject_default=Medium2.setState_pTX(
    T=Medium2.T_default, p=Medium2.p_default, X=Medium2.X_default)
    "Default state of medium";
  parameter Modelica.Units.SI.Density rhoReject_default=Medium1.density(staReject_default)
    "Density, used to compute fluid volume";
  Buildings.Fluid.Sensors.TemperatureTwoPort senTemDryPri(
    redeclare final package Medium = Medium1,
    final m_flow_nominal=m1_flow_nominal,
    final initType=Modelica.Blocks.Types.Init.InitialOutput,
    final T_start=298.15)
    "Primary fluid dry bulb temperature sensor"
    annotation (Placement(transformation(origin={-80,20}, extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Sensors.TemperatureWetBulbTwoPort senTemWetPri(
    redeclare final package Medium = Medium1,
    final m_flow_nominal=m1_flow_nominal,
    final initType=Modelica.Blocks.Types.Init.InitialOutput,
    final TWetBul_start=296.15)
    "Primary fluid wet bulb temperature sensor"
    annotation (Placement(transformation(origin={-50,20}, extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Sensors.VolumeFlowRate senVolFloPri(
    redeclare final package Medium=Medium1,
    final m_flow_nominal=m1_flow_nominal)
    "Primary fluid volume flow rate sensor"
    annotation (Placement(transformation(origin={-10,20}, extent={{-10,-10},{10,10}})));
  Buildings.Fluid.FixedResistances.PressureDrop resPri(
    redeclare final package Medium = Medium1,
    final dp_nominal=dp1_nominal,
    final m_flow_nominal=m1_flow_nominal)
    "Primary fluid pressure drop"
    annotation (Placement(transformation(origin={50,20}, extent={{-10,-10},{10,10}})));
  Buildings.Fluid.MixingVolumes.MixingVolume volPri(
    redeclare package Medium = Medium1,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    final m_flow_nominal=m1_flow_nominal,
    final V=m1_flow_nominal*tau/rhoPri_default,
    nPorts=2)
    "Mixing volume for primary fluid"
    annotation (Placement(transformation(origin={70,40}, extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation
    wetCoiAirToAirCal(
    final configuration=configuration,
    final use_Q_flow_nominal=use_Q_flow_nominal,
    final VPri_flow_nominal=VPri_flow_nominal,
    final VSec_flow_nominal=VSec_flow_nominal,
    final Q_flow_nominal(fixed=true)=Q_flow_nominal,
    final T_a1_nominal(fixed=true)=T_a1_nominal,
    final T_a2_nominal(fixed=true)=T_a2_nominal,
    final eps_nominal(fixed=true)=eps_nominal,
    final nPri=nPri,
    final nSec=nSec,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final phiSecOut=phiSecOut,
    final TWatSpray=TWatSpray,
    final XPriIn=XPriIn) "Air-to-air wet coil calculations"
    annotation (Placement(transformation(extent={{20,70},{40,90}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort senTemDrySec(
    redeclare final package Medium = Medium2,
    final m_flow_nominal=m2_flow_nominal,
    final initType=Modelica.Blocks.Types.Init.InitialOutput,
    final T_start=298.15)
    "Secondary air dry bulb temperature sensor"
    annotation (Placement(transformation(origin={-64,-60},extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Sensors.TemperatureWetBulbTwoPort senTemWetSec(
    redeclare final package Medium = Medium2,
    final m_flow_nominal=m2_flow_nominal,
    final initType=Modelica.Blocks.Types.Init.InitialOutput,
    final TWetBul_start=296.15)
    "Secondary air wet bulb temperature sensor"
    annotation (Placement(transformation(origin={-30,-60},extent={{-10,-10},{10,10}})));
  Buildings.Fluid.FixedResistances.PressureDrop resSec(
    redeclare package Medium = Medium2,
    final dp_nominal=dp2_nominal,
    final m_flow_nominal=m2_flow_nominal)
    "Secondary air pressure drop"
    annotation (Placement(transformation(origin={50,-60}, extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Sensors.VolumeFlowRate senVolFloSec(
    redeclare final package Medium = Medium2,
    final m_flow_nominal=m2_flow_nominal)
    "Secondary air volume flow rate sensor"
    annotation (Placement(transformation(origin={10,-60}, extent={{-10,-10},{10,10}})));
  Buildings.HeatTransfer.Sources.PrescribedTemperature preTem
    "Boundary condition enforcing calculated outlet air drybulb temperature"
    annotation (Placement(transformation(extent={{60,70},{80,90}})));

equation
  connect(wetMod, wetCoiAirToAirCal.wetMod) annotation (Line(points={{-120,0},{
          6,0},{6,85},{18.3333,85}}, color={255,0,255}));
  connect(senTemDryPri.port_b, senTemWetPri.port_a)
    annotation (Line(points={{-70,20},{-60,20}}, color={0,127,255}));
  connect(senTemWetPri.port_b, senVolFloPri.port_a)
    annotation (Line(points={{-40,20},{-20,20}}));
  connect(senVolFloPri.port_b, resPri.port_a)
    annotation (Line(points={{0,20},{40,20}}, color={0,127,255}));
  connect(port_a1, senTemDryPri.port_a)
    annotation (Line(points={{-100,60},{-94,60},{-94,20},{-90,20}},
      color={0,127,255}));
  connect(senTemDryPri.T, wetCoiAirToAirCal.TDryBulPriIn) annotation (Line(
        points={{-80,31},{-80,88.3333},{18.3333,88.3333}}, color={0,0,127}));
  connect(senTemDrySec.T, wetCoiAirToAirCal.TDryBulSecIn) annotation (Line(
        points={{-64,-49},{-64,81.6667},{18.3333,81.6667}}, color={0,0,127}));
  connect(senTemWetSec.T, wetCoiAirToAirCal.TWetBulSecIn) annotation (Line(
        points={{-30,-49},{-30,78.3333},{18.3333,78.3333}}, color={0,0,127}));
  connect(senVolFloPri.V_flow, wetCoiAirToAirCal.VPri_flow) annotation (Line(
        points={{-10,31},{-10,75},{18.3333,75}}, color={0,0,127}));
  connect(port_a2, senTemDrySec.port_a)
    annotation (Line(points={{-100,-60},{-74,-60}}, color={0,127,255}));
  connect(senTemDrySec.port_b, senTemWetSec.port_a)
    annotation (Line(points={{-54,-60},{-40,-60}}, color={0,127,255}));
  connect(senTemWetSec.port_b, senVolFloSec.port_a)
    annotation (Line(points={{-20,-60},{0,-60}},   color={0,127,255}));
  connect(senVolFloSec.port_b, resSec.port_a)
    annotation (Line(points={{20,-60},{40,-60}}, color={0,127,255}));
  connect(senVolFloSec.V_flow, wetCoiAirToAirCal.VSec_flow) annotation (Line(
        points={{10,-49},{10,71.6667},{18.3333,71.6667}}, color={0,0,127}));
  connect(wetCoiAirToAirCal.TDryBulPriOut, preTem.T)
    annotation (Line(points={{41.6667,80},{58,80}}, color={0,0,127}));
  connect(preTem.port, volPri.heatPort)
    annotation (Line(points={{80,80},{86,80},{86,60},{50,60},{50,40},{60,40}},
      color={191,0,0}));
  connect(resSec.port_b, port_b2)
    annotation (Line(points={{60,-60},{100,-60}}, color={0,127,255}));
  connect(resPri.port_b, volPri.ports[1])
    annotation (Line(points={{60,20},{69,20},{69,30}}, color={0,127,255}));
  connect(volPri.ports[2], port_b1)
    annotation (Line(points={{71,30},{72,30},{72,20},{92,20},{92,60},{100,60}},
      color={0,127,255}));



annotation (defaultComponentName = "indWetEva",
Documentation(info="<html>
<p>
Partial base model for an unfinned air-to-air wet-coil heat exchanger. The primary and
secondary air streams remain separate. In wet operation, water sprayed onto the
secondary side of the heat exchanger evaporates into the secondary air and cools
the primary air indirectly, without adding moisture to the primary air stream.
The parameter <code>phiSecOut</code> specifies the relative humidity of the
secondary outlet air in wet mode. It defaults to 1 (100%), but can be set below 1
when complete saturation is not an appropriate assumption. The secondary air is
typically vented after passing through the heat exchanger.
</p>
<p>
This partial model contains the air-side components and coil calculations, but no
water basin, recirculation loop, or make-up water control. It is intended to be
extended by models that provide the required water-system functionality. For
example,
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin</a>
adds a water basin and exposes the calculated secondary-air and water-flow
quantities as outputs.
</p>
<h4>Operating modes and coil calculations</h4>
<p>
The Boolean input <code>wetMod</code> selects the operating mode of the internal
calculation block. If <code>wetMod=true</code>, its empirical effectiveness correlation
uses <code>maxEffWet</code> (default 0.8) and <code>effRedCof</code> (default 0.16).
If <code>wetMod=false</code>, an instance of
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation</a>
uses the effectiveness-NTU method to calculate effectiveness and both outlet temperatures.
The empirical wet-mode parameters are not used in dry mode.
</p>
<p>
The dry coil defaults to unmixed cross flow and direct specification of
<code>eps_nominal=0.65</code>. Its nominal volume flow rates default to the nominal
air mass flow rates divided by <code>Buildings.Media.Air.dStp</code>. Alternatively,
set <code>use_Q_flow_nominal=true</code> and specify <code>Q_flow_nominal</code>,
<code>T_a1_nominal</code>, and <code>T_a2_nominal</code>. The configuration,
nominal flow rates, nominal performance, and convective-conductance exponents are
forwarded to the dry calculation block.
</p>
<p>
The internal calculation block <code>wetCoiAirToAirCal</code> determines the primary
outlet dry-bulb temperature, which is imposed on the primary air stream. It also
calculates the diagnostic secondary outlet dry-bulb temperature
<code>wetCoiAirToAirCal.TDryBulSecOut</code> and evaporated liquid-water mass flow rate
<code>wetCoiAirToAirCal.mEvaWat_flow</code>. These two quantities are internal to this
partial model rather than public outputs. An extending model can expose them and
use the evaporation rate to drive a water-system model.
</p>
<p>
The calculations use the measured air volume flow rates, inlet temperatures, the
primary inlet water mass-fraction parameter <code>XPriIn</code> (default 0.01),
and the energy and water balances in
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation</a>.
Both volume-to-mass flow conversions assume an air density of 1.2 kg/m<sup>3</sup>,
and the secondary psychrometric relations use a fixed pressure of 101325 Pa.
The parameter <code>TWatSpray</code>, with a default of 293.15 K, sets the liquid
spray-water enthalpy. The model does not calculate the total spray-water flow or
make-up water consumption.
</p>
<h4>Main components and media</h4>
<ul>
<li>
Dry-bulb and wet-bulb temperature sensors and a volume flow-rate sensor on each
air stream.
</li>
<li>
Pressure-drop elements with nominal pressure drops <code>dp1_nominal</code> and
<code>dp2_nominal</code> on the primary and secondary air streams, respectively.
</li>
<li>
The air-to-air wet-coil calculation block
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation</a>.
</li>
<li>
A prescribed-temperature source and a mixing volume that impose the calculated
dry-bulb temperature at the primary outlet.
</li>
</ul>
<p>
The medium on both air streams is fixed to
<a href=\"modelica://Buildings.Media.Air\">Buildings.Media.Air</a>.
The medium packages cannot be redeclared because the model uses air-specific
psychrometric relations, including the secondary-air wet-bulb temperature.
Liquid media such as water are therefore not supported on the air-side ports.
</p>
<p>
The model works correctly only when <code>port_a1</code> and
<code>port_a2</code> are the primary and secondary inlets, and
<code>port_b1</code> and <code>port_b2</code> are the corresponding outlets.
The calculated secondary outlet conditions are diagnostic: they are not imposed
on the secondary fluid stream and have not been validated against equipment data.
The secondary stream should therefore be vented to a sink without downstream
components that depend on its calculated outlet state.
</p>
</html>", revisions="<html>
<ul>
<li>
December 22, 2026 by Weiping Huang:<br/>
Replaced the dry-mode empirical effectiveness parameters with the nominal performance
parameters for <code>DryCoilAirToAirCalculation</code> and forwarded them to the
updated calculation block.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Made the primary inlet water mass fraction a parameter with a default value of 0.01,
removed its <code>inStream</code> assignment, and renamed the evaporated-water output
to <code>mEvaWat_flow</code>.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Removed redundant mass-flow, secondary-humidity and pressure connections. These
quantities are now calculated internally in the base class.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Added diagnostic secondary outlet temperature and evaporated-water-flow outputs.
Connected the actual stream conditions required by the new energy and water balances.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Added separate wet- and dry-mode maximum-efficiency parameters and the Boolean input
<code>wetMod</code>. Added default values for these efficiencies and for
<code>effRedCof</code>.
</li>
<li>
December 18, 2026 by Weiping Huang:<br/>
Improved documentation by specifying that this model represents an air-to-air wet
coil, rather than a full indirect wet evaporative cooler.
</li>
<li>
September 29, 2023 by Karthikeya Devaprasad:<br/>
First implementation.
</li>
</ul>
</html>"),
Icon(coordinateSystem(preserveAspectRatio=false,
    extent={{-100,-100},{100,100}}, grid={2,2}),
  graphics={
    Rectangle(
      extent={{-100,100},{100,-100}},
      lineColor={0,0,0},
      fillColor={255,255,255},
      fillPattern=FillPattern.Solid),
    Rectangle(
      extent={{-42,70},{42,-66}},
      lineColor={0,127,0},
      fillColor={213,255,170},
      fillPattern=FillPattern.Solid),
    Line(
      points={{-28,60},{28,60},{28,44},{-28,44},{-28,28},{28,28},{28,12},
        {-28,12},{-28,-4},{28,-4},{28,-20},{-28,-20},{-28,-36},{28,-36}},
      color={95,95,95},
      thickness=1),
    Line(points={{-100,60},{100,60}}, color={0,127,255}, thickness=1),
    Line(points={{-100,-60},{100,-60}}, color={0,127,255}, thickness=1),
    Polygon(
      points={{68,66},{84,60},{68,54},{68,66}},
      lineColor={0,127,255},
      fillColor={0,127,255},
      fillPattern=FillPattern.Solid),
    Polygon(
      points={{68,-54},{84,-60},{68,-66},{68,-54}},
      lineColor={0,127,255},
      fillColor={0,127,255},
      fillPattern=FillPattern.Solid),
    Polygon(
      points={{-18,-43},{-20,-49},{-15,-52},{-9,-49},{-11,-43},{-15,-37},{-18,-43}},
      lineColor={28,108,200},
      fillColor={28,108,200},
      fillPattern=FillPattern.Solid,
      smooth=Smooth.Bezier),
    Polygon(
      points={{-2,-43},{-4,-49},{1,-52},{7,-49},{5,-43},{1,-37},{-2,-43}},
      lineColor={28,108,200},
      fillColor={28,108,200},
      fillPattern=FillPattern.Solid,
      smooth=Smooth.Bezier),
    Polygon(
      points={{14,-43},{12,-49},{17,-52},{23,-49},{21,-43},{17,-37},{14,-43}},
      lineColor={28,108,200},
      fillColor={28,108,200},
      fillPattern=FillPattern.Solid,
      smooth=Smooth.Bezier)}));
end WetCoilAirToAir;
