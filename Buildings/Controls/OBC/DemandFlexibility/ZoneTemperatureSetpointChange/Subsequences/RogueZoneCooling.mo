within Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences;
block RogueZoneCooling "Detection of rogue zones for cooling"

  parameter Integer nZon(final min=1)
    "Number of zones";
  parameter Real dTLik(
    final min=0,
    final unit="K",
    final quantity="TemperatureDifference")=2.77778
    "Discharge air temperature rise above the AHU supply air temperature for detecting a leaky reheat valve (5 degF = 2.77778 K)";
  parameter Real dTLikHys(
    final min=0,
    final unit="K",
    final quantity="TemperatureDifference")=0.5
    "Hysteresis for the leaky-valve discharge air temperature comparison";
  parameter Real uValClo(
    final min=0,
    final max=1,
    final unit="1")=0.05
    "Reheat valve position below which the valve is considered closed";
  parameter Real uValHys(
    final min=0,
    final max=0.5,
    final unit="1")=0.01
    "Hysteresis for the reheat valve position comparison";
  parameter Real rSetMin(
    final min=0,
    final unit="1")=0.9
    "Lower ratio of measured supply airflow to its setpoint, below which a fault is detected";
  parameter Real rSetMax(
    final min=1,
    final unit="1")=1.1
    "Upper ratio of measured supply airflow to its setpoint, above which a fault is detected";
  parameter Real V_flowMin(
    final min=0,
    final unit="m3/s",
    final quantity="VolumeFlowRate")=0.0235974
    "Minimum absolute airflow deviation for detecting a fault (50 cfm = 0.0235974 m3/s)";
  parameter Real V_flowHys(
    final min=0,
    final unit="m3/s",
    final quantity="VolumeFlowRate")=0.005
    "Hysteresis for the airflow comparisons";
  parameter Real TCooSetLim(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")=295.3722
    "Cooling setpoint lower limit (72 degF = 295.3722 K)";
  parameter Real TCooSetHys(
    final min=0,
    final unit="K",
    final quantity="TemperatureDifference")=0.5
    "Hysteresis for the cooling setpoint comparison";

  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput nCooReq[nZon](
    each final min=0)
    "Number of cooling trim-and-respond requests sent by the zone to the AHU"
    annotation (Placement(transformation(extent={{-260,170},{-220,210}}),
        iconTransformation(extent={{-140,120},{-100,160}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDisAir[nZon](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "VAV box discharge air temperature"
    annotation (Placement(transformation(extent={{-260,110},{-220,150}}),
        iconTransformation(extent={{-140,80},{-100,120}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TSupAir(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "AHU supply air temperature"
    annotation (Placement(transformation(extent={{-260,60},{-220,100}}),
        iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uVal[nZon](
    each final min=0,
    each final max=1,
    each final unit="1")
    "Reheat valve position"
    annotation (Placement(transformation(extent={{-260,0},{-220,40}}),
        iconTransformation(extent={{-140,0},{-100,40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VDis_flow[nZon](
    each final unit="m3/s",
    each final quantity="VolumeFlowRate")
    "Measured VAV box discharge airflow"
    annotation (Placement(transformation(extent={{-260,-60},{-220,-20}}),
        iconTransformation(extent={{-140,-40},{-100,0}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VDisSet_flow[nZon](
    each final unit="m3/s",
    each final quantity="VolumeFlowRate")
    "VAV box discharge airflow setpoint"
    annotation (Placement(transformation(extent={{-260,-110},{-220,-70}}),
        iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TCooSet[nZon](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "Zone cooling temperature setpoint"
    annotation (Placement(transformation(extent={{-260,-160},{-220,-120}}),
        iconTransformation(extent={{-140,-120},{-100,-80}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uExe[nZon]
    "True: the zone is exempt from the cooling setpoint lower limit check"
    annotation (Placement(transformation(extent={{-260,-210},{-220,-170}}),
        iconTransformation(extent={{-140,-160},{-100,-120}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yRogZon[nZon]
    "True: the zone is a rogue zone for cooling"
    annotation (Placement(transformation(extent={{220,-20},{260,20}}),
        iconTransformation(extent={{100,-20},{140,20}})));

protected
  Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.LeakyReheatValve
    leaReaVal(
    final nZon=nZon,
    final dTLik=dTLik,
    final dTHys=dTLikHys,
    final uValClo=uValClo,
    final uValHys=uValHys)
    "Leaky reheat valve detection"
    annotation (Placement(transformation(extent={{-140,100},{-100,140}})));
  Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.SupplyAirflowDeviation
    supAirFloDev(
    final nZon=nZon,
    final rSetMin=rSetMin,
    final rSetMax=rSetMax,
    final V_flowMin=V_flowMin,
    final V_flowHys=V_flowHys)
    "Supply airflow deviation detection"
    annotation (Placement(transformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.ZoneCoolingSetpointTooLow
    cooSetLow(
    final nZon=nZon,
    final TCooSetLim=TCooSetLim,
    final dTHys=TCooSetHys)
    "Zone cooling setpoint lower limit check"
    annotation (Placement(transformation(extent={{-140,-170},{-100,-130}})));
  Buildings.Controls.OBC.CDL.Integers.GreaterThreshold hasCooReq[nZon](
    each final t=0)
    "Check if the zone sends at least one cooling trim-and-respond request"
    annotation (Placement(transformation(extent={{0,170},{20,190}})));
  Buildings.Controls.OBC.CDL.Logical.Or orLeaAir[nZon]
    "Check for a leaky reheat valve or a supply airflow fault"
    annotation (Placement(transformation(extent={{-40,60},{-20,80}})));
  Buildings.Controls.OBC.CDL.Logical.Or orFau[nZon]
    "Check if at least one of the three cooling fault rules is met"
    annotation (Placement(transformation(extent={{20,20},{40,40}})));
  Buildings.Controls.OBC.CDL.Logical.And andRog[nZon]
    "Check for a cooling request and at least one cooling fault"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  connect(nCooReq, hasCooReq.u)
    annotation (Line(points={{-238,190},{-2,190},{-2,180}}, color={255,127,0}));
  connect(TDisAir, leaReaVal.TDisAir)
    annotation (Line(points={{-238,130},{-142,130}}, color={0,0,127}));
  connect(TSupAir, leaReaVal.TSupAir)
    annotation (Line(points={{-238,80},{-180,80},{-180,120},{-142,120}},
      color={0,0,127}));
  connect(uVal, leaReaVal.uVal)
    annotation (Line(points={{-238,20},{-180,20},{-180,110},{-142,110}},
      color={0,0,127}));
  connect(VDis_flow, supAirFloDev.VDis_flow)
    annotation (Line(points={{-238,-40},{-192,-40},{-192,-28},{-144,-28}},
                                                     color={0,0,127}));
  connect(VDisSet_flow, supAirFloDev.VDisSet_flow)
    annotation (Line(points={{-238,-90},{-180,-90},{-180,-40},{-142,-40}},
      color={0,0,127}));
  connect(TCooSet, cooSetLow.TCooSet)
    annotation (Line(points={{-238,-140},{-142,-140}}, color={0,0,127}));
  connect(uExe, cooSetLow.uExe)
    annotation (Line(points={{-238,-190},{-180,-190},{-180,-160},{-142,-160}},
      color={255,0,255}));
  connect(leaReaVal.yLeaVal, orLeaAir.u1)
    annotation (Line(points={{-98,120},{-60,120},{-60,70},{-42,70}},
      color={255,0,255}));
  connect(supAirFloDev.yAirFloDev, orLeaAir.u2)
    annotation (Line(points={{-98,-40},{-60,-40},{-60,62},{-42,62}},
      color={255,0,255}));
  connect(orLeaAir.y, orFau.u1)
    annotation (Line(points={{-18,70},{0,70},{0,30},{18,30}}, color={255,0,255}));
  connect(cooSetLow.yLowCooSet, orFau.u2)
    annotation (Line(points={{-98,-150},{0,-150},{0,22},{18,22}},
      color={255,0,255}));
  connect(hasCooReq.y, andRog.u1)
    annotation (Line(points={{22,180},{60,180},{60,0},{98,0}}, color={255,0,255}));
  connect(orFau.y, andRog.u2)
    annotation (Line(points={{42,30},{80,30},{80,-8},{98,-8}}, color={255,0,255}));
  connect(andRog.y, yRogZon)
    annotation (Line(points={{122,0},{240,0}}, color={255,0,255}));

  annotation (defaultComponentName="rogZonCoo",
    Icon(coordinateSystem(preserveAspectRatio=false,
        extent={{-100,-160},{100,160}}), graphics={
      Rectangle(
        extent={{-100,160},{100,-160}},
        lineColor={0,0,0},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
      Text(
        extent={{-100,200},{100,160}},
        textColor={0,0,255},
        textString="%name")}),
    Diagram(coordinateSystem(preserveAspectRatio=false,
        extent={{-240,-220},{240,220}})),
    Documentation(revisions="<html>\n<ul>\n<li>\nDecember 2, 2026, by Weiping Huang:<br/>\nFirst implementation.\n</li>\n</ul>\n</html>",
      info="<html>\n<p>\nThis block detects whether each zone is a rogue zone for cooling. A zone is\nrogue for cooling if it sends at least one cooling trim-and-respond request\nto the AHU and at least one of the following three fault conditions is true:\n</p>\n<ul>\n<li>\nThe VAV box has a leaky reheat valve, as determined by\n<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.LeakyReheatValve\">\nBuildings.Controls.OBC.DemandFlexibility.HVACFaultRules.LeakyReheatValve</a>.\n</li>\n<li>\nThe measured supply airflow deviates from its setpoint, as determined by\n<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.SupplyAirflowDeviation\">\nBuildings.Controls.OBC.DemandFlexibility.HVACFaultRules.SupplyAirflowDeviation</a>.\n</li>\n<li>\nThe zone cooling setpoint is below its lower limit and the zone is not exempt,\nas determined by\n<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.ZoneCoolingSetpointTooLow\">\nBuildings.Controls.OBC.DemandFlexibility.HVACFaultRules.ZoneCoolingSetpointTooLow</a>.\n</li>\n</ul>\n<p>\nThe input <code>nCooReq[i]</code> is the number of cooling trim-and-respond\nrequests sent by zone <code>i</code>. Any positive request count satisfies the\nrequest condition; the logic does not distinguish between one request and\nmultiple requests. Thus, for each zone,\n</p>\n<pre>\nyRogZon[i] = (nCooReq[i] &gt; 0)\n             and (yLeaVal[i] or yAirFloDev[i] or yLowCooSet[i]),\n</pre>\n<p>\nwhere the three fault flags are the outputs of the rule blocks listed above.\nIf there are no cooling requests or no cooling fault, <code>yRogZon[i]</code>\nis <code>false</code>. Each zone is evaluated independently.\n</p>\n</html>"));
end RogueZoneCooling;
