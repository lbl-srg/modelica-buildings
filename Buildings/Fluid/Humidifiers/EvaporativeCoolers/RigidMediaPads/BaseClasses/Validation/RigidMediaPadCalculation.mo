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
This model validates
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation</a>.
</p>
<p>
The validation considers the following cases:
</p>
<ul>
<li>
Wet mode with time-varying inlet air mass flow rate.
</li>
<li>
Wet mode with time-varying inlet air wet-bulb temperature.
</li>
<li>
Wet mode with time-varying inlet air dry-bulb temperature.
</li>
<li>
Switching between the wet mode and the dry mode with constant inlet air conditions.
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
