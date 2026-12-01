within Buildings.Examples.DemandFlexibility.ZoneTemperatureSetpointChange;
model Guideline36
  "Variable air volume flow system with terminal reheat and five thermal zones"
  extends Modelica.Icons.Example;
  extends Buildings.Examples.VAVReheat.BaseClasses.HVACBuilding(
    mCor_flow_nominal=ACHCor*VRooCor*conv,
    mSou_flow_nominal=ACHSou*VRooSou*conv,
    mEas_flow_nominal=ACHEas*VRooEas*conv,
    mNor_flow_nominal=ACHNor*VRooNor*conv,
    mWes_flow_nominal=ACHWes*VRooWes*conv,
    redeclare BaseClasses.Guideline36                              hvac,
    redeclare Buildings.Examples.VAVReheat.BaseClasses.Floor flo(sampleModel=
      true));

  constant Integer numZon(min=2)=5 "Total number of served VAV boxes";
  parameter Real ACHCor(final unit="1/h")=6
    "Design air change per hour core";
  parameter Real ACHSou(final unit="1/h")=6
    "Design air change per hour south";
  parameter Real ACHEas(final unit="1/h")=9
    "Design air change per hour east";
  parameter Real ACHNor(final unit="1/h")=6
    "Design air change per hour north";
  parameter Real ACHWes(final unit="1/h")=7
    "Design air change per hour west";
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TOccCooSet[numZon](each k(
      unit="K",
      displayUnit="degC") = 297.15) "Occupied cooling setpoint for zone air"
    annotation (Placement(transformation(extent={{-260,-40},{-240,-20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TOccHeaSet[numZon](each k(
      unit="K",
      displayUnit="degC") = 293.15) "Occupied heating setpoint for zone air"
    annotation (Placement(transformation(extent={{-260,0},{-240,20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TUnoCooSet[numZon](each k(
      unit="K",
      displayUnit="degC") = 303.15) "Unoccupied cooling setpoint for zone air"
    annotation (Placement(transformation(extent={{-180,-40},{-160,-20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TUnoHeaSet[numZon](each k(
      unit="K",
      displayUnit="degC") = 285.15) "Unoccupied heating setpoint for zone air"
    annotation (Placement(transformation(extent={{-180,-10},{-160,10}})));
  Controls.OBC.CDL.Integers.Sources.TimeTable           tabDemFleMod(
    table=[0,1; 14,0; 16,2; 21,3; 23,1; 24,1],
    timeScale=3600,
    period=86400)
    "A table of demand flexibility modes that repeat every day"
    annotation (Placement(transformation(extent={{-340,-80},{-320,-60}})));
  Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller setChaConCoo(
    dTPre=0.5,
    dTShe=0.5,
    dTReb=0.5,
    dTSheThr=0.5,
    setChaWaiTim=300,
    TPreTarSet=fill(295.65, numZon),
    TSheTarSet=fill(301.15, numZon),
    TDefSet=fill(297.15, numZon),
    occStaInt=true,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling,
    nZon=numZon,
    nSel=1,
    zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_2)
    "A zone temperature setpoint change controller for cooling"
    annotation (Placement(transformation(extent={{-220,-188},{-200,-152}})));
  Controls.OBC.CDL.Discrete.UnitDelay delTZonSetCoo[numZon](samplePeriod=fill(
        10, numZon), y_start=fill(273.15 + 20, numZon))
    "Emulates an external zone temperature setpoint controller that has a small delay of setpoint change after a new setpoint is received; used for cooling"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-150,-170})));
  Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller setChaConHea(
    dTPre=0.5,
    dTShe=0.5,
    dTReb=0.5,
    dTSheThr=0.5,
    setChaWaiTim=300,
    TPreTarSet=fill(294.65, numZon),
    TSheTarSet=fill(289.15, numZon),
    TDefSet=fill(293.15, numZon),
    occStaInt=true,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating,
    nZon=numZon,
    nSel=1,
    zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_2)
    "A zone temperature setpoint change controller for heating"
    annotation (Placement(transformation(extent={{-220,-108},{-200,-72}})));
  Controls.OBC.CDL.Discrete.UnitDelay delTZonSetHea[numZon](samplePeriod=fill(
        10, numZon), y_start=fill(273.15 + 20, numZon))
    "Emulates an external zone temperature setpoint controller that has a small delay of setpoint change after a new setpoint is received; used for heating"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-150,-90})));
equation
  connect(TUnoHeaSet.y, hvac.TUnoHeaSet) annotation (Line(points={{-158,0},{
          -140,0},{-140,-0.222222},{-51.5,-0.222222}}, color={0,0,127}));
  connect(TUnoCooSet.y, hvac.TUnoCooSet) annotation (Line(points={{-158,-30},{
          -140,-30},{-140,-8.55556},{-51.5,-8.55556}}, color={0,0,127}));
  connect(tabDemFleMod.y[1], setChaConCoo.demFleMod) annotation (Line(points={{
          -318,-70},{-260,-70},{-260,-185.429},{-222,-185.429}}, color={255,127,
          0}));
  connect(delTZonSetCoo.y, setChaConCoo.TCurZonSet) annotation (Line(points={{
          -138,-170},{-120,-170},{-120,-200},{-240,-200},{-240,-180.286},{-222,
          -180.286}}, color={0,0,127}));
  connect(setChaConCoo.TComZonSet, delTZonSetCoo.u)
    annotation (Line(points={{-198,-170},{-162,-170}}, color={0,0,127}));
  connect(delTZonSetHea.y, setChaConHea.TCurZonSet) annotation (Line(points={{
          -138,-90},{-120,-90},{-120,-120},{-240,-120},{-240,-100.286},{-222,
          -100.286}}, color={0,0,127}));
  connect(setChaConHea.TComZonSet, delTZonSetHea.u)
    annotation (Line(points={{-198,-90},{-162,-90}}, color={0,0,127}));
  connect(setChaConHea.TComZonSet, hvac.TOccHeaSet) annotation (Line(points={{
          -198,-90},{-180,-90},{-180,-60},{-120,-60},{-120,-17.1667},{-51.5,
          -17.1667}}, color={0,0,127}));
  connect(setChaConCoo.TComZonSet, hvac.TOccCooSet) annotation (Line(points={{
          -198,-170},{-180,-170},{-180,-140},{-100,-140},{-100,-25.2222},{-51.5,
          -25.2222}}, color={0,0,127}));
  connect(tabDemFleMod.y[1], setChaConHea.demFleMod) annotation (Line(points={{
          -318,-70},{-260,-70},{-260,-105.429},{-222,-105.429}}, color={255,127,
          0}));
  annotation (
    Documentation(info="<html>
<p>
This model consist of an HVAC system, a building envelope model and a model
for air flow through building leakage and through open doors.
</p>
<p>
The HVAC system is a variable air volume (VAV) flow system with economizer
and a heating and cooling coil in the air handler unit. There is also a
reheat coil and an air damper in each of the five zone inlet branches.
</p>
<p>
See the model
<a href=\"modelica://Buildings.Examples.VAVReheat.BaseClasses.PartialHVAC\">
Buildings.Examples.VAVReheat.BaseClasses.PartialHVAC</a>
for a description of the HVAC system,
and see the model
<a href=\"modelica://Buildings.Examples.VAVReheat.BaseClasses.Floor\">
Buildings.Examples.VAVReheat.BaseClasses.Floor</a>
for a description of the building envelope.
</p>
<p>
The control is based on ASHRAE Guideline 36, and implemented
using the sequences from the library
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36\">
Buildings.Controls.OBC.ASHRAE.G36</a> for
multi-zone VAV systems with economizer. The schematic diagram of the HVAC and control
sequence is shown in the figure below.
</p>
<p align=\"center\">
<img alt=\"image\" src=\"modelica://Buildings/Resources/Images/Examples/VAVReheat/vavControlSchematics.png\" border=\"1\"/>
</p>
<p>
A similar model but with a different control sequence can be found in
<a href=\"modelica://Buildings.Examples.VAVReheat.ASHRAE2006\">
Buildings.Examples.VAVReheat.ASHRAE2006</a>.
Note that this model, because of the frequent time sampling,
has longer computing time than
<a href=\"modelica://Buildings.Examples.VAVReheat.ASHRAE2006\">
Buildings.Examples.VAVReheat.ASHRAE2006</a>.
The reason is that the time integrator cannot make large steps
because it needs to set a time step each time the control samples
its input.
</p>
</html>", revisions="<html>
<ul>
<li>
May 31, 2022, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"),
    __Dymola_Commands(file=
          "modelica://Buildings/Resources/Scripts/Dymola/Examples/VAVReheat/Guideline36.mos"
        "Simulate and plot"),
    experiment(StopTime=172800, Tolerance=1e-06),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}})));
end Guideline36;
