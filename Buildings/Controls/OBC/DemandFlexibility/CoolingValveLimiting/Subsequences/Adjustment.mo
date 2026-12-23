within Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences;
block Adjustment "Adjustment"

  parameter Real delCooValLimShe(
    min=0,
    start=0.5,
    unit="1")
    "Valve position limit change amount for the load-shed mode (positive value)"
    annotation (Dialog(enable = use_mulSteSetCha));
  parameter Real delCooValLimReb(
    min=0,
    start=0.5,
    unit="1")
    "Valve position limit change amount for the load-rebound mode (positive value)"
    annotation (Dialog(enable = use_mulSteSetCha));
  parameter Real cooValLimDef(unit="1")
    "Default valve position limit";
  parameter Real cooValLimTarShe(unit="1")
    "Target valve position limit for the load-shed mode";
  parameter Boolean use_mulSteSetCha
    "If true, there are multiple smaller and incremental setpoint change steps for the load-shed mode and the load-rebound mode; if false, there is a single setpoint change step";

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uEna
    "True: enable setpoint change" annotation (Placement(transformation(extent={
            {-140,60},{-100,100}}), iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput demFleMod
    "Demand flexibility mode; 1 = default, 2 = load-shed, 3 = load-rebound"
    annotation (Placement(transformation(extent={{-140,20},{-100,60}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput cooValLimCur(
    unit="1")
    "Current valve position limit" annotation (Placement(transformation(extent={{
            -140,-20},{-100,20}}), iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput cooValLimCom(
    unit="1")
    "Commanded valve position limit" annotation (Placement(transformation(extent={{100,-20},
            {140,20}}),         iconTransformation(extent={{100,-20},{140,20}})));
protected
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant conCooValLimDef(k=cooValLimDef)
    "Constant for the default valve position limit"
    annotation (Placement(transformation(extent={{-80,-80},{-60,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant conCooValLimTarShe(k=cooValLimTarShe)
    "Constant for the target valve position limit for the load-shed mode"
    annotation (Placement(transformation(extent={{-80,-120},{-60,-100}})));
  Buildings.Controls.OBC.DemandFlexibility.Generic.SetpointChange setChaShe(
    final setChaDel=delCooValLimShe,
    final ascSet=false,
    final use_mulSteSetCha=use_mulSteSetCha)
    "Setpoint change logic for the load-shed mode"
    annotation (Placement(transformation(extent={{0,60},{20,80}})));
  Buildings.Controls.OBC.DemandFlexibility.Generic.SetpointChange setChaReb(
    final setChaDel=delCooValLimReb,
    final ascSet=true,
    final use_mulSteSetCha=use_mulSteSetCha)
    "Setpoint change logic for the load-rebound mode"
    annotation (Placement(transformation(extent={{0,-60},{20,-40}})));
  Buildings.Controls.OBC.DemandFlexibility.Generic.RealValueSelectionByMode cooValLimSelByMod(
    final use_pre=false)
    "Output the corresponding commanded valve position limit based on the demand flexibility mode"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Buildings.Controls.OBC.CDL.Reals.Greater greCooValLimDef
    "Check if the target valve position limit for the load-shed mode is greater than the default valve position limit"
    annotation (Placement(transformation(extent={{-20,-120},{0,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Not notGreCooValLimDef
    "Check if the target valve position limit for the load-shed mode is no greater than the default valve position limit"
    annotation (Placement(transformation(extent={{20,-120},{40,-100}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assMesCooValLimDef(message="Error: the target valve position limit for the load-shed mode must be less than or equal to the default valve position limit.")
    "Error message for the default valve position limit"
    annotation (Placement(transformation(extent={{60,-120},{80,-100}})));
equation
  connect(conCooValLimDef.y, cooValLimSelByMod.uDef) annotation (Line(points={{-58,-70},
          {-40,-70},{-40,0},{58,0}}, color={0,0,127}));
  connect(uEna, setChaShe.uEna) annotation (Line(points={{-120,80},{-80,80},{-80,
          76},{-2,76}}, color={255,0,255}));
  connect(uEna, setChaReb.uEna) annotation (Line(points={{-120,80},{-80,80},{-80,
          -44},{-2,-44}}, color={255,0,255}));
  connect(cooValLimSelByMod.y, cooValLimCom)
    annotation (Line(points={{82,0},{120,0}}, color={0,0,127}));
  connect(setChaShe.y, cooValLimSelByMod.uShe) annotation (Line(points={{22,70},
          {40,70},{40,-4},{58,-4}}, color={0,0,127}));
  connect(setChaReb.y, cooValLimSelByMod.uReb) annotation (Line(points={{22,-50},
          {40,-50},{40,-8},{58,-8}}, color={0,0,127}));
  connect(demFleMod, cooValLimSelByMod.demFleMod) annotation (Line(points={{-120,
          40},{20,40},{20,8},{58,8}}, color={255,127,0}));
  connect(cooValLimCur, setChaShe.uCurSet) annotation (Line(points={{-120,0},{-60,
          0},{-60,72},{-2,72}}, color={0,0,127}));
  connect(cooValLimCur, setChaReb.uCurSet) annotation (Line(points={{-120,0},{-60,
          0},{-60,-48},{-2,-48}}, color={0,0,127}));
  connect(conCooValLimDef.y, setChaReb.uAllMaxSet) annotation (Line(points={{-58,-70},
          {-40,-70},{-40,-51.8},{-2,-51.8}}, color={0,0,127}));
  connect(conCooValLimDef.y, setChaShe.uAllMaxSet) annotation (Line(points={{-58,-70},
          {-40,-70},{-40,68.2},{-2,68.2}}, color={0,0,127}));
  connect(conCooValLimTarShe.y, setChaReb.uAllMinSet) annotation (Line(points={{-58,
          -110},{-30,-110},{-30,-56},{-2,-56}},
                                              color={0,0,127}));
  connect(conCooValLimTarShe.y, setChaShe.uAllMinSet) annotation (Line(points={{-58,
          -110},{-30,-110},{-30,64},{-2,64}},
                                            color={0,0,127}));
  connect(greCooValLimDef.y, notGreCooValLimDef.u)
    annotation (Line(points={{2,-110},{18,-110}}, color={255,0,255}));
  connect(notGreCooValLimDef.y, assMesCooValLimDef.u)
    annotation (Line(points={{42,-110},{58,-110}}, color={255,0,255}));
  connect(conCooValLimTarShe.y, greCooValLimDef.u1) annotation (Line(points={{-58,
          -110},{-22,-110}},                color={0,0,127}));
  connect(conCooValLimDef.y, greCooValLimDef.u2) annotation (Line(points={{-58,-70},
          {-40,-70},{-40,-118},{-22,-118}}, color={0,0,127}));
  annotation (defaultComponentName="adj",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}},
    grid={2,2}), graphics={Rectangle(
      extent={{-100,100},{100,-100}},
      lineColor={0,0,0},
      fillColor={255,255,255},
      fillPattern=FillPattern.Solid), Text(
      extent={{-100,140},{100,100}},
      textColor={0,0,255},
          textString="%name")}), Diagram(
    coordinateSystem(preserveAspectRatio=false,
    grid={2,2},
        extent={{-100,-140},{100,120}})),
    Documentation(revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang and Liam Cochrane:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This block changes the valve position limit based on the
change enabling signal input and the demand flexibility mode.
</p>
<p>
The input <code>cooValLimCur</code> represents the current value of the
valve position limit and the output <code>cooValLimCom</code> is the
commanded valve position limit.
</p>
<p>
The demand flexibility mode input <code>demFleMod</code> can be: <i>1</i>
(default mode), <i>2</i> (load-shed mode), or <i>3</i> (load-rebound mode).
</p>
<p>
This block conducts a valve position limit change to output the commanded
valve position limit <code>cooValLimCom</code> as follows if the multiple-step
setpoint change flag <code>use_mulSteSetCha = true</code>:
</p>
<table summary=\"summary\" border=\"1\">
<tr>
<th>demFleMod</th>
<th>cooValLimCom if uEna=true</th>
<th>cooValLimCom if uEna=false</th>
</tr>
<tr>
<td>1</td>
<td>cooValLimDef</td>
<td>cooValLimDef</td>
</tr>
<tr>
<td>2</td>
<td>min(cooValLimDef, max(cooValLimTarShe, cooValLimCur - delCooValLimShe))</td>
<td>min(cooValLimDef, max(cooValLimTarShe, cooValLimCur))</td>
</tr>
<tr>
<td>3</td>
<td>min(cooValLimDef, max(cooValLimTarShe, cooValLimCur + delCooValLimReb))</td>
<td>min(cooValLimDef, max(cooValLimTarShe, cooValLimCur))</td>
</tr>
</table>
<p>
This block conducts a valve position limit change to output the commanded
valve position limit <code>cooValLimCom</code> as follows if the multiple-step
setpoint change flag <code>use_mulSteSetCha = false</code>:
</p>
<table summary=\"summary\" border=\"1\">
<tr>
<th>demFleMod</th>
<th>cooValLimCom if uEna=true</th>
<th>cooValLimCom if uEna=false</th>
</tr>
<tr>
<td>1</td>
<td>cooValLimDef</td>
<td>cooValLimDef</td>
</tr>
<tr>
<td>2</td>
<td>cooValLimTarShe</td>
<td>min(cooValLimDef, max(cooValLimTarShe, cooValLimCur))</td>
</tr>
<tr>
<td>3</td>
<td>cooValLimDef</td>
<td>min(cooValLimDef, max(cooValLimTarShe, cooValLimCur))</td>
</tr>
</table>
<p>
Note:
</p>
<ul>
<li>
<code>cooValLimDef &gt;= cooValLimTarShe</code> must hold.
</li>
<li>
The output <code>cooValLimCom</code> is intended to be received by a
downstream cooling coil valve controller, which will process the valve
position limit change and pass its new valve position limit back to the input
<code>cooValLimCur</code>, completing a full control loop.
</li>
<li>
Within each demand flexibility mode, the changes of both
<code>cooValLimCur</code> and <code>cooValLimCom</code> will occur in only one
direction: either increasing or decreasing. The direction can only change when
the demand flexibility mode changes.
</li>
</ul>
</html>"));
end Adjustment;
