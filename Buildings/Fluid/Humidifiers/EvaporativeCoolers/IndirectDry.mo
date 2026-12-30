within Buildings.Fluid.Humidifiers.EvaporativeCoolers;
model IndirectDry
  "Indirect dry evaporative cooler"

  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Medium of the process fluid to be cooled"
    annotation (choices(
      choice(redeclare package Medium = Buildings.Media.Air "Moist air"),
      choice(redeclare package Medium = Buildings.Media.Water "Water"),
      choice(
        redeclare package Medium = Buildings.Media.Antifreeze.PropyleneGlycolWater(
          property_T=293.15,
          X_a=0.40)
          "Propylene glycol water, 40% mass fraction")));
  final package MediumA = Buildings.Media.Air
    "Medium of air"
    annotation (choices(
      choice(redeclare package Medium = Buildings.Media.Air "Moist air")));
  parameter Modelica.Units.SI.Pressure dp1_nominal
    "Nominal heat exchanger pressure drop of medium flow to be cooled";
  replaceable package MediumRecWat = Buildings.Media.Water
    "Recirculation water medium";
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry.Generic perIndDryEvaCoo
    constrainedby Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry.Generic
    "Performance record for the indirect dry evaporative cooler"
    annotation (choicesAllMatching=true,
      Placement(transformation(extent={{80,40},{100,60}})));

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput wetMod
    "True: the rigid media pad and its basin are operating on the wet mode; false: they are operating on the dry mode"
    annotation (Placement(transformation(extent={{-140,0},{-100,40}}),
      iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uFan
    "Normalized fan speed"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=0,
      origin={-120,-80}),
      iconTransformation(extent={{-20,-20},{20,20}}, rotation=0,
        origin={-120,-60})));
  Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium = Medium)
    "Inlet of the process fluid to be cooled"
    annotation (Placement(transformation(extent={{-110,70},{-90,90}}),
      iconTransformation(extent={{-110,-10},{-90,10}})));
  Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium = Medium)
    "Outlet of the process fluid to be cooled"
    annotation (Placement(transformation(extent={{230,70},{250,90}}),
      iconTransformation(extent={{90,-10},{110,10}})));
  Buildings.BoundaryConditions.WeatherData.Bus weaBus
    "Weather data for the secondary air boundary conditions"
    annotation (Placement(transformation(extent={{-130,-40},{-90,0}}),
      iconTransformation(extent={{20,-60},{40,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mEvaWat_flow(
    final unit="kg/s",
    final quantity="MassFlowRate")
    "Water vapor mass flow rate that is evaporated into the air"
    annotation (Placement(transformation(origin={260,50},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={120,70}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mBloDowWat_flow
    "Blowdown water mass flow rate"
    annotation (Placement(transformation(extent={{240,-10},{280,30}}),
      iconTransformation(extent={{100,10},{140,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PRecPumGro
    "Recirculation pump group total electrical power"
    annotation (Placement(transformation(extent={{240,-50},{280,-10}}),
      iconTransformation(extent={{100,-50},{140,-10}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mMakUpWat_flow
    "Makeup water flow"
    annotation (Placement(transformation(extent={{240,-80},{280,-40}}),
      iconTransformation(extent={{100,-80},{140,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PFanGro
    "Fan group total electrical power"
    annotation (Placement(transformation(extent={{240,-110},{280,-70}}),
      iconTransformation(extent={{100,-110},{140,-70}})));

protected
  constant Real facChe[2]={0.8, 1.2}
    "Fractions of the nominal secondary air mass flow rate used to check the fans";
  final parameter Modelica.Units.SI.MassFlowRate m2Che_flow[2]=
    facChe*perIndDryEvaCoo.perDryCoiHex.m2_flow_nominal
    "Secondary air mass flow rates used to check the fans";
  final parameter Modelica.Units.SI.PressureDifference dpSysChe[2]=
    {(perIndDryEvaCoo.perDryCoiHex.dp2_nominal + perIndDryEvaCoo.dpAirMis_nominal)*facChe[i]^2
      + perIndDryEvaCoo.perPad.dp_nominal*(m2Che_flow[i]/(perIndDryEvaCoo.perPad.v_nominal
      *perIndDryEvaCoo.padAre*Buildings.Media.Air.dStp))^perIndDryEvaCoo.perPad.n for i in 1:2}
    "Secondary air pressure drops at m2Che_flow";
  final parameter Modelica.Units.SI.PressureDifference dpFanChe[2]=
    {Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.FanPressureRise(
      V_flow=m2Che_flow[i]/(perIndDryEvaCoo.numFan*Buildings.Media.Air.dStp),
      V_flow_data=perIndDryEvaCoo.perFan.pressure.V_flow,
      dp_data=perIndDryEvaCoo.perFan.pressure.dp) for i in 1:2}
    "Fan pressure rises at full speed and m2Che_flow";

  Buildings.Fluid.Sources.Outside sou(
    redeclare final package Medium = MediumA,
    nPorts=1)
    "Source for secondary airflow"
    annotation (Placement(transformation(origin={-30,-20},
      extent={{10,-10},{-10,10}}, rotation=180)));
  Buildings.Fluid.Sources.Outside sin(
    redeclare final package Medium = MediumA,
    final nPorts=1)
    "Sink for secondary airflow"
    annotation (Placement(transformation(origin={70,-80}, extent={{10,-10},{-10,10}},
      rotation=0)));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.MoverGroup_SpeedControlled_y fanGro(
    redeclare package Medium = MediumA,
    per=perIndDryEvaCoo.perFan,
    nMovers=perIndDryEvaCoo.numFan,
    addPowerToMedium=true)
    "Fan group"
    annotation (Placement(transformation(extent={{20,-90},{40,-70}})));
  Buildings.Fluid.FixedResistances.PressureDrop preDroAirMis(
    redeclare package Medium = MediumA,
    m_flow_nominal=perIndDryEvaCoo.perDryCoiHex.m2_flow_nominal,
    dp_nominal=perIndDryEvaCoo.dpAirMis_nominal)
    "Pressure drop of air for miscellaneous evaporative cooler components"
    annotation (Placement(transformation(extent={{180,-30},{200,-10}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.PadWithBasin padWitBas(
    redeclare final package Medium = MediumA,
    final padAre=perIndDryEvaCoo.padAre,
    perPad=perIndDryEvaCoo.perPad,
    basHei=perIndDryEvaCoo.basHei,
    basBasAre=perIndDryEvaCoo.basBasAre,
    levTar=perIndDryEvaCoo.levTar,
    mMakUpWat_flow_nominal=perIndDryEvaCoo.mMakUpWat_flow_nominal,
    mRecLoo_flow_nominal=perIndDryEvaCoo.mRecLoo_flow_nominal,
    dpRecLoo_nominal=perIndDryEvaCoo.dpRecLoo_nominal,
    cycCon=perIndDryEvaCoo.cycCon,
    numRecPum=perIndDryEvaCoo.numRecPum,
    redeclare package MediumRecWat = MediumRecWat,
    perRecPum=perIndDryEvaCoo.perRecPum)
    "Direct evaporative cooler for representing the cooling effect on the secondary air"
    annotation (Placement(transformation(origin={90,-20},
      extent={{-10,-10},{10,10}})));
  Buildings.Fluid.HeatExchangers.DryCoilEffectivenessNTU hex(
    redeclare package Medium1 = Medium,
    redeclare package Medium2 = MediumA,
    m1_flow_nominal=perIndDryEvaCoo.perDryCoiHex.m1_flow_nominal,
    m2_flow_nominal=perIndDryEvaCoo.perDryCoiHex.m2_flow_nominal,
    dp1_nominal=dp1_nominal,
    dp2_nominal=perIndDryEvaCoo.perDryCoiHex.dp2_nominal,
    configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed,
    Q_flow_nominal=perIndDryEvaCoo.perDryCoiHex.Q_flow_nominal,
    T_a1_nominal=perIndDryEvaCoo.perDryCoiHex.T_a1_nominal,
    T_a2_nominal=perIndDryEvaCoo.perDryCoiHex.T_a2_nominal)
    "Heat exchanger for heat transfer between primary and secondary air"
    annotation (Placement(transformation(origin={70,80},
      extent={{-10,-10},{10,10}})));

initial equation
  // Check that the fans at full speed match the nominal secondary air mass flow rate.
  // This only uses parameters and is independent of the control signal uFan.
  assert(dpFanChe[1] > dpSysChe[1],
    "In " + getInstanceName() + ": The fans are too small for the nominal secondary " +
    "air mass flow rate. At " + String(100*facChe[1]) + "% of perDryCoiHex.m2_flow_nominal, " +
    "the fans provide " + String(max(0, dpFanChe[1])) + " Pa at full speed, but the " +
    "secondary air pressure drop is " + String(dpSysChe[1]) + " Pa. " +
    "Check perFan, numFan, perDryCoiHex.m2_flow_nominal and the nominal pressure drops in perIndDryEvaCoo.",
    level=AssertionLevel.warning);
  assert(dpFanChe[2] < dpSysChe[2],
    "In " + getInstanceName() + ": The fans are too large for the nominal secondary " +
    "air mass flow rate. At " + String(100*facChe[2]) + "% of perDryCoiHex.m2_flow_nominal, " +
    "the fans provide " + String(dpFanChe[2]) + " Pa at full speed, but the " +
    "secondary air pressure drop is " + String(dpSysChe[2]) + " Pa. " +
    "Check perFan, numFan, perDryCoiHex.m2_flow_nominal and the nominal pressure drops in perIndDryEvaCoo.",
    level=AssertionLevel.warning);

equation
  connect(padWitBas.mEvaWat_flow, mEvaWat_flow)
    annotation (Line(points={{102,-12},{120,-12},{120,50},{260,50}},
      color={0,0,127}));
  connect(wetMod, padWitBas.wetMod)
    annotation (Line(points={{-120,20},{60,20},{60,-14},{78,-14}},
      color={255,0,255}));
  connect(weaBus, sin.weaBus)
    annotation (Line(points={{-110,-20},{-80,-20},{-80,-60},{100,-60},{100,-80},
      {80,-80},{80,-79.8}}, color={255,204,51}, thickness=0.5));
  connect(weaBus, sou.weaBus)
    annotation (Line(points={{-110,-20},{-60,-20},{-60,-20.2},{-40,-20.2}},
      color={255,204,51}, thickness=0.5));
  connect(fanGro.port_b, sin.ports[1])
    annotation (Line(points={{40,-80},{60,-80}}, color={0,127,255}));
  connect(uFan, fanGro.y)
    annotation (Line(points={{-120,-80},{-80,-80},{-80,-68},{30,-68}},
      color={0,0,127}));
  connect(port_a, hex.port_a1)
    annotation (Line(points={{-100,80},{0,80},{0,86},{60,86}}, color={0,127,255}));
  connect(hex.port_b1, port_b)
    annotation (Line(points={{80,86},{220,86},{220,80},{240,80}},
      color={0,127,255}));
  connect(hex.port_b2, fanGro.port_a)
    annotation (Line(points={{60,74},{0,74},{0,-80},{20,-80}}, color={0,127,255}));
  connect(padWitBas.port_b, preDroAirMis.port_a)
    annotation (Line(points={{100,-20},{180,-20}}, color={0,127,255}));
  connect(sou.ports[1], padWitBas.port_a)
    annotation (Line(points={{-20,-20},{80,-20}}, color={0,127,255}));
  connect(preDroAirMis.port_b, hex.port_a2)
    annotation (Line(points={{200,-20},{220,-20},{220,74},{80,74}},
      color={0,127,255}));
  connect(padWitBas.mBloDowWat_flow, mBloDowWat_flow)
    annotation (Line(points={{102,-16},{140,-16},{140,10},{260,10}},
      color={0,0,127}));
  connect(padWitBas.PRecPumGro, PRecPumGro)
    annotation (Line(points={{102,-24},{140,-24},{140,-30},{260,-30}},
      color={0,0,127}));
  connect(padWitBas.mMakUpWat_flow, mMakUpWat_flow)
    annotation (Line(points={{102,-28},{120,-28},{120,-60},{260,-60}},
      color={0,0,127}));
  connect(fanGro.P, PFanGro)
    annotation (Line(points={{41,-71},{120,-71},{120,-90},{260,-90}},
      color={0,0,127}));

  annotation (defaultComponentName="indDryEva",
    Documentation(info="<html>
<p>
Model for an indirect dry evaporative cooler.
</p>
<h4>Model description</h4>
<p>
The model consists of a finned dry coil heat exchanger and a secondary air
loop. The primary fluid (e.g., water or a brine) to be cooled flows through
the tubes of the dry coil, which is implemented using the
effectiveness-NTU model
<a href=\"modelica://Buildings.Fluid.HeatExchangers.DryCoilEffectivenessNTU\">
Buildings.Fluid.HeatExchangers.DryCoilEffectivenessNTU</a> with an unmixed
cross flow configuration. The effectiveness varies with the flow rates of the
primary fluid and the secondary air.
</p>
<p>
In the secondary air loop, ambient air is drawn through the rigid media pad
and its water basin, which is implemented by
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.PadWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.PadWithBasin</a>.
Evaporative cooling of the secondary air takes place in the rigid media pad,
and the cooled air then passes through the fins of the dry coil where it cools
the primary fluid. The secondary air is moved by the fan group
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.MoverGroup_SpeedControlled_y\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.MoverGroup_SpeedControlled_y</a>
and a pressure drop component represents the pressure drop of
miscellaneous air-side components, such as inlet filters and moisture eliminators.
The ambient air conditions are obtained from the weather bus <code>weaBus</code>.
</p>
<h4>Controls</h4>
<p>
The Boolean input signal <code>wetMod</code> determines whether the rigid
media pad and its basin operate in the wet mode or in the dry mode. When
<code>wetMod = true</code>, the pad is wetted and evaporative cooling is
active; when <code>wetMod = false</code>, no water is evaporated and the
secondary air is not evaporatively cooled.
The real input signal <code>uFan</code> is the control signal for the fan group.
</p>
<p>
The model outputs the evaporated water flow rate <code>mEvaWat_flow</code>,
the blowdown water flow rate <code>mBloDowWat_flow</code>, the makeup water
flow rate <code>mMakUpWat_flow</code>, the total electrical power of the
recirculation pump group <code>PRecPumGro</code>, and the total electrical
power of the fan group <code>PFanGro</code>.
</p>
<h4>Configuration</h4>
<p>
All design parameters of the evaporative cooler are set through the
replaceable performance data record <code>perIndDryEvaCoo</code> of type
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry.Generic\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry.Generic</a>.
This record contains the design parameters of the evaporative cooler, and the
replaceable data records for the finned dry coil heat exchanger
<code>perDryCoiHex</code>, the fans <code>perFan</code>, the rigid media pads
<code>perPad</code>, and the recirculation pumps <code>perRecPum</code>.
</p>
<h4>Check of the fan selection</h4>
<p>
The secondary air mass flow rate is the result of the fan curve and the pressure drop of
the secondary air. Hence, the fans need to be selected to match the nominal secondary air
mass flow rate <code>perDryCoiHex.m2_flow_nominal</code>. At the start of the simulation,
the model compares, for full fan speed, the pressure rise of the fans with the
pressure drop of the coil, the rigid media pad and the miscellaneous components.
A warning is issued if the fans provide less pressure at <i>80%</i> of the nominal mass
flow rate, in which case they are too small, or more pressure at <i>120%</i>, in which
case they are too large.
The check only uses parameters. Therefore, it is not affected by the fan speed during the
simulation, and the warning can be ignored if the fans are oversized intentionally.
</p>
<p>
<i>Note:</i> The model works correctly only when <code>port_a</code> is used
as the inlet port and <code>port_b</code> is used as the outlet port for the
primary fluid flow.
</p>
<p>
A diagram for this model is shown below:
</p>
<p align=\"center\">
<img alt=\"image\" src=\"modelica://Buildings/Resources/Images/Fluid/Humidifiers/EvaporativeCoolers/IndirectDry.svg\"/>
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Weiping Huang:<br/>
Updated the documentation for the current implementation, moved <code>levTar</code> to
the performance data record <code>perIndDryEvaCoo</code>, and added a warning if the fans
do not match the nominal secondary air mass flow rate.
</li>
<li>
July 21, 2026, by Weiping Huang:<br/>
Added a Modelica data record to calculate saturation efficiency and pressure drop,
as well as added a flag to turn on and off the evaporative cooling for the
evaporative cooler.
</li>
<li>
September 20, 2023 by Cerrina Mouchref, Karthikeya Devaprasad, Lingzhe Wang:<br/>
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
        Text(
          extent={{-100,140},{100,100}},
          textColor={0,0,255},
          textString="%name"),
        Rectangle(
          extent={{-75,-15},{-45,-50}},
          lineColor={160,120,0},
          fillColor={255,249,196},
          fillPattern=FillPattern.CrossDiag),
        Polygon(
          points={{-64,-24},{-66,-31},{-60,-34},{-54,-31},{-56,-24},{-60,-17},
            {-64,-24}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-64,-39},{-66,-45},{-60,-48},{-54,-45},{-56,-39},{-60,-32},
            {-64,-39}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Rectangle(
          extent={{-80,-69},{-40,-81}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Line(points={{-83,-61},{-83,-85},{-37,-85},{-37,-61}}, color={95,95,95},
          thickness=1),
        Line(points={{-80,-69},{-70,-66},{-60,-69},{-50,-66},{-40,-69}},
          color={28,108,200}, thickness=1),
        Line(points={{-70,-69},{-70,-8},{-60,-8},{-60,-15}}, color={28,108,200},
          thickness=1),
        Ellipse(
          extent={{-78,-48},{-62,-64}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-75,-60},{-65,-60},{-70,-50},{-75,-60}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid),
        Line(points={{-60,-15},{-60,-40},{5,-40},{5,-30}}, color={0,127,255},
          thickness=1),
        Polygon(
          points={{0,-35},{10,-35},{5,-26},{0,-35}},
          lineColor={0,127,255},
          fillColor={0,127,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-25,30},{35,-30}},
          lineColor={0,127,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid),
        Line(points={{-20,25},{-20,-25}}, color={95,95,95}, thickness=1),
        Line(points={{-10,25},{-10,-25}}, color={95,95,95}, thickness=1),
        Line(points={{0,25},{0,-25}}, color={95,95,95}, thickness=1),
        Line(points={{10,25},{10,-25}}, color={95,95,95}, thickness=1),
        Line(points={{20,25},{20,-25}}, color={95,95,95}, thickness=1),
        Line(points={{30,25},{30,-25}}, color={95,95,95}, thickness=1),
        Rectangle(
          extent={{-100,5},{-25,-5}},
          lineColor={0,0,255},
          fillColor={0,0,255},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{35,5},{100,-5}},
          lineColor={255,0,0},
          fillColor={255,0,0},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Line(points={{-25,0},{35,0}}, color={0,127,0}, thickness=1),
        Line(points={{5,30},{5,48}}, color={0,127,255}, thickness=1),
        Line(points={{35,30},{35,48}}, color={0,127,255}, thickness=1),
        Polygon(
          points={{0,40},{10,40},{5,49},{0,40}},
          lineColor={0,127,255},
          fillColor={0,127,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{30,40},{40,40},{35,49},{30,40}},
          lineColor={0,127,255},
          fillColor={0,127,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-9,76},{19,48}},
          lineColor={0,100,199},
          lineThickness=0.5,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{5,62},{5,73}}, color={0,100,199}, thickness=0.5),
        Line(points={{5,62},{-3,55}}, color={0,100,199}, thickness=0.5),
        Line(points={{5,62},{13,55}}, color={0,100,199}, thickness=0.5),
        Ellipse(
          extent={{21,76},{51,48}},
          lineColor={0,100,199},
          lineThickness=0.5,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{36,62},{36,73}}, color={0,100,199}, thickness=0.5),
        Line(points={{36,62},{28,55}}, color={0,100,199}, thickness=0.5),
        Line(points={{36,62},{44,55}}, color={0,100,199}, thickness=0.5)}),
    Diagram(coordinateSystem(extent={{-100,-100},{240,100}})));
end IndirectDry;
