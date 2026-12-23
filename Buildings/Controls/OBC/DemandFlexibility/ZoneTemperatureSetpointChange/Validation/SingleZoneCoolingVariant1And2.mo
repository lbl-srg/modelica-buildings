within Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Validation;
model SingleZoneCoolingVariant1And2
  "Validation model for single-zone cooling temperature setpoint change with Variant 1 and 2"

  Buildings.Controls.OBC.CDL.Discrete.UnitDelay delTZonSetVar1(
    samplePeriod=10,
    y_start=273.15 + 20)
    "Emulates an external zone temperature setpoint controller that has a small delay of setpoint change after a new setpoint is received; used for Variant 1 of zone control"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=0,
      origin={90,50})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Pulse TDisAir(
    amplitude=5,
    width=0.5,
    period=172800,
    offset=286.15)
    "VAV box discharge air temperature, 5 K above the supply air temperature during the first day"
    annotation (Placement(transformation(extent={{-240,120},{-220,140}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TSupAir(
    k=286.15)
    "AHU supply air temperature"
    annotation (Placement(transformation(extent={{-240,80},{-220,100}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant uVal(
    k=0)
    "Reheat valve position"
    annotation (Placement(transformation(extent={{-240,40},{-220,60}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant VDis_flow(
    k=0.5)
    "Measured VAV box discharge airflow"
    annotation (Placement(transformation(extent={{-240,0},{-220,20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant VDisSet_flow(
    k=0.5)
    "VAV box discharge airflow setpoint"
    annotation (Placement(transformation(extent={{-240,-40},{-220,-20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TCooSet(
    k=297.15)
    "Zone cooling temperature setpoint"
    annotation (Placement(transformation(extent={{-240,-80},{-220,-60}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant uExe(
    k=false)
    "Cooling setpoint lower limit exemption"
    annotation (Placement(transformation(extent={{-240,-120},{-220,-100}})));
  Subsequences.RogueZoneCooling rogZonCoo(nZon=1)
    "Rogue zone detection for cooling"
    annotation (Placement(transformation(extent={{-120,76},{-100,104}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable tabDemFleMod(
    table=[0,1; 14,4; 16,2; 21,3; 23,1; 24,1],
    timeScale=3600,
    period=86400)
    "A table of demand flexibility modes that repeat every day"
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller setChaConCooVar1(
    dTSheThr=0.5,
    setChaWaiTim=300,
    TPreTarSet(each displayUnit="K") = fill(295.65, 1),
    TSheTarSet(each displayUnit="K") = fill(301.15, 1),
    TDefSet(each displayUnit="K") = fill(297.15, 1),
    occStaInt=true,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling,
    nZon=1,
    nSel=1,
    zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_1)
    "A zone temperature setpoint change controller for cooling under Variant 1 of zone control"
    annotation (Placement(transformation(extent={{40,32},{60,68}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.TimeTable tabTCurZon(table=[0,273.15
         + 18; 4,273.15 + 14; 5,273.15 + 14; 11,273.15 + 20; 16,273.15 + 22; 18,
        273.15 + 28.5; 19,273.15 + 29; 21,273.15 + 28; 22,273.15 + 22; 24,
        273.15 + 18],
    timeScale=3600)
    "A table of a current zone temperature profile that repeats every day"
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay delTZonSetVar2(
    samplePeriod=10,
    y_start=273.15 + 20)
    "Emulates an external zone temperature setpoint controller that has a small delay of setpoint change after a new setpoint is received; used for Variant 2 of zone control"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=0,
      origin={90,-90})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller setChaConCooVar2(
    dTPre=0.5,
    dTShe=0.5,
    dTReb=0.5,
    dTSheThr=0.5,
    setChaWaiTim=300,
    TPreTarSet(each displayUnit="K") = fill(295.65, 1),
    TSheTarSet(each displayUnit="K") = fill(301.15, 1),
    TDefSet(each displayUnit="K") = fill(297.15, 1),
    occStaInt=true,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling,
    nZon=1,
    nSel=1,
    zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_2)
    "A zone temperature setpoint change controller for cooling under Variant 2 of zone control"
    annotation (Placement(transformation(extent={{40,-108},{60,-72}})));
  Subsequences.Qualification qua(
    nZon=1,
    TZonMax(each displayUnit="K") = fill(301.15, 1),
    TZonHys=1,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling)
    "The zone qualification block"
    annotation (Placement(transformation(extent={{-40,100},{-20,120}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant staZonFla(k=false) "Starved zone flag"
    annotation (Placement(transformation(extent={{-120,120},{-100,140}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable occSta(
    table=[0,0; 7,1; 23,0; 24,0],
    timeScale=3600,
    period=86400) "Occupancy status"
    annotation (Placement(transformation(extent={{-80,60},{-60,80}})));
equation
  connect(TDisAir.y, rogZonCoo.TDisAir[1])
    annotation (Line(points={{-218,130},{-140,130},{-140,102},{-122,102}},
      color={0,0,127}));
  connect(TSupAir.y, rogZonCoo.TSupAir)
    annotation (Line(points={{-218,90},{-180,90},{-180,98},{-122,98}},
      color={0,0,127}));
  connect(uVal.y, rogZonCoo.uVal[1])
    annotation (Line(points={{-218,50},{-170,50},{-170,94},{-122,94}},
      color={0,0,127}));
  connect(VDis_flow.y, rogZonCoo.VDis_flow[1])
    annotation (Line(points={{-218,10},{-160,10},{-160,90},{-122,90}},
      color={0,0,127}));
  connect(VDisSet_flow.y, rogZonCoo.VDisSet_flow[1])
    annotation (Line(points={{-218,-30},{-150,-30},{-150,86},{-122,86}},
      color={0,0,127}));
  connect(TCooSet.y, rogZonCoo.TCooSet[1])
    annotation (Line(points={{-218,-70},{-140,-70},{-140,82},{-122,82}},
      color={0,0,127}));
  connect(uExe.y, rogZonCoo.uExe[1])
    annotation (Line(points={{-218,-110},{-130,-110},{-130,78},{-122,78}},
      color={255,0,255}));
  connect(tabDemFleMod.y[1], setChaConCooVar1.demFleMod)
    annotation (Line(points={{-58,-30},{-20,-30},{-20,34.5714},{38,34.5714}},
      color={255,127,0}));
  connect(tabTCurZon.y[1], setChaConCooVar1.TCurZon[1])
    annotation (Line(points={{-58,30},{-40,30},{-40,44.8571},{38,44.8571}},
                                                                  color={0,0,127}));
  connect(tabTCurZon.y[1], setChaConCooVar2.TCurZon[1])
    annotation (Line(points={{-58,30},{-40,30},{-40,-95.1429},{38,-95.1429}},
      color={0,0,127}));
  connect(tabDemFleMod.y[1], setChaConCooVar2.demFleMod)
    annotation (Line(points={{-58,-30},{-20,-30},{-20,-105.429},{38,-105.429}},
      color={255,127,0}));
  connect(setChaConCooVar1.TComZonSet[1], delTZonSetVar1.u)
    annotation (Line(points={{62,50},{78,50}}, color={0,0,127}));
  connect(setChaConCooVar2.TComZonSet[1], delTZonSetVar2.u)
    annotation (Line(points={{62,-90},{78,-90}}, color={0,0,127}));
  connect(delTZonSetVar1.y, setChaConCooVar1.TCurZonSet[1]) annotation (Line(
        points={{102,50},{120,50},{120,20},{20,20},{20,39.7143},{38,39.7143}},
                                                                      color={0,0,
          127}));
  connect(delTZonSetVar2.y, setChaConCooVar2.TCurZonSet[1]) annotation (Line(
        points={{102,-90},{120,-90},{120,-120},{20,-120},{20,-100.286},{38,
          -100.286}},
        color={0,0,127}));
  connect(qua.yQua, setChaConCooVar1.uQua) annotation (Line(points={{-18,110},{
          -10,110},{-10,60.2857},{38,60.2857}},
                                      color={255,0,255}));
  connect(qua.yQua, setChaConCooVar2.uQua) annotation (Line(points={{-18,110},{
          -10,110},{-10,-79.7143},{38,-79.7143}},
                                        color={255,0,255}));
  connect(rogZonCoo.yRogZon[1], qua.uRogZon[1]) annotation (Line(points={{-98,90},{-70,
          90},{-70,104},{-42,104}},        color={255,0,255}));
  connect(staZonFla.y, qua.uStaZon[1]) annotation (Line(points={{-98,130},{-70,
          130},{-70,110},{-42,110}},       color={255,0,255}));
  connect(tabTCurZon.y[1], qua.TZon[1]) annotation (Line(points={{-58,30},{-50,
          30},{-50,116},{-42,116}}, color={0,0,127}));
  connect(occSta.y[1], setChaConCooVar1.occSta) annotation (Line(points={{-58,70},
          {0,70},{0,65.4286},{38,65.4286}},
                                          color={255,0,255}));
  connect(occSta.y[1], setChaConCooVar2.occSta) annotation (Line(points={{-58,70},
          {0,70},{0,-74.5714},{38,-74.5714}},
                                            color={255,0,255}));
  annotation (experiment(StopTime=172800, Interval=60, Tolerance=1e-06),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/DemandFlexibility/ZoneTemperatureSetpointChange/Validation/SingleZoneCoolingVariant1And2.mos"
    "Simulate and plot"),
  Documentation(info="<html>
<p>
This example validates
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller</a>
for the cooling operation of a single-zone building under Variant <i>1</i> and
Variant <i>2</i> of zone temperature setpoint control while responding to a rogue
zone flag signal.
</p>
<p>
A
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.Qualification\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.Qualification</a>
block is used to indicate whether a zone is qualified for the setpoint change operation.
</p>
<p>
The rogue zone flag of the qualification block is determined by the
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneCooling\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneCooling</a>
block.
Its inputs are prescribed such that the zone is rogue during the first day and
not rogue during the second day:
</p>
<ul>
<li>
During the first day, the VAV box discharge air temperature is <i>5 K</i> higher
than the AHU supply air temperature although the reheat valve is closed. This
indicates a leaky reheat valve, and hence the zone is rogue and not qualified for
the setpoint change.
</li>
<li>
During the second day, the discharge air temperature is equal to the supply air
temperature. No fault is detected, and hence the zone is not rogue.
</li>
</ul>
<p>
On both days, the measured airflow is equal to its setpoint.
The zone cooling setpoint <code>TCooSet</code> that is used for the rogue zone
detection is a constant of <i>297.15 K</i>, which is above its lower limit. It is
not the setpoint commanded by the controllers, so that the rogue zone flag does
not depend on their response.
</p>
</html>",revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang:<br/>
Replaced the prescribed rogue zone flag with the
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneCooling\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneCooling</a>
block.
</li>
<li>
July 20, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,
            100}}),
        graphics={
        Ellipse(lineColor = {75,138,73},
                fillColor={255,255,255},
                fillPattern = FillPattern.Solid,
                extent = {{-100,-100},{100,100}}),
        Polygon(lineColor = {0,0,255},
                fillColor = {75,138,73},
                pattern = LinePattern.None,
                fillPattern = FillPattern.Solid,
                points = {{-36,60},{64,0},{-36,-60},{-36,60}})}),
    Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-260,-160},{140,
            160}})));
end SingleZoneCoolingVariant1And2;
