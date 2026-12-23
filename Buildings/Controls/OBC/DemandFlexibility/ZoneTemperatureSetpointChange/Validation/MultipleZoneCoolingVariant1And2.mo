within Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Validation;
model MultipleZoneCoolingVariant1And2
  "Validation model for multiple-zone cooling temperature setpoint change with Variant 1 and 2"

  parameter Integer nZon(min=1)=5
    "Number of zones in the building";

  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TDisAir[nZon](
    k=fill(286.15, nZon))
    "VAV box discharge air temperature"
    annotation (Placement(transformation(extent={{-240,120},{-220,140}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TSupAir(
    k=286.15)
    "AHU supply air temperature"
    annotation (Placement(transformation(extent={{-240,80},{-220,100}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant uVal[nZon](
    k=fill(0, nZon))
    "Reheat valve position"
    annotation (Placement(transformation(extent={{-240,40},{-220,60}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant VDis_flow[nZon](
    k=fill(0.5, nZon))
    "Measured VAV box discharge airflow"
    annotation (Placement(transformation(extent={{-240,0},{-220,20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant VDisSet_flow[nZon](
    k=fill(0.5, nZon))
    "VAV box discharge airflow setpoint"
    annotation (Placement(transformation(extent={{-240,-40},{-220,-20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TCooSet[nZon](
    k=fill(297.15, nZon))
    "Zone cooling temperature setpoint"
    annotation (Placement(transformation(extent={{-240,-80},{-220,-60}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant uExe[nZon](
    k=fill(false, nZon))
    "Cooling setpoint lower limit exemption"
    annotation (Placement(transformation(extent={{-240,-120},{-220,-100}})));
  Subsequences.RogueZoneCooling rogZonCoo(nZon=nZon)
    "Rogue zone detection for cooling"
    annotation (Placement(transformation(extent={{-100,56},{-80,84}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable tabDemFleMod(
    table=[0,1; 14,4; 16,2; 21,3; 23,1; 24,1],
    timeScale=3600,
    period=86400)
    "A table of demand flexibility modes that repeat every day"
    annotation (Placement(transformation(extent={{-80,-60},{-60,-40}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.TimeTable tabTCurZon(table=[0,273.15 +
        18; 4,273.15 + 14; 5,273.15 + 14; 11,273.15 + 20; 16,273.15 + 22; 18,273.15
         + 28.5; 19,273.15 + 29; 21,273.15 + 28; 22,273.15 + 22; 24,273.15 + 18],
    timeScale=3600)
    "A table of a current zone temperature profile that repeats every day"
    annotation (Placement(transformation(extent={{-140,-20},{-120,0}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay delTZonSetVar2[nZon](
      samplePeriod=fill(10, nZon),
     y_start=fill(273.15 + 20, nZon))
    "Emulates an external zone temperature setpoint controller that has a small delay of setpoint change after a new setpoint is received; used for Variant 2 of zone control"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=0,
      origin={90,-70})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller setChaConCooVar2(
    dTPre=0.5,
    dTShe=0.5,
    dTReb=0.5,
    dTSheThr=0.5,
    setChaWaiTim=150,
    TPreTarSet=fill(295.65, nZon),
    TSheTarSet=fill(301.15, nZon),
    TDefSet=fill(297.15, nZon),
    occStaInt=true,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling,
    nZon=nZon,
    nSel=1,
    zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_2)
    "A zone temperature setpoint change controller for cooling under Variant 2 of zone control"
    annotation (Placement(transformation(extent={{40,-88},{60,-52}})));
  Buildings.Controls.OBC.CDL.Routing.RealScalarReplicator TCurZonRep(nout=nZon)
    "Replicate the current zone temperature"
    annotation (Placement(transformation(extent={{-100,-20},{-80,0}})));
  Buildings.Controls.OBC.CDL.Reals.AddParameter TBia[nZon](p={1,0.5,0,-0.5,-1})
    "Use different temperature bias values to make zone temperature different for different zones"
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller setChaConCooVar1(
    dTSheThr=0.5,
    setChaWaiTim=600,
    TPreTarSet=fill(295.65, nZon),
    TSheTarSet=fill(301.15, nZon),
    TDefSet=fill(297.15, nZon),
    occStaInt=true,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling,
    nZon=nZon,
    nSel=1,
    zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_1)
    "A zone temperature setpoint change controller for cooling under Variant 1 of zone control"
    annotation (Placement(transformation(extent={{40,32},{60,68}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay delTZonSetVar1[nZon](
    samplePeriod=fill(10, nZon),
    y_start=fill(273.15 + 20, nZon))
    "Emulates an external zone temperature setpoint controller that has a small delay of setpoint change after a new setpoint is received; used for Variant 1 of zone control"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=0,
      origin={90,50})));
  Subsequences.Qualification qua(nZon=nZon,
    TZonMax=fill(301.15, nZon),
    TZonHys=1,
    airConMod=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling)
    "The zone qualification block"
    annotation (Placement(transformation(extent={{-40,80},{-20,100}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator staZonFlaRep(nout=nZon)
    "Replicate the starved zone flag"
    annotation (Placement(transformation(extent={{-100,100},{-80,120}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant staZonFla(k=false) "Starved zone flag"
    annotation (Placement(transformation(extent={{-140,100},{-120,120}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable occSta(
    table=[0,0; 7,1; 23,0; 24,0],
    timeScale=3600,
    period=86400) "Occupancy status"
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
equation
  connect(TDisAir.y, rogZonCoo.TDisAir)
    annotation (Line(points={{-218,130},{-150,130},{-150,82},{-102,82}},
      color={0,0,127}));
  connect(TSupAir.y, rogZonCoo.TSupAir)
    annotation (Line(points={{-218,90},{-200,90},{-200,78},{-102,78}},
      color={0,0,127}));
  connect(uVal.y, rogZonCoo.uVal)
    annotation (Line(points={{-218,50},{-190,50},{-190,74},{-102,74}},
      color={0,0,127}));
  connect(VDis_flow.y, rogZonCoo.VDis_flow)
    annotation (Line(points={{-218,10},{-180,10},{-180,70},{-102,70}},
      color={0,0,127}));
  connect(VDisSet_flow.y, rogZonCoo.VDisSet_flow)
    annotation (Line(points={{-218,-30},{-170,-30},{-170,66},{-102,66}},
      color={0,0,127}));
  connect(TCooSet.y, rogZonCoo.TCooSet)
    annotation (Line(points={{-218,-70},{-160,-70},{-160,62},{-102,62}},
      color={0,0,127}));
  connect(uExe.y, rogZonCoo.uExe)
    annotation (Line(points={{-218,-110},{-150,-110},{-150,58},{-102,58}},
      color={255,0,255}));
  connect(tabTCurZon.y[1], TCurZonRep.u)
    annotation (Line(points={{-118,-10},{-102,-10}},
                                                   color={0,0,127}));
  connect(setChaConCooVar2.TComZonSet, delTZonSetVar2.u)
    annotation (Line(points={{62,-70},{78,-70}},   color={0,0,127}));
  connect(TCurZonRep.y, TBia.u)
    annotation (Line(points={{-78,-10},{-62,-10}},
                                                 color={0,0,127}));
  connect(TBia.y, setChaConCooVar2.TCurZon)
    annotation (Line(points={{-38,-10},{0,-10},{0,-75.1429},{38,-75.1429}},
      color={0,0,127}));
  connect(tabDemFleMod.y[1], setChaConCooVar2.demFleMod)
    annotation (Line(points={{-58,-50},{10,-50},{10,-85.4286},{38,-85.4286}},
      color={255,127,0}));
  connect(setChaConCooVar1.TComZonSet, delTZonSetVar1.u)
    annotation (Line(points={{62,50},{78,50}},   color={0,0,127}));
  connect(tabDemFleMod.y[1], setChaConCooVar1.demFleMod)
    annotation (Line(points={{-58,-50},{10,-50},{10,34.5714},{38,34.5714}},
      color={255,127,0}));
  connect(TBia.y, setChaConCooVar1.TCurZon)
    annotation (Line(points={{-38,-10},{0,-10},{0,44.8571},{38,44.8571}},
      color={0,0,127}));
  connect(delTZonSetVar1.y, setChaConCooVar1.TCurZonSet) annotation (Line(
        points={{102,50},{140,50},{140,20},{30,20},{30,39.7143},{38,39.7143}},
                                                                         color={
          0,0,127}));
  connect(delTZonSetVar2.y, setChaConCooVar2.TCurZonSet) annotation (Line(
        points={{102,-70},{140,-70},{140,-100},{30,-100},{30,-80.2857},{38,
          -80.2857}},
        color={0,0,127}));
  connect(staZonFla.y, staZonFlaRep.u)
    annotation (Line(points={{-118,110},{-102,110}}, color={255,0,255}));
  connect(staZonFlaRep.y, qua.uStaZon) annotation (Line(points={{-78,110},{-70,110},
          {-70,90},{-42,90}},              color={255,0,255}));
  connect(rogZonCoo.yRogZon, qua.uRogZon) annotation (Line(points={{-78,70},{-70,
          70},{-70,84},{-42,84}},          color={255,0,255}));
  connect(TBia.y, qua.TZon) annotation (Line(points={{-38,-10},{20,-10},{20,120},
          {-60,120},{-60,96},{-42,96}},
                                color={0,0,127}));
  connect(qua.yQua, setChaConCooVar1.uQua) annotation (Line(points={{-18,90},{
          -10,90},{-10,60.2857},{38,60.2857}},
                                        color={255,0,255}));
  connect(qua.yQua, setChaConCooVar2.uQua) annotation (Line(points={{-18,90},{
          -10,90},{-10,-59.7143},{38,-59.7143}},
                                        color={255,0,255}));
  connect(occSta.y[1], setChaConCooVar1.occSta) annotation (Line(points={{-38,30},
          {-20,30},{-20,65.4286},{38,65.4286}},
                                            color={255,0,255}));
  connect(occSta.y[1], setChaConCooVar2.occSta) annotation (Line(points={{-38,30},
          {-20,30},{-20,-54.5714},{38,-54.5714}},
                                            color={255,0,255}));
  annotation (experiment(
      StartTime=43200,
      StopTime=86400,
      Tolerance=1e-06),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/DemandFlexibility/ZoneTemperatureSetpointChange/Validation/MultipleZoneCoolingVariant1And2.mos"
    "Simulate and plot"),
  Documentation(info="<html>
<p>
This example validates
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller</a>
for the cooling operation of a 5-zone building under Variant <i>1</i> and Variant
<i>2</i> of zone temperature setpoint control.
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
Its inputs are prescribed such that no fault is detected, and hence none of the
zones is rogue: the reheat valves are closed, the VAV box discharge air
temperatures are equal to the AHU supply air temperature, and the measured
airflows are equal to their setpoints.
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
August 25, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),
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
    Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-260,-140},{160,
            140}})));
end MultipleZoneCoolingVariant1And2;
