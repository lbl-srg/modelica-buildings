within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil;
model WetCoilAirToAir "Air-to-air wet coil"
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
  parameter Real maxEffDry(
    unit="1")=0.65
    "Maximum efficiency of heat exchanger coil in dry mode";
  parameter Real maxEffWet(
    unit="1")=0.8
    "Maximum efficiency of heat exchanger coil in wet mode";
  parameter Real effRedCof(
    unit="1")=0.16
    "Effectiveness reduction coefficient for primary-to-secondary flow ratio";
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
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir indWetCal(
    final maxEffDry=maxEffDry,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof)
    "Air-to-air wet coil calculations"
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
  connect(wetMod, indWetCal.wetMod)
    annotation (Line(points={{-100,0},{-112,0},{-112,85},{18.3333,85}},
      color={255,0,255}));
  connect(senTemDryPri.port_b, senTemWetPri.port_a)
    annotation (Line(points={{-70,20},{-60,20}}, color={0,127,255}));
  connect(senTemWetPri.port_b, senVolFloPri.port_a)
    annotation (Line(points={{-40,20},{-20,20}}));
  connect(senVolFloPri.port_b, resPri.port_a)
    annotation (Line(points={{0,20},{40,20}}, color={0,127,255}));
  connect(port_a1, senTemDryPri.port_a)
    annotation (Line(points={{-100,60},{-94,60},{-94,20},{-90,20}},
      color={0,127,255}));
  connect(senTemDryPri.T, indWetCal.TDryBulPriIn)
    annotation (Line(points={{-80,31},{-80,88.3333},{18.3333,88.3333}},
      color={0,0,127}));
  connect(senTemDrySec.T, indWetCal.TDryBulSecIn)
    annotation (Line(points={{-64,-49},{-64,81.6667},{18.3333,81.6667}},
      color={0,0,127}));
  connect(senTemWetSec.T, indWetCal.TWetBulSecIn)
    annotation (Line(points={{-30,-49},{-30,78.3333},{18.3333,78.3333}},
      color={0,0,127}));
  connect(senVolFloPri.V_flow, indWetCal.VPri_flow)
    annotation (Line(points={{-10,31},{-10,75},{18.3333,75}}, color={0,0,127}));
  connect(port_a2, senTemDrySec.port_a)
    annotation (Line(points={{-100,-60},{-74,-60}}, color={0,127,255}));
  connect(senTemDrySec.port_b, senTemWetSec.port_a)
    annotation (Line(points={{-54,-60},{-40,-60}}, color={0,127,255}));
  connect(senTemWetSec.port_b, senVolFloSec.port_a)
    annotation (Line(points={{-20,-60},{0,-60}},   color={0,127,255}));
  connect(senVolFloSec.port_b, resSec.port_a)
    annotation (Line(points={{20,-60},{40,-60}}, color={0,127,255}));
  connect(senVolFloSec.V_flow, indWetCal.VSec_flow)
    annotation (Line(points={{10,-49},{10,71.6667},{18.3333,71.6667}},
        color={0,0,127}));
  connect(indWetCal.TDryBulPriOut, preTem.T)
    annotation (Line(points={{41.6667,80},{58,80}}, color={0,0,127}));
  connect(preTem.port, volPri.heatPort)
    annotation (Line(points={{80,80},{90,80},{90,60},{50,60},{50,40},{60,40}},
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
Model for an air-to-air wet coil. In this component, the primary airflow
is cooled within the heat exchanger by an evaporative effect when water is directly
sprayed on to the secondary surface of the heat exchanger to saturate the secondary
air-flow. Therefore, it is assumed that the secondary air is completely saturated,
and typically vented away after use.
</p>
<p>
The Boolean input <code>wetMod</code> selects the operating mode of the internal
calculation block. If <code>wetMod=true</code>, the maximum efficiency is
<code>maxEffWet</code>, whose default value is 0.8. Otherwise, it is
<code>maxEffDry</code>, whose default value is 0.65. The effectiveness-reduction
coefficient <code>effRedCof</code>, shared by both modes, has a default value of 0.16.
These empirical parameters should be calibrated for the specific equipment and
operating mode.
</p>
<p>
The medium on both the primary and secondary sides is fixed to
<a href=\"modelica://Buildings.Media.Air\">Buildings.Media.Air</a>.
The medium packages cannot be redeclared because the model uses air-specific
psychrometric relations, including the secondary-air wet-bulb temperature.
Liquid media such as water are therefore not supported.
</p>
<p>
This model consists of the following components:
</p>
<ul>
<li>
Drybulb temperature sensor 
(<a href=\"modelica://Buildings.Fluid.Sensors.TemperatureTwoPort\">
Buildings.Fluid.Sensors.TemperatureTwoPort</a>), wetbulb temperature sensor 
(<a href=\"modelica://Buildings.Fluid.Sensors.TemperatureWetBulbTwoPort\">
Buildings.Fluid.Sensors.TemperatureWetBulbTwoPort</a>) and volume flowrate sensor 
(<a href=\"modelica://Buildings.Fluid.Sensors.VolumeFlowRate\">
Buildings.Fluid.Sensors.VolumeFlowRate</a>) for the primary and secondary fluid 
inlet.
</li>
<li>
Air-to-air wet coil calculations for determining the primary outlet drybulb
temperature
(<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Baseclasses.IndirectWet</a>).
</li>
<li>
Prescribed temperature block
(<a href=\"modelica://Buildings.HeatTransfer.Sources.PrescribedTemperature\">
Buildings.HeatTransfer.Sources.PrescribedTemperature</a>) and mixing volume 
(<a href=\"modelica://Buildings.Fluid.MixingVolumes.MixingVolume\">
Buildings.Fluid.MixingVolumes.MixingVolume</a>) for enforcing calculated outlet 
air temperature.
</li>
</ul>
<p>
<b>Note:</b> The model works correctly only when the ports a1 and a2 are used as inlet ports, 
and ports b1 and b2 are used as outlet ports, for the primary and secondary flow 
respectively. Also, the secondary air outlet conditions are not validated,
and it is recommended that it be vented to an object acting as a sink without
connecting any downstream components to it.
</p>
</html>", revisions="<html>
<ul>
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
Icon(graphics={
  Rectangle(lineColor = {0, 0, 255}, fillColor = {95, 95, 95}, pattern = LinePattern.None,
            fillPattern = FillPattern.Solid, extent={{-70,60},{70,-60}}),
  Rectangle(lineColor = {0, 0, 255}, pattern = LinePattern.None,
            fillPattern = FillPattern.Solid, extent={{-102,65},{98,56}}),
  Polygon(lineColor = {255, 255, 255}, fillColor = {255, 255, 255},
          fillPattern = FillPattern.Solid,
          points={{42,42},{54,34},{54,34},{42,28},{42,30},{50,34},{50,34},{42,40},{42,42}}),
  Rectangle(lineColor = {255, 255, 255}, fillColor = {255, 255, 255},
            fillPattern = FillPattern.Solid, extent={{58,-54},{54,52}}),
  Polygon(lineColor = {255, 255, 255}, fillColor = {255, 255, 255},
          fillPattern = FillPattern.Solid,
          points={{42,10},{54,2},{54,2},{42,-4},{42,-2},{50,2},{50,2},{42,8},{42,10}}),
  Polygon(lineColor = {255, 255, 255}, fillColor = {255, 255, 255},
          fillPattern = FillPattern.Solid,
          points={{42,-26},{54,-34},{54,-34},{42,-40},{42,-38},{50,-34},{50,-34},{42,-28},{42,-26}}),
  Rectangle(lineColor = {0, 0, 255}, pattern = LinePattern.None,
            fillPattern = FillPattern.Solid, extent={{-100,-55},{100,-64}}),
  Rectangle(lineColor = {0, 0, 255}, fillColor = {0, 62, 0}, pattern = LinePattern.None,
            fillPattern = FillPattern.Solid, extent={{ -70,68},{70,-66}}),
  Rectangle(extent={{10,40},{20,-40}},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
  Rectangle(extent={{20,40},{30,-40}},
          fillColor={0,127,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
  Rectangle(extent={{30,40},{40,-40}},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
  Rectangle(extent={{40,40},{50,-40}},
          fillColor={0,127,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
  Rectangle(extent={{-50,40},{-40,-40}},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
  Rectangle(extent={{-40,40},{-30,-40}},
          fillColor={0,127,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
  Rectangle(extent={{-30,40},{-20,-40}},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
  Rectangle(extent={{-20,40},{-10,-40}},
          fillColor={0,127,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
  Rectangle(extent={{-10,40},{0,-40}},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
  Rectangle(extent={{0,40},{10,-40}},
          fillColor={0,127,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
  Polygon(points={{-40,54},{-42,44},{-36,40},{-28,44},{-30,54},{-36,66},{-40,54}},
          lineColor={0,255,255},
          fillColor={0,255,255},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
  Polygon(points={{-10,54},{-12,44},{-6,40},{2,44},{0,54},{-6,66},{-10,54}},
          lineColor={0,255,255},
          fillColor={0,255,255},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
  Polygon(points={{20,54},{18,44},{24,40},{32,44},{30,54},{24,66},{20,54}},
          lineColor={0,255,255},
          fillColor={0,255,255},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
  Polygon(points={{-30,-52},{-32,-62},{-26,-66},{-18,-62},{-20,-52},{-26,-40},{-30,
              -52}},
          lineColor={0,255,255},
          fillColor={0,255,255},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
  Polygon(points={{0,-52},{-2,-62},{4,-66},{12,-62},{10,-52},{4,-40},{0,-52}},
          lineColor={0,255,255},
          fillColor={0,255,255},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
  Polygon(points={{30,-52},{28,-62},{34,-66},{42,-62},{40,-52},{34,-40},{30,-52}},
          lineColor={0,255,255},
          fillColor={0,255,255},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier)}));
end WetCoilAirToAir;
