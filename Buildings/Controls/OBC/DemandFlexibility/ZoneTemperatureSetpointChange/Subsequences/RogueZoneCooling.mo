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

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDisAir[nZon](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "VAV box discharge air temperature"
    annotation (Placement(transformation(extent={{-180,130},{-140,170}}),
        iconTransformation(extent={{-140,100},{-100,140}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TSupAir(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "AHU supply air temperature"
    annotation (Placement(transformation(extent={{-180,80},{-140,120}}),
        iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uVal[nZon](
    each final min=0,
    each final max=1,
    each final unit="1")
    "Reheat valve position"
    annotation (Placement(transformation(extent={{-180,20},{-140,60}}),
        iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VDis_flow[nZon](
    each final unit="m3/s",
    each final quantity="VolumeFlowRate")
    "Measured VAV box discharge airflow"
    annotation (Placement(transformation(extent={{-180,-40},{-140,0}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VDisSet_flow[nZon](
    each final unit="m3/s",
    each final quantity="VolumeFlowRate")
    "VAV box discharge airflow setpoint"
    annotation (Placement(transformation(extent={{-180,-90},{-140,-50}}),
        iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TCooSet[nZon](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "Zone cooling temperature setpoint"
    annotation (Placement(transformation(extent={{-180,-140},{-140,-100}}),
        iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uExe[nZon]
    "True: the zone is exempt from the cooling setpoint lower limit check"
    annotation (Placement(transformation(extent={{-180,-190},{-140,-150}}),
        iconTransformation(extent={{-140,-140},{-100,-100}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yRogZon[nZon]
    "True: the zone is a rogue zone for cooling"
    annotation (Placement(transformation(extent={{140,0},{180,40}}),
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
    annotation (Placement(transformation(extent={{-60,120},{-40,140}})));
  Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.SupplyAirflowDeviation
    supAirFloDev(
    final nZon=nZon,
    final rSetMin=rSetMin,
    final rSetMax=rSetMax,
    final V_flowMin=V_flowMin,
    final V_flowHys=V_flowHys)
    "Supply airflow deviation detection"
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.ZoneCoolingSetpointTooLow
    cooSetLow(
    final nZon=nZon,
    final TCooSetLim=TCooSetLim,
    final dTHys=TCooSetHys)
    "Zone cooling setpoint lower limit check"
    annotation (Placement(transformation(extent={{-60,-120},{-40,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Or orLeaAir[nZon]
    "Check for a leaky reheat valve or a supply airflow fault"
    annotation (Placement(transformation(extent={{0,80},{20,100}})));
  Buildings.Controls.OBC.CDL.Logical.Or orFau[nZon]
    "Check if at least one of the three cooling fault rules is met"
    annotation (Placement(transformation(extent={{60,40},{80,60}})));

equation
  connect(TDisAir, leaReaVal.TDisAir)
    annotation (Line(points={{-160,150},{-120,150},{-120,136},{-62,136}},
                                                     color={0,0,127}));
  connect(TSupAir, leaReaVal.TSupAir)
    annotation (Line(points={{-160,100},{-100,100},{-100,130},{-62,130}},
      color={0,0,127}));
  connect(uVal, leaReaVal.uVal)
    annotation (Line(points={{-160,40},{-80,40},{-80,124},{-62,124}},
      color={0,0,127}));
  connect(VDis_flow, supAirFloDev.VDis_flow)
    annotation (Line(points={{-160,-20},{-100,-20},{-100,-4},{-62,-4}},
                                                     color={0,0,127}));
  connect(VDisSet_flow, supAirFloDev.VDisSet_flow)
    annotation (Line(points={{-160,-70},{-80,-70},{-80,-10},{-62,-10}},
      color={0,0,127}));
  connect(TCooSet, cooSetLow.TCooSet)
    annotation (Line(points={{-160,-120},{-100,-120},{-100,-104},{-62,-104}},
                                                       color={0,0,127}));
  connect(uExe, cooSetLow.uExe)
    annotation (Line(points={{-160,-170},{-80,-170},{-80,-116},{-62,-116}},
      color={255,0,255}));
  connect(leaReaVal.yLeaVal, orLeaAir.u1)
    annotation (Line(points={{-38,130},{-20,130},{-20,90},{-2,90}},
      color={255,0,255}));
  connect(supAirFloDev.yAirFloDev, orLeaAir.u2)
    annotation (Line(points={{-38,-10},{-20,-10},{-20,82},{-2,82}},
      color={255,0,255}));
  connect(orLeaAir.y, orFau.u1)
    annotation (Line(points={{22,90},{40,90},{40,50},{58,50}},color={255,0,255}));
  connect(cooSetLow.yLowCooSet, orFau.u2)
    annotation (Line(points={{-38,-110},{40,-110},{40,42},{58,42}},
      color={255,0,255}));
  connect(orFau.y, yRogZon)
    annotation (Line(points={{82,50},{100,50},{100,20},{160,20}},
                                                                color={255,0,255}));

  annotation (defaultComponentName="rogZonCoo",
    Icon(coordinateSystem(preserveAspectRatio=false,
        extent={{-100,-140},{100,140}}), graphics={
      Rectangle(
        extent={{-100,140},{100,-140}},
        lineColor={0,0,0},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
      Text(
        extent={{-100,180},{100,140}},
        textColor={0,0,255},
        textString="%name")}),
    Diagram(coordinateSystem(preserveAspectRatio=false,
        extent={{-140,-200},{140,200}})),
    Documentation(revisions="<html>
<ul>
<li>
December 16, 2026, by Weiping Huang:<br/>
Removed the number of requests condition for the rogue zone determination.
</li>
<li>
December 2, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>",
      info="<html>
<p>
This block detects whether each zone is a rogue zone for cooling. A zone is
rogue for cooling if at least one of the following three fault conditions is true:
</p>
<ul>
<li>
The VAV box has a leaky reheat valve, as determined by
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.LeakyReheatValve\">
Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.LeakyReheatValve</a>.
</li>
<li>
The measured supply airflow deviates from its setpoint, as determined by
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.SupplyAirflowDeviation\">
Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.SupplyAirflowDeviation</a>.
</li>
<li>
The zone cooling setpoint is below its lower limit and the zone is not exempt,
as determined by
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.ZoneCoolingSetpointTooLow\">
Buildings.Controls.OBC.DemandFlexibility.HVACFaultRules.ZoneCoolingSetpointTooLow</a>.
</li>
</ul>
<p>
Thus, for each zone,
</p>
<pre>
yRogZon[i] = yLeaVal[i] or yAirFloDev[i] or yLowCooSet[i],
</pre>
<p>
where the three fault flags are the outputs of the rule blocks listed above.
If no cooling fault occurs, <code>yRogZon[i]</code> is <code>false</code>.
Each zone is evaluated independently.
</p>
</html>"));
end RogueZoneCooling;
