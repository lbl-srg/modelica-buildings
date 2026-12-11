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
        10, numZon), y_start=fill(273.15 + 20, numZon))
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
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant zonQuaFla[numZon](k=fill(true,
        numZon)) "Zone qualification flag"
    annotation (Placement(transformation(extent={{-340,-20},{-320,0}})));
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
  connect(setChaConHea.TComZonSet, hvac.TOccHeaSet) annotation (Line(points={{-198,
          -10},{-180,-10},{-180,20},{-120,20},{-120,-17.1667},{-51.5,-17.1667}},
                      color={0,0,127}));
  connect(setChaConCoo.TComZonSet, hvac.TOccCooSet) annotation (Line(points={{-198,
          -90},{-180,-90},{-180,-60},{-100,-60},{-100,-25.2222},{-51.5,-25.2222}},
                      color={0,0,127}));
  connect(tabDemFleMod.y[1], setChaConHea.demFleMod) annotation (Line(points={{-318,
          -90},{-280,-90},{-280,-25.4286},{-222,-25.4286}},      color={255,127,
          0}));
  connect(zonQuaFla.y, setChaConHea.uQua) annotation (Line(points={{-318,-10},{-300,
          -10},{-300,0.285714},{-222,0.285714}}, color={255,0,255}));
  connect(zonQuaFla.y, setChaConCoo.uQua) annotation (Line(points={{-318,-10},{-300,
          -10},{-300,-79.7143},{-222,-79.7143}}, color={255,0,255}));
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
This model applies two zone temperature setpoint change controllers to an HVAC
system that serves a building, in order to validate the close-loop zone temperature
setpoint control for demand flexibility.
</p>
<p>
The two zone temperature setpoint change controllers control the occupied zone
heating temperature setpoint and the occupied zone cooling temperature setpoint,
respectively. The HVAC system opereates through the ASHRAE Guideline 36 control
sequences.
</p>
<p>
Note that even though the zone temperature setpoint change controllers call for
pre-heating between 5 am - 6 am, the occupied zone heating setpoint does not
increase because the occupied period of the building only starts at 6 am. 
</p>
</html>", revisions="<html>
<ul>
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
    Diagram(coordinateSystem(extent={{-360,-160},{120,120}})));
end Guideline36;
