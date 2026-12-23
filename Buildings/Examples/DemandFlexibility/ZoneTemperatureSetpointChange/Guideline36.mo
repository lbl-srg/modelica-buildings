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
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TUnoCooSet[numZon](each k(
      unit="K",
      displayUnit="degC") = 303.15) "Unoccupied cooling setpoint for zone air"
    annotation (Placement(transformation(extent={{-220,40},{-200,60}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TUnoHeaSet[numZon](each k(
      unit="K",
      displayUnit="degC") = 285.15) "Unoccupied heating setpoint for zone air"
    annotation (Placement(transformation(extent={{-180,60},{-160,80}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable           tabDemFleMod(
    table=[0,1; 5,5; 6,2; 8,3; 9.5,1; 15,5; 16,2; 18,3; 19.5,1; 24,1],
    timeScale=3600,
    period=86400)
    "A table of demand flexibility modes that repeat every day"
    annotation (Placement(transformation(extent={{-340,-100},{-320,-80}})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller setChaConCoo(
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
    annotation (Placement(transformation(extent={{-220,-108},{-200,-72}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay delTZonSetCoo[numZon](samplePeriod=fill(
        10, numZon), y_start=fill(273.15 + 24, numZon))
    "Emulates an external zone temperature setpoint controller that has a small delay of setpoint change after a new setpoint is received; used for cooling"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-150,-90})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller setChaConHea(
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
    annotation (Placement(transformation(extent={{-220,-28},{-200,8}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay delTZonSetHea[numZon](samplePeriod=fill(
        10, numZon), y_start=fill(273.15 + 20, numZon))
    "Emulates an external zone temperature setpoint controller that has a small delay of setpoint change after a new setpoint is received; used for heating"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-150,-10})));
  Modelica.Blocks.Sources.RealExpression TDisAir[numZon](y=hvac.VAVBox.TSup)
    "Discharge air temperature of the VAV boxes"
    annotation (Placement(transformation(extent={{-520,100},{-500,120}})));
  Modelica.Blocks.Sources.RealExpression TSupAir(y=hvac.TSup.T)
    "AHU supply air temperature"
    annotation (Placement(transformation(extent={{-520,70},{-500,90}})));
  Modelica.Blocks.Sources.RealExpression uValReh[numZon](y=hvac.VAVBox.yVal_actual)
    "Reheat valve position of the VAV boxes"
    annotation (Placement(transformation(extent={{-520,40},{-500,60}})));
  Modelica.Blocks.Sources.RealExpression VDis_flow[numZon](y=hvac.VAVBox.VSup_flow)
    "Measured discharge airflow rate of the VAV boxes"
    annotation (Placement(transformation(extent={{-520,10},{-500,30}})));
  Modelica.Blocks.Sources.RealExpression VDisSet_flow[numZon](y=hvac.conVAV.VSet_flow)
    "Discharge airflow rate setpoint of the VAV boxes"
    annotation (Placement(transformation(extent={{-520,-20},{-500,0}})));
  Modelica.Blocks.Sources.RealExpression THeaSet[numZon](y=hvac.conVAV.THeaSet)
    "Zone heating temperature setpoint used by the VAV box controllers"
    annotation (Placement(transformation(extent={{-520,-50},{-500,-30}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant exeZon[numZon](
    each final k=false)
    "No zone is exempt from the setpoint limit checks of the rogue zone detection"
    annotation (Placement(transformation(extent={{-520,-80},{-500,-60}})));
  Modelica.Blocks.Sources.RealExpression TCooSet[numZon](y=hvac.conVAV.TCooSet)
    "Zone cooling temperature setpoint used by the VAV box controllers"
    annotation (Placement(transformation(extent={{-520,-110},{-500,-90}})));
  Modelica.Blocks.Sources.RealExpression TZon[numZon](y=flo.TRooAir)
    "Zone air temperature"
    annotation (Placement(transformation(extent={{-420,70},{-400,90}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant staZon[numZon](
    each final k=false)
    "No zone is starved"
    annotation (Placement(transformation(extent={{-420,-30},{-400,-10}})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneHeating rogZonHea(
    final nZon=numZon)
    "Rogue zone detection for heating"
    annotation (Placement(transformation(extent={{-420,6},{-400,34}})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneCooling rogZonCoo(
    final nZon=numZon)
    "Rogue zone detection for cooling"
    annotation (Placement(transformation(extent={{-420,-94},{-400,-66}})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.Qualification quaHea(
    final nZon=numZon,
    TZonMin=fill(289.15, numZon),
    TZonHys=0.1,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating)
    "Zone qualification check for the heating setpoint change"
    annotation (Placement(transformation(extent={{-340,-10},{-320,10}})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.Qualification quaCoo(
    final nZon=numZon,
    TZonMax=fill(301.15, numZon),
    TZonHys=0.1,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling)
    "Zone qualification check for the cooling setpoint change"
    annotation (Placement(transformation(extent={{-340,-70},{-320,-50}})));
  Modelica.Blocks.Sources.RealExpression QHeaTot_flow(y=QHeaCoi_flow.y +
        QHeaTer_flow.y) "Total heat flow"
    annotation (Placement(transformation(extent={{80,-120},{100,-100}})));
  Modelica.Blocks.Sources.RealExpression QHeaCoi_flow(y=hvac.heaCoi.Q2_flow)
    "Heat flow at the heating coil (positive during normal heating when heat leaves the heating coil and enters the air stream)"
    annotation (Placement(transformation(extent={{-80,-120},{-60,-100}})));
  Modelica.Blocks.Sources.RealExpression QCooCoi_flow(y=hvac.cooCoi.Q2_flow)
    "Heat flow at the cooling coil (negative during normal cooling when heat leaves the air stream and enters the cooling coil)"
    annotation (Placement(transformation(extent={{-20,-120},{0,-100}})));
  Modelica.Blocks.Sources.RealExpression QHeaTer_flow(y=hvac.VAVBox[1].terHea.Q2_flow
         + hvac.VAVBox[2].terHea.Q2_flow + hvac.VAVBox[3].terHea.Q2_flow + hvac.VAVBox[
        4].terHea.Q2_flow + hvac.VAVBox[5].terHea.Q2_flow)
    "Heat flow at the heating units of all terminal boxes combined (positive during normal heating when heat leaves the heating units of terminal boxes and enters the air stream)"
    annotation (Placement(transformation(extent={{40,-120},{60,-100}})));
  Modelica.Blocks.Sources.RealExpression COPHeaCoi(y=(weaDat.weaBus.TDryBul - 273.15)
        *0.05 + 3)
    "The coefficient of performance of the heating equipment, such as a heat pump, that serves the heating coil "
    annotation (Placement(transformation(extent={{-80,-140},{-60,-120}})));
  Modelica.Blocks.Sources.RealExpression COPCooCoi(y=-(weaDat.weaBus.TDryBul - 273.15)
        *0.05 + 4.5)
    "The coefficient of performance of the cooling equipment, such as a chiller, that serves the cooling coil "
    annotation (Placement(transformation(extent={{-20,-140},{0,-120}})));
  Modelica.Blocks.Sources.RealExpression COPHeaTer(y=(weaDat.weaBus.TDryBul - 273.15)
        *0.05 + 2.5)
    "The coefficient of performance of the heating equipment, such as a heat pump, that serves the heating units inside the terminal boxes"
    annotation (Placement(transformation(extent={{40,-140},{60,-120}})));
  Modelica.Blocks.Sources.RealExpression PEleHeaCoi(y=max(QHeaCoi_flow.y/
        COPHeaCoi.y, 0))
    "The electricity consumption of the heating equipment, such as a heat pump, that serves the heating coil "
    annotation (Placement(transformation(extent={{-80,-160},{-60,-140}})));
  Modelica.Blocks.Sources.RealExpression PEleCooCoi(y=max(-QCooCoi_flow.y/
        COPCooCoi.y, 0))
    "The electricity consumption of the cooling equipment, such as a chiller, that serves the cooling coil "
    annotation (Placement(transformation(extent={{-20,-160},{0,-140}})));
  Modelica.Blocks.Sources.RealExpression PEleHeaTer(y=max(QHeaTer_flow.y/
        COPHeaTer.y, 0))
    "The electricity consumption of the heating equipment, such as a heat pump, that serves the heating units inside the terminal boxes"
    annotation (Placement(transformation(extent={{40,-160},{60,-140}})));
  Modelica.Blocks.Sources.RealExpression PEleHeaTot(y=PEleHeaCoi.y + PEleHeaTer.y)
    "Total heating electricity consumption"
    annotation (Placement(transformation(extent={{80,-140},{100,-120}})));
  Modelica.Blocks.Sources.RealExpression PEleTot(y=PEleHeaTot.y + PEleCooCoi.y)
    "Total electricity consumption from both heating and cooling"
    annotation (Placement(transformation(extent={{80,-160},{100,-140}})));
equation
  connect(TUnoHeaSet.y, hvac.TUnoHeaSet) annotation (Line(points={{-158,70},{-100,
          70},{-100,-0.222222},{-51.5,-0.222222}},     color={0,0,127}));
  connect(TUnoCooSet.y, hvac.TUnoCooSet) annotation (Line(points={{-198,50},{-110,
          50},{-110,-8.55556},{-51.5,-8.55556}},       color={0,0,127}));
  connect(tabDemFleMod.y[1], setChaConCoo.demFleMod) annotation (Line(points={{-318,
          -90},{-280,-90},{-280,-105.429},{-222,-105.429}},      color={255,127,
          0}));
  connect(delTZonSetCoo.y, setChaConCoo.TCurZonSet) annotation (Line(points={{-138,
          -90},{-130,-90},{-130,-120},{-250,-120},{-250,-100.286},{-222,-100.286}},
                      color={0,0,127}));
  connect(setChaConCoo.TComZonSet, delTZonSetCoo.u)
    annotation (Line(points={{-198,-90},{-162,-90}},   color={0,0,127}));
  connect(delTZonSetHea.y, setChaConHea.TCurZonSet) annotation (Line(points={{-138,
          -10},{-130,-10},{-130,-40},{-240,-40},{-240,-20.2857},{-222,-20.2857}},
                      color={0,0,127}));
  connect(setChaConHea.TComZonSet, delTZonSetHea.u)
    annotation (Line(points={{-198,-10},{-162,-10}}, color={0,0,127}));
  connect(delTZonSetHea.y, hvac.TOccHeaSet) annotation (Line(points={{-138,-10},
          {-120,-10},{-120,-17.1667},{-51.5,-17.1667}}, color={0,0,127}));
  connect(delTZonSetCoo.y, hvac.TOccCooSet) annotation (Line(points={{-138,-90},
          {-120,-90},{-120,-25.2222},{-51.5,-25.2222}}, color={0,0,127}));
  connect(tabDemFleMod.y[1], setChaConHea.demFleMod) annotation (Line(points={{-318,
          -90},{-280,-90},{-280,-25.4286},{-222,-25.4286}},      color={255,127,
          0}));
  connect(TDisAir.y, rogZonHea.TDisAir)
    annotation (Line(points={{-499,110},{-488,110},{-488,32},{-422,32}},
      color={0,0,127}));
  connect(TDisAir.y, rogZonCoo.TDisAir)
    annotation (Line(points={{-499,110},{-488,110},{-488,-68},{-422,-68}},
      color={0,0,127}));
  connect(TSupAir.y, rogZonHea.TSupAir)
    annotation (Line(points={{-499,80},{-480,80},{-480,28},{-422,28}},
      color={0,0,127}));
  connect(TSupAir.y, rogZonCoo.TSupAir)
    annotation (Line(points={{-499,80},{-480,80},{-480,-72},{-422,-72}},
      color={0,0,127}));
  connect(uValReh.y, rogZonHea.uVal)
    annotation (Line(points={{-499,50},{-472,50},{-472,24},{-422,24}},
      color={0,0,127}));
  connect(uValReh.y, rogZonCoo.uVal)
    annotation (Line(points={{-499,50},{-472,50},{-472,-76},{-422,-76}},
      color={0,0,127}));
  connect(VDis_flow.y, rogZonHea.VDis_flow)
    annotation (Line(points={{-499,20},{-422,20}}, color={0,0,127}));
  connect(VDis_flow.y, rogZonCoo.VDis_flow)
    annotation (Line(points={{-499,20},{-464,20},{-464,-80},{-422,-80}},
      color={0,0,127}));
  connect(VDisSet_flow.y, rogZonHea.VDisSet_flow)
    annotation (Line(points={{-499,-10},{-456,-10},{-456,16},{-422,16}},
      color={0,0,127}));
  connect(VDisSet_flow.y, rogZonCoo.VDisSet_flow)
    annotation (Line(points={{-499,-10},{-456,-10},{-456,-84},{-422,-84}},
      color={0,0,127}));
  connect(THeaSet.y, rogZonHea.THeaSet)
    annotation (Line(points={{-499,-40},{-448,-40},{-448,12},{-422,12}},
      color={0,0,127}));
  connect(TCooSet.y, rogZonCoo.TCooSet)
    annotation (Line(points={{-499,-100},{-448,-100},{-448,-88},{-422,-88}},
      color={0,0,127}));
  connect(exeZon.y, rogZonHea.uExe)
    annotation (Line(points={{-498,-70},{-440,-70},{-440,8},{-422,8}},
      color={255,0,255}));
  connect(exeZon.y, rogZonCoo.uExe)
    annotation (Line(points={{-498,-70},{-440,-70},{-440,-92},{-422,-92}},
      color={255,0,255}));
  connect(TZon.y, quaHea.TZon)
    annotation (Line(points={{-399,80},{-360,80},{-360,6},{-342,6}},
      color={0,0,127}));
  connect(staZon.y, quaHea.uStaZon)
    annotation (Line(points={{-398,-20},{-370,-20},{-370,0},{-342,0}},
      color={255,0,255}));
  connect(rogZonHea.yRogZon, quaHea.uRogZon)
    annotation (Line(points={{-398,20},{-380,20},{-380,-6},{-342,-6}},
      color={255,0,255}));
  connect(TZon.y, quaCoo.TZon)
    annotation (Line(points={{-399,80},{-360,80},{-360,-54},{-342,-54}},
      color={0,0,127}));
  connect(staZon.y, quaCoo.uStaZon)
    annotation (Line(points={{-398,-20},{-370,-20},{-370,-60},{-342,-60}},
      color={255,0,255}));
  connect(rogZonCoo.yRogZon, quaCoo.uRogZon)
    annotation (Line(points={{-398,-80},{-380,-80},{-380,-66},{-342,-66}},
      color={255,0,255}));
  connect(quaHea.yQua, setChaConHea.uQua)
    annotation (Line(points={{-318,0},{-270,0},{-270,0.285714},{-222,0.285714}},
      color={255,0,255}));
  connect(quaCoo.yQua, setChaConCoo.uQua)
    annotation (Line(points={{-318,-60},{-270,-60},{-270,-79.7143},{-222,-79.7143}},
      color={255,0,255}));
  connect(flo.TRooAir, setChaConHea.TCurZon) annotation (Line(points={{91.5217,60},
          {96,60},{96,92},{-260,92},{-260,-15.1429},{-222,-15.1429}}, color={0,0,
          127}));
  connect(flo.TRooAir, setChaConCoo.TCurZon) annotation (Line(points={{91.5217,60},
          {96,60},{96,92},{-260,92},{-260,-95.1429},{-222,-95.1429}}, color={0,0,
          127}));
  connect(hvac.yGroOcc, setChaConHea.occSta) annotation (Line(points={{47.5,-19.6667},
          {100,-19.6667},{100,100},{-250,100},{-250,5.42857},{-222,5.42857}},
        color={255,0,255}));
  connect(hvac.yGroOcc, setChaConCoo.occSta) annotation (Line(points={{47.5,-19.6667},
          {100,-19.6667},{100,100},{-250,100},{-250,-74.5714},{-222,-74.5714}},
        color={255,0,255}));
  annotation (
    Documentation(info="<html>
<p>
This model demonstrates the closed-loop interaction between two zone temperature
setpoint change controllers, an air-side HVAC system, and a five-zone building.
The air-side system and building are based on
<a href=\"modelica://Buildings.Examples.VAVReheat.Guideline36\">
Buildings.Examples.VAVReheat.Guideline36</a>.
This documentation therefore focuses on the additional demand flexibility
controls and their connections to the HVAC system and building.
</p>
<h4>Zone setpoint controllers and feedback</h4>
<p>
The heating controller <code>setChaConHea</code> and cooling controller
<code>setChaConCoo</code>, both instances of
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller</a>,
adjust the occupied heating and cooling setpoints of all five zones. Measured zone
air temperatures from the building and the zone-group occupancy signal from the
Guideline&nbsp;36 controls are returned to both controllers. Because <code>occStaInt = true</code>, these
controllers adjust setpoints only when the zone group is occupied. The
unoccupied heating and cooling setpoints remain fixed at 12&nbsp;&deg;C and
30&nbsp;&deg;C, respectively.
</p>
<p>
The commanded setpoints pass through the unit delays <code>delTZonSetHea</code> and
<code>delTZonSetCoo</code>, which have a sampling period of 10&nbsp;s and emulate
external zone setpoint controllers. The delayed setpoints are sent to the HVAC
inputs <code>hvac.TOccHeaSet</code> and <code>hvac.TOccCooSet</code>. They are also
returned to the demand flexibility controllers as the current setpoint feedback
<code>TCurZonSet</code>, which closes the feedback paths. A zone can only be
adjusted if it is qualified, as described below, and if it also meets the
occupancy, temperature-difference, prioritization, and setpoint-limit conditions
of the controllers.
</p>
<h4>Rogue zone detection and zone qualification</h4>
<p>
The qualification input <code>uQua</code> of each controller is determined from
the simulated conditions of the HVAC system and the building, separately for
heating and cooling:
</p>
<ul>
<li>
For the heating setpoints, <code>rogZonHea</code>, an instance of
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneHeating\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneHeating</a>,
flags a zone as rogue if its reheat valve is open but the VAV box provides no
heating, if its discharge airflow deviates from the setpoint, or if its heating
setpoint is too high.
</li>
<li>
For the cooling setpoints, <code>rogZonCoo</code>, an instance of
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneCooling\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneCooling</a>,
flags a zone as rogue if its reheat valve is leaky, if its discharge airflow
deviates from the setpoint, or if its cooling setpoint is too low.
</li>
<li>
The rogue zone flags are sent to <code>quaHea</code> and <code>quaCoo</code>,
both instances of
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.Qualification\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.Qualification</a>.
A zone is qualified if it is neither rogue nor starved, and if its air temperature
is above 16&nbsp;&deg;C for heating or below 28&nbsp;&deg;C for cooling. These
limits are equal to the load-shed target setpoints, and a hysteresis of
0.1&nbsp;K is applied to them.
</li>
</ul>
<p>
The inputs of these blocks are obtained as follows:
</p>
<table summary=\"summary\" border=\"1\">
<tr><th>Input</th><th>Source</th></tr>
<tr><td>VAV box discharge air temperature</td>
<td><code>hvac.VAVBox.TSup</code></td></tr>
<tr><td>AHU supply air temperature</td>
<td><code>hvac.TSup.T</code></td></tr>
<tr><td>Reheat valve position</td>
<td><code>hvac.VAVBox.yVal_actual</code></td></tr>
<tr><td>Measured VAV box discharge airflow</td>
<td><code>hvac.VAVBox.VSup_flow</code></td></tr>
<tr><td>VAV box discharge airflow setpoint</td>
<td><code>hvac.conVAV.VSet_flow</code></td></tr>
<tr><td>Zone heating temperature setpoint</td>
<td><code>hvac.conVAV.THeaSet</code></td></tr>
<tr><td>Zone cooling temperature setpoint</td>
<td><code>hvac.conVAV.TCooSet</code></td></tr>
<tr><td>Zone air temperature</td>
<td><code>flo.TRooAir</code></td></tr>
<tr><td>Starved zone flag</td>
<td>Constant <code>false</code></td></tr>
<tr><td>Exemption from the setpoint limit checks</td>
<td>Constant <code>false</code></td></tr>
</table>
<p>
The zone heating and cooling setpoints in this table are the active setpoints
used by the VAV box controllers, which are the unoccupied setpoints when the zone
group is unoccupied.
</p>
<p>
A change of the setpoints received by the HVAC system immediately affects the
airflow setpoint and the reheat valve position, and thereby the rogue zone and
qualification flags. Because the HVAC system receives the setpoints through the unit
delays, there is no algebraic loop, and each setpoint change is based on the
qualification determined before that change.
</p>
<p>
A zone that is not qualified holds its current setpoint during preheating, load
shed, and load rebound. This occurs, for example, after the HVAC system starts or
when a changed airflow setpoint has not yet been reached: the airflow then deviates
from its setpoint, and the zone is temporarily treated as rogue until the airflow
recovers.
</p>
<h4>Scheduled setpoint adjustments</h4>
<p>
A daily schedule requests preheating from 5:00 to 6:00 and from 15:00 to 16:00,
load shed from 6:00 to 8:00 and from 16:00 to 18:00, and load rebound from 8:00
to 9:30 and from 18:00 to 19:30. Default operation is requested at other times.
The early preheating request does not directly increase the occupied heating
setpoint because occupancy does not start until 6:00. During the afternoon
preheating, the zones are occupied, and the heating setpoint is raised toward
21.5&nbsp;&deg;C in 0.5&nbsp;K steps.
</p>
<p>
Both controllers use control Variant&nbsp;2 and make incremental changes every
300&nbsp;s without using a building electricity demand target. The default
heating and cooling setpoints are 20&nbsp;&deg;C and 24&nbsp;&deg;C,
respectively. During load shed, the heating setpoint is lowered toward
16&nbsp;&deg;C and the cooling setpoint is raised toward 28&nbsp;&deg;C, in
0.5&nbsp;K steps. This widens the zone temperature deadband and reduces heating
and cooling demand. During load rebound, the setpoints move back toward their
default values in 0.5&nbsp;K steps; in default mode, they return directly to
those values. With <code>nSel = 1</code>, each controller selects one eligible
zone for adjustment at a time, prioritizing the zone whose measured temperature
is closest to its delayed setpoint.
</p>
<h4>Interaction with the HVAC system and building</h4>
<p>
The Guideline&nbsp;36 operation-mode logic selects between the occupied
setpoints from the demand flexibility controllers and the fixed unoccupied
setpoints. During occupied operation, the adjusted setpoints change the terminal
unit requests for airflow and reheat. The resulting zone temperature and static
pressure reset requests also influence the AHU supply fan and coil controls.
The HVAC response changes the delivered heating and cooling, the zone air
temperatures, and consequently the signals used by the rogue zone detection, the
zone qualification, and the demand flexibility controllers for subsequent
eligibility and prioritization decisions.
</p>
<p>
The model calculates heating, cooling, and total electricity use so that the
system response can be evaluated. These calculated electricity demands are for
postprocessing and do not affect the setpoint changes in Variant&nbsp;2.
</p>
</html>", revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang:<br/>
Replaced the constant zone qualification flags with rogue zone detection and zone
qualification blocks that use signals from the HVAC system and the building, and
connected the delayed zone temperature setpoints to the HVAC system.
</li>
<li>
December 09, 2026, by Weiping Huang:<br/>
Copied the model from
<a href=\"modelica://Buildings.Examples.VAVReheat.Guideline36\">
Buildings.Examples.VAVReheat.Guideline36</a> and added two zone temperature setpoint
change controllers for the closed-loop simulation.
</li>
</ul>
</html>"),
    __Dymola_Commands(file=
          "modelica://Buildings/Resources/Scripts/Dymola/Examples/DemandFlexibility/ZoneTemperatureSetpointChange/Guideline36.mos"
        "Simulate and plot"),
    experiment(
      StartTime=0,
      StopTime=86400,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}})),
    Diagram(coordinateSystem(extent={{-540,-160},{120,120}})));
end Guideline36;
