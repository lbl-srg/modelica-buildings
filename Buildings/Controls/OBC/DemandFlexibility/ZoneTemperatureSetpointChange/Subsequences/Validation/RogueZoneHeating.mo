within Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.Validation;
model RogueZoneHeating "Validation model for rogue zone heating detection"

  Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneHeating
    rogZonHea(final nZon=5)
    "Rogue zone heating detection"
    annotation (Placement(transformation(extent={{80,-54},{100,-26}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TDisAir[5](
    final k={287.15,291.15,291.15,287.15,291.15})
    "VAV box discharge air temperature"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TSupAir(final k=287.15)
    "AHU supply air temperature"
    annotation (Placement(transformation(extent={{-100,10},{-80,30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant uVal[5](
    final k={0.95,0,0,0.95,0})
    "Reheat valve position"
    annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant VDis_flow[5](
    final k={0.5,0.6,0.5,0.6,0.5})
    "Measured VAV box discharge airflow"
    annotation (Placement(transformation(extent={{-100,-70},{-80,-50}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant VDisSet_flow[5](
    final k=fill(0.5, 5))
    "VAV box discharge airflow setpoint"
    annotation (Placement(transformation(extent={{-100,-110},{-80,-90}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant THeaSet[5](
    final k={294.3722,294.3722,296.3722,296.3722,296.3722})
    "Zone heating temperature setpoint"
    annotation (Placement(transformation(extent={{-100,-150},{-80,-130}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant uExe[5](
    final k={false,false,false,false,true})
    "Heating setpoint upper limit exemption"
    annotation (Placement(transformation(extent={{-100,-190},{-80,-170}})));

equation
  connect(TDisAir.y, rogZonHea.TDisAir)
    annotation (Line(points={{-78,60},{20,60},{20,-28},{78,-28}},
      color={0,0,127}));
  connect(TSupAir.y, rogZonHea.TSupAir)
    annotation (Line(points={{-78,20},{0,20},{0,-32},{78,-32}},
                                                              color={0,0,127}));
  connect(uVal.y, rogZonHea.uVal)
    annotation (Line(points={{-78,-20},{-20,-20},{-20,-36},{78,-36}},
      color={0,0,127}));
  connect(VDis_flow.y, rogZonHea.VDis_flow)
    annotation (Line(points={{-78,-60},{-20,-60},{-20,-40},{78,-40}},
      color={0,0,127}));
  connect(VDisSet_flow.y, rogZonHea.VDisSet_flow)
    annotation (Line(points={{-78,-100},{0,-100},{0,-44},{78,-44}},
      color={0,0,127}));
  connect(THeaSet.y, rogZonHea.THeaSet)
    annotation (Line(points={{-78,-140},{20,-140},{20,-48},{78,-48}},
      color={0,0,127}));
  connect(uExe.y, rogZonHea.uExe)
    annotation (Line(points={{-78,-180},{40,-180},{40,-52},{78,-52}},
      color={255,0,255}));

  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06),
    __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/DemandFlexibility/ZoneTemperatureSetpointChange/Subsequences/Validation/RogueZoneHeating.mos"
      "Simulate and plot"),
    Documentation(info="<html>\n<p>\nThis example validates\n<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneHeating\">\nBuildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences.RogueZoneHeating</a>\nusing five independent zone cases with constant inputs.\n</p>\n<table summary=\"Heating validation cases\" border=\"1\">\n<tr><th>Zone</th><th>Active condition</th><th>Expected <code>yRogZon</code></th></tr>\n<tr><td>1</td><td>No heating only</td><td>true</td></tr>\n<tr><td>2</td><td>Supply airflow deviation only</td><td>true</td></tr>\n<tr><td>3</td><td>Heating setpoint too high only</td><td>true</td></tr>\n<tr><td>4</td><td>All three fault rules</td><td>true</td></tr>\n<tr><td>5</td><td>High heating setpoint, but exempt</td><td>false</td></tr>\n</table>\n<p>\nThe AHU supply air temperature is <i>287.15 K</i>. In Zones 1 and 4, the\ndischarge air temperature equals this supply air temperature and the reheat\nvalve is open at <i>95%</i>, so the no-heating rule is active. The other zones\nhave a discharge air temperature of <i>291.15 K</i> and closed reheat valves,\nso this rule is inactive.\n</p>\n<p>\nZones 2 and 4 have a measured airflow of <i>0.6 m3/s</i> and an airflow\nsetpoint of <i>0.5 m3/s</i>. This exceeds both the <i>110%</i> ratio limit\nand the minimum absolute deviation. The airflow is at its setpoint in all\nother zones. Zones 3, 4, and 5 have a heating setpoint of\n<i>296.3722 K</i>, above the <i>295.3722 K</i> upper limit, but Zone 5 is\nexempt from this check. All other setpoints are below the upper limit.\n</p>\n<p>\nThe expected output is therefore\n<code>rogZonHea.yRogZon = {true, true, true, true, false}</code>.\n</p>\n</html>", revisions="<html>\n<ul>\n<li>\nDecember 16, 2026, by Weiping Huang:<br/>\nRemoved the number of requests condition for the rogue zone determination.\n</li>\n<li>\nDecember 2, 2026, by Weiping Huang:<br/>\nFirst implementation.\n</li>\n</ul>\n</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false,
      extent={{-100,-100},{100,100}}), graphics={
      Ellipse(lineColor={75,138,73},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid,
        extent={{-100,-100},{100,100}}),
      Polygon(lineColor={0,0,255},
        fillColor={75,138,73},
        pattern=LinePattern.None,
        fillPattern=FillPattern.Solid,
        points={{-36,60},{64,0},{-36,-60},{-36,60}})}),
    Diagram(coordinateSystem(preserveAspectRatio=false,
      extent={{-120,-220},{120,100}})));
end RogueZoneHeating;
