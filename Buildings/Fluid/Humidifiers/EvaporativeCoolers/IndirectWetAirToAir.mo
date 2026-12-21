within Buildings.Fluid.Humidifiers.EvaporativeCoolers;
model IndirectWetAirToAir
  "Indirect wet evaporative cooler for air-to-air heat exchange"

  final package MediumA=Buildings.Media.Air "Moist air medium";
  replaceable package MediumRecWat=Buildings.Media.Water
    "Recirculation water medium";

  replaceable parameter
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic
    perIndWetAirToAirEvaCoo
    constrainedby
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic
    "Performance record for the indirect wet air-to-air evaporative cooler"
    annotation (choicesAllMatching=true,
      Placement(transformation(extent={{180,80},{200,100}})));

  parameter Modelica.Units.SI.Height levTar(
    min=0,
    max=perIndWetAirToAirEvaCoo.basHei)=
      0.5*perIndWetAirToAirEvaCoo.basHei
    "Target water level in the water basin";

  Modelica.Fluid.Interfaces.FluidPort_a port_a(
    redeclare final package Medium=MediumA)
    "Primary air inlet"
    annotation (Placement(transformation(extent={{-110,50},{-90,70}}),
      iconTransformation(extent={{-110,-10},{-90,10}})));
  Modelica.Fluid.Interfaces.FluidPort_b port_b(
    redeclare final package Medium=MediumA)
    "Primary air outlet"
    annotation (Placement(transformation(extent={{230,50},{250,70}}),
      iconTransformation(extent={{90,-10},{110,10}})));
  Buildings.BoundaryConditions.WeatherData.Bus weaBus
    "Weather data for the secondary air boundary conditions"
    annotation (Placement(transformation(extent={{-130,-30},{-90,10}}),
      iconTransformation(extent={{-10,-110},{10,-90}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput wetMod
    "True for wet operation with spray-water recirculation; false for dry operation"
    annotation (Placement(transformation(extent={{-140,10},{-100,50}}),
      iconTransformation(extent={{-120,20},{-80,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uFan(final unit="1")
    "Normalized fan speed"
    annotation (Placement(transformation(extent={{-140,-120},{-100,-80}}),
      iconTransformation(extent={{-120,-60},{-80,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulSecOut(
    final unit="K", displayUnit="degC")
    "Calculated dry-bulb temperature of the secondary outlet air"
    annotation (Placement(transformation(extent={{240,90},{260,110}}),
      iconTransformation(extent={{80,70},{120,110}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mEvaWat_flow(
    final unit="kg/s")
    "Liquid-water mass flow rate evaporated into the secondary air"
    annotation (Placement(transformation(extent={{240,60},{260,80}}),
      iconTransformation(extent={{80,40},{120,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mBloDowWat_flow(
    final unit="kg/s")
    "Blowdown water mass flow rate"
    annotation (Placement(transformation(extent={{240,30},{260,50}}),
      iconTransformation(extent={{80,10},{120,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mMakUpWat_flow(
    final unit="kg/s")
    "Makeup-water mass flow rate"
    annotation (Placement(transformation(extent={{240,0},{260,20}}),
      iconTransformation(extent={{80,-20},{120,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PRecPumGro(final unit="W")
    "Recirculation pump group total electrical power"
    annotation (Placement(transformation(extent={{240,-30},{260,-10}}),
      iconTransformation(extent={{80,-50},{120,-10}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PFanGro(final unit="W")
    "Fan group total electrical power"
    annotation (Placement(transformation(extent={{240,-60},{260,-40}}),
      iconTransformation(extent={{80,-80},{120,-40}})));

protected
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.WetCoilAirToAirWithBasin
    wetCoiWitBas(
      final m1_flow_nominal=perIndWetAirToAirEvaCoo.m1_flow_nominal,
      final m2_flow_nominal=perIndWetAirToAirEvaCoo.m2_flow_nominal,
      final dp1_nominal=perIndWetAirToAirEvaCoo.dp1_nominal,
      final dp2_nominal=perIndWetAirToAirEvaCoo.dp2_nominal,
      final maxEffDry=perIndWetAirToAirEvaCoo.maxEffDry,
      final maxEffWet=perIndWetAirToAirEvaCoo.maxEffWet,
      final effRedCof=perIndWetAirToAirEvaCoo.effRedCof,
      final phiSecOut=perIndWetAirToAirEvaCoo.phiSecOut,
      final TWatSpray=perIndWetAirToAirEvaCoo.TWatSpray,
      final XPriIn=perIndWetAirToAirEvaCoo.XPriIn,
      final tau=perIndWetAirToAirEvaCoo.tau,
      final basHei=perIndWetAirToAirEvaCoo.basHei,
      final basBasAre=perIndWetAirToAirEvaCoo.basBasAre,
      final levTar=levTar,
      final mMakUpWat_flow_nominal=
        perIndWetAirToAirEvaCoo.mMakUpWat_flow_nominal,
      final mRecLoo_flow_nominal=perIndWetAirToAirEvaCoo.mRecLoo_flow_nominal,
      final dpRecLoo_nominal=perIndWetAirToAirEvaCoo.dpRecLoo_nominal,
      final cycCon=perIndWetAirToAirEvaCoo.cycCon,
      final numRecPum=perIndWetAirToAirEvaCoo.numRecPum,
      redeclare package MediumRecWat=MediumRecWat,
      perRecPum=perIndWetAirToAirEvaCoo.perRecPum)
    "Unfinned air-to-air wet coil with water basin and recirculation pumps"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

  BaseClasses.MoverGroup_SpeedControlled_y fanGro(
    redeclare final package Medium=MediumA,
    per=perIndWetAirToAirEvaCoo.perFan,
    nMovers=perIndWetAirToAirEvaCoo.numFan,
    addPowerToMedium=true)
    "Secondary air fan group"
    annotation (Placement(transformation(extent={{70,-70},{90,-50}})));

  Buildings.Fluid.Sources.Outside sou(
    redeclare final package Medium=MediumA,
    final nPorts=1)
    "Outdoor source for secondary air"
    annotation (Placement(transformation(origin={-50,-60},
      extent={{10,-10},{-10,10}}, rotation=180)));
  Buildings.Fluid.Sources.Outside sin(
    redeclare final package Medium=MediumA,
    final nPorts=1)
    "Outdoor sink for secondary air"
    annotation (Placement(transformation(origin={150,-60},
      extent={{10,-10},{-10,10}})));

equation
  connect(port_a, wetCoiWitBas.port_a1)
    annotation (Line(points={{-100,60},{-40,60},{-40,6},{-10,6}},
      color={0,127,255}));
  connect(wetCoiWitBas.port_b1, port_b)
    annotation (Line(points={{10,6},{40,6},{40,60},{240,60}},
      color={0,127,255}));
  connect(sou.ports[1], wetCoiWitBas.port_a2)
    annotation (Line(points={{-40,-60},{-20,-60},{-20,-6},{-10,-6}},
      color={0,127,255}));
  connect(wetCoiWitBas.port_b2, fanGro.port_a)
    annotation (Line(points={{10,-6},{50,-6},{50,-60},{70,-60}},
      color={0,127,255}));
  connect(fanGro.port_b, sin.ports[1])
    annotation (Line(points={{90,-60},{140,-60}}, color={0,127,255}));
  connect(weaBus, sou.weaBus) annotation (Line(
      points={{-110,-10},{-70,-10},{-70,-60},{-60,-60},{-60,-59.8}},
      color={255,204,51}, thickness=0.5));
  connect(weaBus, sin.weaBus) annotation (Line(
      points={{-110,-10},{-80,-10},{-80,-30},{180,-30},{180,-60},{160,-60},
        {160,-59.8}}, color={255,204,51}, thickness=0.5));
  connect(wetMod, wetCoiWitBas.wetMod)
    annotation (Line(points={{-120,30},{-30,30},{-30,0},{-12,0}},
      color={255,0,255}));
  connect(uFan, fanGro.y)
    annotation (Line(points={{-120,-100},{80,-100},{80,-48}}, color={0,0,127}));
  connect(wetCoiWitBas.TDryBulSecOut, TDryBulSecOut)
    annotation (Line(points={{11,-3},{120,-3},{120,100},{250,100}},
      color={0,0,127}));
  connect(wetCoiWitBas.mEvaWat_flow, mEvaWat_flow)
    annotation (Line(points={{11,-9},{110,-9},{110,70},{250,70}},
      color={0,0,127}));
  connect(wetCoiWitBas.mBloDowWat_flow, mBloDowWat_flow)
    annotation (Line(points={{11,9},{130,9},{130,40},{250,40}},
      color={0,0,127}));
  connect(wetCoiWitBas.mMakUpWat_flow, mMakUpWat_flow)
    annotation (Line(points={{11,0},{100,0},{100,10},{250,10}},
      color={0,0,127}));
  connect(wetCoiWitBas.PRecPumGro, PRecPumGro)
    annotation (Line(points={{11,3},{140,3},{140,-20},{250,-20}},
      color={0,0,127}));
  connect(fanGro.P, PFanGro)
    annotation (Line(points={{91,-51},{120,-51},{120,-50},{250,-50}},
      color={0,0,127}));

  annotation (defaultComponentName="indWetEvaCoo",
    Diagram(coordinateSystem(extent={{-100,-120},{250,120}})),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={
      Rectangle(extent={{-80,70},{80,-70}}, lineColor={0,0,0},
        fillColor={255,255,255}, fillPattern=FillPattern.Solid),
      Rectangle(extent={{-20,50},{20,-50}}, lineColor={0,127,0},
        fillColor={213,255,170}, fillPattern=FillPattern.Solid),
      Line(points={{-70,30},{70,30}}, color={0,127,255}),
      Line(points={{-70,-30},{70,-30}}, color={0,127,255}),
      Polygon(points={{58,36},{74,30},{58,24},{58,36}},
        lineColor={0,127,255}, fillColor={0,127,255},
        fillPattern=FillPattern.Solid),
      Ellipse(extent={{-8,42},{8,26}}, lineColor={0,0,255},
        fillColor={0,127,255}, fillPattern=FillPattern.Solid),
      Ellipse(extent={{-8,-20},{8,-36}}, lineColor={0,0,255},
        fillColor={0,127,255}, fillPattern=FillPattern.Solid),
      Text(extent={{-100,140},{100,100}}, textColor={0,0,255},
        textString="%name")}),
    Documentation(info="<html>
<p>
Model of an indirect wet evaporative cooler for air-to-air heat exchange.
Evaporation occurs in the secondary air stream, so the primary air is cooled
without adding moisture to it.
</p>
<h4>Model description</h4>
<p>
The model contains an unfinned wet coil with a water basin,
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.WetCoilAirToAirWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.WetCoilAirToAirWithBasin</a>,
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
and the coil uses its dry-mode effectiveness. The normalized fan speed is set by
<code>uFan</code>. All fans in the group operate at the same speed and are
arranged in parallel.
</p>
<p>
The replaceable record <code>perIndWetAirToAirEvaCoo</code> of type
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic</a>
contains the air-side and basin parameters and the replaceable pump and fan
records. The parameter <code>levTar</code> sets the target water level in the
basin. Both air streams use <code>Buildings.Media.Air</code>; the recirculation
water medium can be selected with <code>MediumRecWat</code>.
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
component, the calculated secondary outlet conditions are diagnostic: that
outlet state is not imposed on the secondary fluid stream. The generic data are
engineering defaults and should be calibrated when equipment-specific data are
available.
</p>
<p align=\"center\">
<img alt=\"Indirect wet air-to-air evaporative cooler diagram\"
src=\"modelica://Buildings/Resources/Images/Fluid/Humidifiers/EvaporativeCoolers/IndirectWetAirToAirEvaporativeCooler.svg\"/>
</p>
</html>",
    revisions="<html>
<ul>
<li>
December 20, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end IndirectWetAirToAir;
