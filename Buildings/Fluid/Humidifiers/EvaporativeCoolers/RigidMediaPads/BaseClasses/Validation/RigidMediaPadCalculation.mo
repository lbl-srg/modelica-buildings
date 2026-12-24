within Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.Validation;
model RigidMediaPadCalculation "Validation of the rigid media pad calculation"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.Area padAre = 0.6
    "Area of the rigid media pad";
  parameter Modelica.Units.SI.Length pAtm = 101325
    "Atmospheric pressure";
  parameter Modelica.Units.SI.ThermodynamicTemperature TDryBulSup_nominal = 296.15
    "Nominal supply air drybulb temperature";
  parameter Modelica.Units.SI.ThermodynamicTemperature TWetBulSup_nominal = 289.3
    "Nominal supply air wetbulb temperature";
  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal = 1000
    "Nominal supply mass flowrate";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation
    rigMedPadCal1(
    redeclare package Medium = Buildings.Media.Air,
    final padAre=padAre,
    redeclare Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic per)
    "Instance with time-varying volume flowrate signal" annotation (Placement(
        transformation(origin={70,70}, extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation
    rigMedPadCal2(
    redeclare package Medium = Buildings.Media.Air,
    final padAre=padAre,
    redeclare Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic per)
    "Instance with time-varying wetbulb temperature signal" annotation (
      Placement(transformation(origin={70,10},extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation
    rigMedPadCal3(
    redeclare package Medium = Buildings.Media.Air,
    final padAre=padAre,
    redeclare Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic per)
    "Instance with time-varying drybulb temperature signal" annotation (
      Placement(transformation(origin={70,-50}, extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation
    rigMedPadCal4(
    redeclare package Medium = Buildings.Media.Air,
    final padAre=padAre,
    redeclare Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic per)
    "Instance with time-varying wet and dry operating modes" annotation (
      Placement(transformation(origin={70,-90},  extent={{-10,-10},{10,10}})));
protected
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant wetModCon(final k=true)
    "Constant wet mode signal"
    annotation (Placement(transformation(origin={-90,110}, extent={{-10,-10},{10,10}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse wetModPul(
    final width=0.5,
    final period=40,
    final shift=0)
    "Time-varying wet and dry operating mode signal"
    annotation (Placement(transformation(origin={-90,-110}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant TWetBulSupCon(
    final k=TWetBulSup_nominal,
    y(unit="K"))
    "Constant wet bulb temperature signal"
    annotation (Placement(transformation(origin={-50,90}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant TDryBulSupCon(
    final k=TDryBulSup_nominal,
    y(unit="K"))
    "Constant drybulb temperature signal"
    annotation (Placement(transformation(origin={-50,50}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Ramp TWetBulSupRam(
    final duration=60,
    final height=5,
    final offset=TWetBulSup_nominal,
    final startTime=0,
    y(unit="K"))
    "Ramp signal for wet-bulb temperature"
    annotation (Placement(transformation(origin={30,40},  extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Ramp TDryBulSupRam(
    final duration=60,
    final height=15,
    final offset=TDryBulSup_nominal,
    final startTime=0,
    y(unit="K"))
    "Ramp signal for drybulb temperature"
    annotation (Placement(transformation(origin={30,-20},  extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant masfloCon(
    final k=m_flow_nominal)
    "Constant mass flowrate signal"
    annotation (Placement(transformation(origin={-50,-10}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant masfloCal4Con(final k=1)
    "Constant mass flowrate signal for the dry and wet mode validation"
    annotation (Placement(transformation(origin={-50,-130}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Ramp masflowRam(
    final duration=60,
    final height=0.5,
    final offset=m_flow_nominal,
    final startTime=0) "Ramp signal for mass flowrate"
    annotation (Placement(transformation(origin={30,100}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant pCon(
    final k=pAtm)
    "Constant pressure signal"
    annotation (Placement(transformation(origin={-50,-70}, extent={{-10,-10},{10,10}})));
equation
  connect(TWetBulSupCon.y, rigMedPadCal1.TWetBulIn) annotation (Line(points={{-39,90},
          {0,90},{0,74},{58,74}},         color={0,0,127}));
  connect(TDryBulSupCon.y, rigMedPadCal1.TDryBulIn) annotation (Line(points={{-39,50},
          {10,50},{10,70},{58,70}},       color={0,0,127}));
  connect(masflowRam.y, rigMedPadCal1.m_flow) annotation (Line(points={{41,100},
          {50,100},{50,66},{58,66}},
                                   color={0,0,127}));
  connect(TWetBulSupRam.y, rigMedPadCal2.TWetBulIn)
    annotation (Line(points={{41,40},{50,40},{50,14},{58,14}},
                                                            color={0,0,127}));
  connect(masfloCon.y, rigMedPadCal2.m_flow) annotation (Line(points={{-39,-10},
          {-20,-10},{-20,6},{58,6}},   color={0,0,127}));
  connect(pCon.y, rigMedPadCal1.p) annotation (Line(points={{-39,-70},{-10,-70},
          {-10,62},{58,62}}, color={0,0,127}));
  connect(TDryBulSupRam.y, rigMedPadCal3.TDryBulIn) annotation (Line(points={{41,-20},
          {50,-20},{50,-50},{58,-50}},      color={0,0,127}));
  connect(TWetBulSupCon.y, rigMedPadCal3.TWetBulIn) annotation (Line(points={{-39,90},
          {0,90},{0,-46},{58,-46}},         color={0,0,127}));
  connect(TDryBulSupCon.y, rigMedPadCal2.TDryBulIn) annotation (Line(points={{-39,50},
          {10,50},{10,10},{58,10}},     color={0,0,127}));
  connect(masfloCon.y, rigMedPadCal3.m_flow) annotation (Line(points={{-39,-10},
          {-20,-10},{-20,-54},{58,-54}}, color={0,0,127}));
  connect(pCon.y, rigMedPadCal2.p) annotation (Line(points={{-39,-70},{-10,-70},
          {-10,2},{58,2}},   color={0,0,127}));
  connect(pCon.y, rigMedPadCal3.p) annotation (Line(points={{-39,-70},{-10,-70},
          {-10,-58},{58,-58}}, color={0,0,127}));
  connect(wetModCon.y, rigMedPadCal1.wetMod) annotation (Line(points={{-78,110},
          {10,110},{10,78},{58,78}},   color={255,0,255}));
  connect(wetModCon.y, rigMedPadCal2.wetMod) annotation (Line(points={{-78,110},
          {-70,110},{-70,18},{58,18}},   color={255,0,255}));
  connect(wetModCon.y, rigMedPadCal3.wetMod) annotation (Line(points={{-78,110},
          {-70,110},{-70,-42},{58,-42}},   color={255,0,255}));
  connect(TDryBulSupCon.y, rigMedPadCal4.TDryBulIn) annotation (Line(points={{-39,50},
          {10,50},{10,-90},{58,-90}},       color={0,0,127}));
  connect(TWetBulSupCon.y, rigMedPadCal4.TWetBulIn) annotation (Line(points={{-39,90},
          {0,90},{0,-86},{58,-86}},         color={0,0,127}));
  connect(masfloCal4Con.y, rigMedPadCal4.m_flow) annotation (Line(points={{-39,-130},
          {-20,-130},{-20,-94},{58,-94}},   color={0,0,127}));
  connect(pCon.y, rigMedPadCal4.p) annotation (Line(points={{-39,-70},{-10,-70},
          {-10,-98},{58,-98}},   color={0,0,127}));
  connect(wetModPul.y, rigMedPadCal4.wetMod) annotation (Line(points={{-78,-110},
          {40,-110},{40,-82},{58,-82}},
                                      color={255,0,255}));

annotation (Documentation(info="<html>
<p>
This model implements a validation of the block
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation</a>
that applies the peformance curve to calculate the water mass flow rate from an
rigid media pad to the air stream.
</p>
<p>
This model considers four validation instances with:
</p>
<ul>
<li>
Time-varying inlet air dry bulb temperature <code>TDryBulIn</code>.
</li>
<li>
Time-varying inlet air wet bulb temperature <code>TWetBulIn</code>.
</li>
<li>
Time-varying inlet air mass flow rate <code>m_flow</code>.
</li>
<li>
Time-varying wet and dry operating modes using the boolean input <code>wetMod</code>.
</li>
</ul>
<p>
The pressure <code>p</code> is the atmospheric pressure for all four validation
instances. The first three instances operate with <code>wetMod = true</code>.
The fourth instance uses otherwise constant inputs, including an air mass flow
rate of <i>1</i> kg/s, and a pulse signal for <code>wetMod</code> with a period
of <i>40</i> s and a width of <i>0.5</i>.
It therefore operates in the wet mode for the first <i>20</i> s and in the dry
mode for the second <i>20</i> s of each period.
</p>
<p>
The plots generated by the validation scripts show that the mass of water vapour
added <code>mEvaWat_flow</code>, and hence the cooling rate, changes as follows.
</p>
<ul>
<li>
On plot 1, with constant values of <code>TWetBulIn</code>,
<code>TDryBulIn</code>, and <code>p</code>, an increasing <code>m_flow</code> leads
to decreasings in the saturation efficiency <code>eta</code> and <code>XiOut</code>.
Since <code>m_flow</code> is the dominant term in the equations, this leads to an
increase in <code>mEvaWat_flow</code>.
</li>
<li>
On plot 2, with constant values of <code>TDryBulIn</code>, <code>p</code>,
and <code>m_flow</code>, an increasing <code>TWetBulIn</code> leads to an increase
in <code>XiIn</code>. Based on the performance curve, <code>TDryBulOut</code> and
<code>XiOut</code> keep constant.This results in an increase of
<code>mEvaWat_flow</code>.
</li>
<li>
On plot 3, with constant values of <code>TWetBulIn</code>, <code>p</code>, and
<code>m_flow</code>, an increasing <code>TDryBulIn</code> leads to a decrease in
<code>XiIn</code>. Based on the performance curve, <code>TDryBulOut</code> and
<code>XiOut</code> keep constant. This results in an increase of
<code>mEvaWat_flow</code>.
</li>
<li>
On plot 4, <code>mEvaWat_flow</code> follows the psychrometric calculation when
<code>wetMod = true</code> and is exactly zero when <code>wetMod = false</code>.
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 20, 2026, by Weiping Huang:<br/>
Added validation of the wet and dry operating modes.
</li>
<li>
Semptember 14, 2023 by Cerrina Mouchref, Karthikeya Devaprasad, Lingzhe Wang:<br/>
First implementation.
</li>
</ul>
</html>"),
experiment(
    StopTime=60,
    Interval=1,
      Tolerance=1e-6),
    __Dymola_Commands(file=
          "modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/RigidMediaPads/BaseClasses/Validation/RigidMediaPadCalculation.mos"
        "Simulate and plot"),
    Diagram(coordinateSystem(extent={{-120,-160},{120,160}})),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}})));
end RigidMediaPadCalculation;
