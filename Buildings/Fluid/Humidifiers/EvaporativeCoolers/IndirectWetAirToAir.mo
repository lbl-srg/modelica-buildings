within Buildings.Fluid.Humidifiers.EvaporativeCoolers;
model IndirectWetAirToAir
  "Indirect wet evaporative cooler for air-to-air heat exchange"

  final package MediumA = Buildings.Media.Air
    "Moist air medium";
  replaceable package MediumRecWat = Buildings.Media.Water
    "Recirculation water medium";
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic perIndWetAirToAirEvaCoo
    constrainedby Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic
    "Performance record for the indirect wet air-to-air evaporative cooler"
    annotation (choicesAllMatching=true,
      Placement(transformation(extent={{-80,80},{-60,100}})));

  Modelica.Fluid.Interfaces.FluidPort_a port_a(
    redeclare final package Medium = MediumA)
    "Primary air inlet"
    annotation (Placement(transformation(extent={{-170,50},{-150,70}}),
      iconTransformation(extent={{-110,-10},{-90,10}})));
  Modelica.Fluid.Interfaces.FluidPort_b port_b(
    redeclare final package Medium = MediumA)
    "Primary air outlet"
    annotation (Placement(transformation(extent={{150,50},{170,70}}),
      iconTransformation(extent={{90,-10},{110,10}})));
  Buildings.BoundaryConditions.WeatherData.Bus weaBus
    "Weather data for the secondary air boundary conditions"
    annotation (Placement(transformation(extent={{-190,-30},{-150,10}}),
      iconTransformation(extent={{-10,-110},{10,-90}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput wetMod
    "True for wet operation with spray-water recirculation; false for dry operation"
    annotation (Placement(transformation(extent={{-200,80},{-160,120}}),
      iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uFan(final unit="1")
    "Normalized fan speed"
    annotation (Placement(transformation(extent={{-200,-120},{-160,-80}}),
      iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulSecOut(
    final unit="K",
    displayUnit="degC")
    "Calculated dry-bulb temperature of the secondary outlet air"
    annotation (Placement(transformation(extent={{160,-50},{180,-30}}),
      iconTransformation(extent={{100,70},{140,110}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mEvaWat_flow(final unit="kg/s")
    "Liquid-water mass flow rate evaporated into the secondary air"
    annotation (Placement(transformation(extent={{160,-80},{180,-60}}),
      iconTransformation(extent={{100,40},{140,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mBloDowWat_flow(
    final unit="kg/s")
    "Blowdown water mass flow rate"
    annotation (Placement(transformation(extent={{160,90},{180,110}}),
      iconTransformation(extent={{100,10},{140,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mMakUpWat_flow(final unit="kg/s")
    "Makeup-water mass flow rate"
    annotation (Placement(transformation(extent={{160,-20},{180,0}}),
      iconTransformation(extent={{100,-50},{140,-10}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PRecPumGro(final unit="W")
    "Recirculation pump group total electrical power"
    annotation (Placement(transformation(extent={{160,10},{180,30}}),
      iconTransformation(extent={{100,-80},{140,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PFanGro(final unit="W")
    "Fan group total electrical power"
    annotation (Placement(transformation(extent={{160,-110},{180,-90}}),
      iconTransformation(extent={{100,-110},{140,-70}})));

protected
  constant Real facChe[2]={0.8, 1.2}
    "Fractions of the nominal secondary air mass flow rate used to check the fans";
  final parameter Modelica.Units.SI.MassFlowRate m2Che_flow[2]=
    facChe*perIndWetAirToAirEvaCoo.m2_flow_nominal
    "Secondary air mass flow rates used to check the fans";
  final parameter Modelica.Units.SI.PressureDifference dpSysChe[2]=
    {perIndWetAirToAirEvaCoo.dp2_nominal*facChe[i]^2 for i in 1:2}
    "Secondary air pressure drops at m2Che_flow";
  final parameter Modelica.Units.SI.PressureDifference dpFanChe[2]=
    {Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.FanPressureRise(
      V_flow=m2Che_flow[i]/(perIndWetAirToAirEvaCoo.numFan*Buildings.Media.Air.dStp),
      V_flow_data=perIndWetAirToAirEvaCoo.perFan.pressure.V_flow,
      dp_data=perIndWetAirToAirEvaCoo.perFan.pressure.dp) for i in 1:2}
    "Fan pressure rises at full speed and m2Che_flow";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin wetCoiWitBas(
    final m1_flow_nominal=perIndWetAirToAirEvaCoo.m1_flow_nominal,
    final m2_flow_nominal=perIndWetAirToAirEvaCoo.m2_flow_nominal,
    final dp1_nominal=perIndWetAirToAirEvaCoo.dp1_nominal,
    final dp2_nominal=perIndWetAirToAirEvaCoo.dp2_nominal,
    final configuration=perIndWetAirToAirEvaCoo.configuration,
    final use_Q_flow_nominal=perIndWetAirToAirEvaCoo.use_Q_flow_nominal,
    final Q_flow_nominal=perIndWetAirToAirEvaCoo.Q_flow_nominal,
    final T_a1_nominal=perIndWetAirToAirEvaCoo.T_a1_nominal,
    final T_a2_nominal=perIndWetAirToAirEvaCoo.T_a2_nominal,
    final eps_nominal=perIndWetAirToAirEvaCoo.eps_nominal,
    final nPri=perIndWetAirToAirEvaCoo.nPri,
    final nSec=perIndWetAirToAirEvaCoo.nSec,
    final maxEffWet=perIndWetAirToAirEvaCoo.maxEffWet,
    final effRedCof=perIndWetAirToAirEvaCoo.effRedCof,
    final phiSecOut=perIndWetAirToAirEvaCoo.phiSecOut,
    final TWatSpray=perIndWetAirToAirEvaCoo.TWatSpray,
    final basHei=perIndWetAirToAirEvaCoo.basHei,
    final basBasAre=perIndWetAirToAirEvaCoo.basBasAre,
    final levTar=perIndWetAirToAirEvaCoo.levTar,
    final mMakUpWat_flow_nominal=perIndWetAirToAirEvaCoo.mMakUpWat_flow_nominal,
    final mRecLoo_flow_nominal=perIndWetAirToAirEvaCoo.mRecLoo_flow_nominal,
    final dpRecLoo_nominal=perIndWetAirToAirEvaCoo.dpRecLoo_nominal,
    final cycCon=perIndWetAirToAirEvaCoo.cycCon,
    final numRecPum=perIndWetAirToAirEvaCoo.numRecPum,
    redeclare package MediumRecWat = MediumRecWat,
    perRecPum=perIndWetAirToAirEvaCoo.perRecPum)
    "Unfinned air-to-air wet coil with water basin and recirculation pumps"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.MoverGroup_SpeedControlled_y fanGro(
    redeclare final package Medium = MediumA,
    per=perIndWetAirToAirEvaCoo.perFan,
    nMovers=perIndWetAirToAirEvaCoo.numFan,
    addPowerToMedium=true)
    "Secondary air fan group"
    annotation (Placement(transformation(extent={{-20,-70},{0,-50}})));
  Buildings.Fluid.Sources.Outside sou(
    redeclare final package Medium = MediumA,
    final nPorts=1)
    "Outdoor source for secondary air"
    annotation (Placement(transformation(origin={-130,-60},
      extent={{10,-10},{-10,10}}, rotation=180)));
  Buildings.Fluid.Sources.Outside sin(
    redeclare final package Medium = MediumA,
    final nPorts=1)
    "Outdoor sink for secondary air"
    annotation (Placement(transformation(origin={50,-60},
      extent={{10,-10},{-10,10}})));

initial equation
  // Check that the fans at full speed match the nominal secondary air mass flow rate.
  // This only uses parameters and is independent of the control signal uFan.
  assert(dpFanChe[1] > dpSysChe[1],
    "In " + getInstanceName() + ": The fans are too small for the nominal secondary " +
    "air mass flow rate. At " + String(100*facChe[1]) + "% of m2_flow_nominal, " +
    "the fans provide " + String(max(0, dpFanChe[1])) + " Pa at full speed, but the " +
    "secondary air pressure drop is " + String(dpSysChe[1]) + " Pa. " +
    "Check perFan, numFan, m2_flow_nominal and the nominal pressure drops in perIndWetAirToAirEvaCoo.",
    level=AssertionLevel.warning);
  assert(dpFanChe[2] < dpSysChe[2],
    "In " + getInstanceName() + ": The fans are too large for the nominal secondary " +
    "air mass flow rate. At " + String(100*facChe[2]) + "% of m2_flow_nominal, " +
    "the fans provide " + String(dpFanChe[2]) + " Pa at full speed, but the " +
    "secondary air pressure drop is " + String(dpSysChe[2]) + " Pa. " +
    "Check perFan, numFan, m2_flow_nominal and the nominal pressure drops in perIndWetAirToAirEvaCoo.",
    level=AssertionLevel.warning);

equation
  connect(port_a, wetCoiWitBas.port_a1)
    annotation (Line(points={{-160,60},{-120,60},{-120,6},{-80,6}},
      color={0,127,255}));
  connect(wetCoiWitBas.port_b1, port_b)
    annotation (Line(points={{-60,6},{-40,6},{-40,60},{160,60}}, color={0,127,255}));
  connect(sou.ports[1], wetCoiWitBas.port_a2)
    annotation (Line(points={{-120,-60},{-100,-60},{-100,-6},{-80,-6}},
      color={0,127,255}));
  connect(wetCoiWitBas.port_b2, fanGro.port_a)
    annotation (Line(points={{-60,-6},{-40,-6},{-40,-60},{-20,-60}},
      color={0,127,255}));
  connect(fanGro.port_b, sin.ports[1])
    annotation (Line(points={{0,-60},{40,-60}}, color={0,127,255}));
  connect(weaBus, sou.weaBus)
    annotation (Line(points={{-170,-10},{-150,-10},{-150,-60},{-140,-60},
      {-140,-60.2}}, color={255,204,51}, thickness=0.5));
  connect(weaBus, sin.weaBus)
    annotation (Line(points={{-170,-10},{-150,-10},{-150,-30},{80,-30},{80,-60},
      {60,-60},{60,-59.8}}, color={255,204,51}, thickness=0.5));
  connect(wetMod, wetCoiWitBas.wetMod)
    annotation (Line(points={{-180,100},{-100,100},{-100,0},{-82,0}},
      color={255,0,255}));
  connect(uFan, fanGro.y)
    annotation (Line(points={{-180,-100},{-80,-100},{-80,-40},{-10,-40},{-10,-48}},
      color={0,0,127}));
  connect(wetCoiWitBas.TDryBulSecOut, TDryBulSecOut)
    annotation (Line(points={{-59,-3},{120,-3},{120,-40},{170,-40}},
      color={0,0,127}));
  connect(wetCoiWitBas.mEvaWat_flow, mEvaWat_flow)
    annotation (Line(points={{-59,-9},{100,-9},{100,-70},{170,-70}},
      color={0,0,127}));
  connect(wetCoiWitBas.mBloDowWat_flow, mBloDowWat_flow)
    annotation (Line(points={{-59,9},{-20,9},{-20,100},{170,100}}, color={0,0,127}));
  connect(wetCoiWitBas.mMakUpWat_flow, mMakUpWat_flow)
    annotation (Line(points={{-59,0},{140,0},{140,-10},{170,-10}}, color={0,0,127}));
  connect(wetCoiWitBas.PRecPumGro, PRecPumGro)
    annotation (Line(points={{-59,3},{0,3},{0,20},{170,20}}, color={0,0,127}));
  connect(fanGro.P, PFanGro)
    annotation (Line(points={{1,-51},{20,-51},{20,-100},{170,-100}},
      color={0,0,127}));

  annotation (defaultComponentName="indWetEvaCoo",
    Diagram(coordinateSystem(extent={{-160,-120},{160,120}}, grid={2,2})),
    Icon(coordinateSystem(preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}, grid={2,2}),
      graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,140},{100,100}},
          textColor={0,0,255},
          textString="%name"),
        Rectangle(
          extent={{-45,48},{25,-45}},
          lineColor={0,127,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid),
        Line(points={{-32,35},{12,35},{12,21},{-32,21},{-32,7},{12,7},{12,-7},
          {-32,-7},{-32,-21},{12,-21},{12,-32},{-32,-32}}, color={95,95,95},
          thickness=1),
        Rectangle(
          extent={{-100,5},{-45,-5}},
          lineColor={0,0,255},
          fillColor={0,0,255},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{25,5},{100,-5}},
          lineColor={255,0,0},
          fillColor={255,0,0},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Line(points={{-45,0},{25,0}}, color={0,127,0}, thickness=1),
        Line(points={{-85,-35},{90,-35}}, color={0,127,255}, thickness=1),
        Polygon(
          points={{-78,-30},{-66,-35},{-78,-40},{-78,-30}},
          lineColor={0,127,255},
          fillColor={0,127,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-45,-65},{25,-82}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Line(points={{-50,-57},{-50,-87},{30,-87},{30,-57}}, color={95,95,95},
          thickness=1),
        Line(points={{-45,-65},{-32,-61},{-19,-65},{-6,-61},{7,-65},{25,-61}},
          color={28,108,200}, thickness=1),
        Line(points={{-30,-65},{-30,56},{-10,56},{-10,47}}, color={28,108,200},
          thickness=1),
        Ellipse(
          extent={{-38,-47},{-22,-63}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-35,-59},{-25,-59},{-30,-49},{-35,-59}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid),
        Line(points={{10,-45},{10,-65}}, color={28,108,200}, thickness=1),
        Polygon(
          points={{5,-59},{15,-59},{10,-67},{5,-59}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{2,52},{0,46},{5,43},{11,46},{9,52},{5,58},{2,52}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Ellipse(
          extent={{37,-22},{63,-48}},
          lineColor={0,100,199},
          lineThickness=0.5,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{50,-35},{50,-24}}, color={0,100,199}, thickness=0.5),
        Line(points={{50,-35},{41,-42}}, color={0,100,199}, thickness=0.5),
        Line(points={{50,-35},{59,-42}}, color={0,100,199}, thickness=0.5),
        Ellipse(
          extent={{65,-22},{91,-48}},
          lineColor={0,100,199},
          lineThickness=0.5,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{78,-35},{78,-24}}, color={0,100,199}, thickness=0.5),
        Line(points={{78,-35},{69,-42}}, color={0,100,199}, thickness=0.5),
        Line(points={{78,-35},{87,-42}}, color={0,100,199}, thickness=0.5)}),
    Documentation(info="<html>
<p>
Model of an indirect wet evaporative cooler for air-to-air heat exchange.
Evaporation occurs in the secondary air stream, so the primary air is cooled
without adding moisture to it.
</p>
<h4>Model description</h4>
<p>
The model contains an unfinned wet coil with a water basin,
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin</a>,
and a group of speed-controlled fans. It does not contain a rigid media pad or a
separate finned dry-coil heat exchanger. Evaporation and heat exchange between
the separate air streams are both represented by the wet-coil component.
</p>
<p>
Primary air flows from <code>port_a</code> to <code>port_b</code>. Outdoor
secondary air enters through the source <code>sou</code>, passes through the wet
coil, and is discharged through <code>fanGro</code> to the outdoor sink
<code>sin</code>. Both outdoor boundaries use the pressure, temperature, and
humidity supplied by <code>weaBus</code>. The two air streams remain physically
separate.
</p>
<h4>Controls and configuration</h4>
<p>
The Boolean input <code>wetMod</code> controls both the wet coil and its basin.
In wet mode, the recirculation pumps operate and water evaporates into the
secondary air. In dry mode, the pumps are off, evaporation and blowdown are zero,
and the nested dry-coil block calculates effectiveness using the effectiveness-NTU
method and the nominal dry-coil data in the performance record. The normalized fan
speed is set by <code>uFan</code>. All fans in the group operate at the same speed
and are arranged in parallel.
</p>
<p>
The replaceable record <code>perIndWetAirToAirEvaCoo</code> of type
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic</a>
contains the air-side and basin parameters and the replaceable pump and fan
records. The record parameter <code>levTar</code> sets the target water level in
the basin. Both air streams use <code>Buildings.Media.Air</code>; the recirculation
water medium can be selected with <code>MediumRecWat</code>.
</p>
<h4>Check of the fan selection</h4>
<p>
The secondary air mass flow rate is the result of the fan curve and the pressure drop of
the secondary air. Hence, the fans need to be selected to match the nominal secondary air
mass flow rate <code>m2_flow_nominal</code>. At the start of the simulation,
the model compares, for full fan speed, the pressure rise of the fans with the
pressure drop of the wet coil.
A warning is issued if the fans provide less pressure at <i>80%</i> of the nominal mass
flow rate, in which case they are too small, or more pressure at <i>120%</i>, in which
case they are too large.
The check only uses parameters. Therefore, it is not affected by the fan speed during the
simulation, and the warning can be ignored if the fans are oversized intentionally.
</p>
<h4>Outputs and limitations</h4>
<p>
The model exposes the calculated secondary outlet dry-bulb temperature,
evaporated-water flow, blowdown flow, makeup-water flow, recirculation-pump-group
power, and fan-group power. The basin uses the evaporation rate calculated by
the wet coil as its water-removal input.
</p>
<p>
The model works correctly only when <code>port_a</code> is the primary inlet and
<code>port_b</code> is the primary outlet. As documented for the wet-coil
component, the calculated secondary outlet conditions are imposed on the secondary
air stream that enters the fan group. They depend on the assumed relative humidity
<code>phiSecOut</code> and have not been validated against equipment data. The
generic data are engineering defaults and should be calibrated when
equipment-specific data are available.
</p>
<p>
A diagram for this model is shown below:
</p>
<p align=\"center\">
<img alt=\"Indirect wet air-to-air evaporative cooler diagram\"
src=\"modelica://Buildings/Resources/Images/Fluid/Humidifiers/EvaporativeCoolers/IndirectWetAirToAir.svg\"/>
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 22, 2026, by Weiping Huang:<br/>
Forwarded dry-coil effectiveness-NTU parameters and <code>levTar</code> from the
performance record, removed <code>XPriIn</code>, imposed the secondary outlet state on the
air stream, and added a warning for fans mismatching the nominal air flow.
</li>
<li>
December 20, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end IndirectWetAirToAir;
