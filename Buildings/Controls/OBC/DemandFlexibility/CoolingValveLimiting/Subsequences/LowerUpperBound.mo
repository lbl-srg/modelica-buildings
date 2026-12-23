within Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences;
block LowerUpperBound "Lower upper bound"

  parameter Integer nAHU(min=1)
    "Number of air handling units";
  parameter Real cooValLimDef[nAHU](each unit="1")
    "Default valve position limit";
  parameter Real cooValLimTarShe[nAHU](each unit="1")
    "Target valve position limit for the load-shed mode";
  parameter Real cooValDel_small(
    min=0,
    unit="1")=0.005
    "A small valve position delta, used to reduce the effects of rounding errors when comparing the current valve position limit to the valve position limit bounds"
    annotation (Dialog(group="Valve position limit parameters"));

  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput demFleMod
    "Demand flexibility mode; 1 = default, 2 = load-shed, 3 = load-rebound"
    annotation (Placement(transformation(extent={{-240,60},{-200,100}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput cooValLimCur[nAHU](each unit="1")
    "Current valve position limit" annotation (Placement(transformation(extent={{-240,0},
            {-200,40}}),    iconTransformation(extent={{-140,0},{-100,40}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput reach_lowUppBou[nAHU]
    "Reach the lower or upper bound" annotation (Placement(transformation(
          extent={{200,-20},{240,20}}), iconTransformation(extent={{100,-20},{
            140,20}})));
protected
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntShe(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.loadShed)
    "Integer constant for the load-shed mode"
    annotation (Placement(transformation(extent={{-100,0},{-80,20}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquShe
    "Check whether it is the load-shed mode"
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRepShe(
    final nout=nAHU)
    "Repeat the boolean scalar for being in the load-shed mode"
    annotation (Placement(transformation(extent={{0,20},{20,40}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRepReb(
    final nout=nAHU)
    "Repeat the boolean scalar for being in the load-rebound mode"
    annotation (Placement(transformation(extent={{20,60},{40,80}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquReb
    "Check whether it is the load-rebound mode"
    annotation (Placement(transformation(extent={{-40,60},{-20,80}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntReb(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.loadRebound)
    "Integer constant for the load-rebound mode"
    annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  Buildings.Controls.OBC.CDL.Reals.LessThreshold               lesCooValLimTarShe[nAHU](t=
        cooValLimTarShe + fill(cooValDel_small, nAHU),           final h=fill(
        0.5*cooValDel_small, nAHU))
    "The current valve position limit is less than the load-shed target valve position limit during the load-shed mode"
    annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold               greCooValLimDefReb[nAHU](t=
        cooValLimDef - fill(cooValDel_small, nAHU),                 final h=
        fill(0.5*cooValDel_small, nAHU))
    "The current valve position limit is greater than the default valve position limit during the load-rebound mode"
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  Buildings.Controls.OBC.CDL.Logical.And reaCooValLimTarShe[nAHU]
    "In the load-shed mode, the current valve position limit has reached the load-shed target valve position limit"
    annotation (Placement(transformation(extent={{80,-80},{100,-60}})));
  Buildings.Controls.OBC.CDL.Logical.And reaCooValLimDef[nAHU]
    "In the load-rebound mode, the current valve position limit has reached the default valve position limit"
    annotation (Placement(transformation(extent={{80,0},{100,20}})));
  Buildings.Controls.OBC.CDL.Logical.Or orReaLimSheReb[nAHU]
    "The current valve position limit has reached a bound during the load-shed mode and the load-rebound mode"
    annotation (Placement(transformation(extent={{140,-40},{160,-20}})));
equation
  connect(demFleMod, intEquShe.u1) annotation (Line(points={{-220,80},{-130,80},
          {-130,30},{-42,30}},
                            color={255,127,0}));
  connect(demFleMod, intEquReb.u1) annotation (Line(points={{-220,80},{-130,80},
          {-130,70},{-42,70}},
                            color={255,127,0}));
  connect(conIntShe.y, intEquShe.u2) annotation (Line(points={{-78,10},{-58,10},
          {-58,22},{-42,22}},
                        color={255,127,0}));
  connect(conIntReb.y, intEquReb.u2) annotation (Line(points={{-78,50},{-60,50},
          {-60,62},{-42,62}},
                        color={255,127,0}));
  connect(intEquShe.y, booScaRepShe.u)
    annotation (Line(points={{-18,30},{-2,30}}, color={255,0,255}));
  connect(intEquReb.y, booScaRepReb.u)
    annotation (Line(points={{-18,70},{18,70}}, color={255,0,255}));
  connect(booScaRepReb.y, reaCooValLimDef.u1) annotation (Line(points={{42,70},
          {60,70},{60,10},{78,10}}, color={255,0,255}));
  connect(greCooValLimDefReb.y, reaCooValLimDef.u2) annotation (Line(points={{-18,
          -10},{60,-10},{60,2},{78,2}}, color={255,0,255}));
  connect(booScaRepShe.y, reaCooValLimTarShe.u1) annotation (Line(points={{22,
          30},{40,30},{40,-70},{78,-70}}, color={255,0,255}));
  connect(lesCooValLimTarShe.y, reaCooValLimTarShe.u2) annotation (Line(points=
          {{-18,-50},{20,-50},{20,-78},{78,-78}}, color={255,0,255}));
  connect(reaCooValLimDef.y, orReaLimSheReb.u1) annotation (Line(points={{102,
          10},{120,10},{120,-30},{138,-30}}, color={255,0,255}));
  connect(reaCooValLimTarShe.y, orReaLimSheReb.u2) annotation (Line(points={{
          102,-70},{120,-70},{120,-38},{138,-38}}, color={255,0,255}));
  connect(orReaLimSheReb.y, reach_lowUppBou) annotation (Line(points={{162,-30},
          {180,-30},{180,0},{220,0}}, color={255,0,255}));
  connect(cooValLimCur, greCooValLimDefReb.u) annotation (Line(points={{-220,20},
          {-160,20},{-160,-10},{-42,-10}}, color={0,0,127}));
  connect(cooValLimCur, lesCooValLimTarShe.u) annotation (Line(points={{-220,20},
          {-160,20},{-160,-50},{-42,-50}}, color={0,0,127}));
  annotation (defaultComponentName="lowUppBou",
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
        extent={{-200,-100},{200,100}})),
    Documentation(revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang and Liam Cochrane:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This block checks whether the current valve position limit
<code>cooValLimCur</code> has reached a lower bound or an upper bound.
</p>
<p>
Parameter <code>cooValLimDef</code> is the default valve position limit.
Parameter <code>cooValLimTarShe</code> is the target valve position limit for
the load-shed mode. Input variable <code>demFleMod</code> is the demand
flexibility mode. Parameter <code>cooValDel_small</code> is a small valve
position delta that is used to reduce the effects of rounding errors.
</p>
<p>
If <code>cooValLimCur</code> satisfies any of the following, the boolean output
variable <code>reach_lowUppBou</code> will become <code>true</code>. Otherwise,
<code>reach_lowUppBou</code> will be <code>false</code>:
</p>
<ul>
<li>
<code>demFleMod = 2</code> and
<code>cooValLimCur &lt; cooValLimTarShe + cooValDel_small</code>
</li>
<li>
or: <code>demFleMod = 3</code> and
<code>cooValLimCur &gt; cooValLimDef - cooValDel_small</code>
</li>
</ul>
</html>"));
end LowerUpperBound;
