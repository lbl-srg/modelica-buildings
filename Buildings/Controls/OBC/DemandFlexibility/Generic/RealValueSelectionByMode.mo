within Buildings.Controls.OBC.DemandFlexibility.Generic;
block RealValueSelectionByMode "Real value selection by mode"

  parameter Boolean use_pre
    "True: the pre-cool or pre-heat mode is used";
  parameter Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode airConMod(
    start=Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating)
    "Air conditioning mode"
    annotation (Dialog(enable = use_pre));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput uDef
    "Input value for the default mode"
    annotation (Placement(transformation(extent={{-200,-20},{-160,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uPre if use_pre
    "Input value for the pre-cool or pre-heat mode"
    annotation (Placement(transformation(extent={{-200,20},{-160,60}}),
        iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uReb
    "Input value for the load-rebound mode"
    annotation (Placement(transformation(extent={{-200,-100},{-160,-60}}),
        iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uShe
    "Input value for the load-shed mode"
    annotation (Placement(transformation(extent={{-200,-60},{-160,-20}}),
        iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput demFleMod
    "Demand flexibility mode; 1 = default, 2 = load-shed, 3 = load-rebound, 4 = pre-cool, 5 = pre-heat"
    annotation (Placement(transformation(extent={{-200,60},{-160,100}}),
        iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput y
    "Output value based on the demand flexibility mode"
    annotation (Placement(transformation(extent={{140,-20},{180,20}}),
        iconTransformation(extent={{100,-20},{140,20}})));
protected
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter pasThrDef(final k=1)
    if not use_pre
    "Simple pass-through block for the default mode input value"
    annotation (Placement(transformation(extent={{20,20},{40,40}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swiPre if use_pre
    "True: output the value for the pre-cool or pre-heat mode; False: output the value for the default mode"
    annotation (Placement(transformation(extent={{20,110},{40,130}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swiShe
    "True: output the value for the load-shed mode; False: output the value for other demand flexibility modes"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swiReb
    "True: output the value for the load-rebound mode; False: output the value for other demand flexibility modes"
    annotation (Placement(transformation(extent={{100,-70},{120,-50}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquPre if use_pre
    "Check whether it is the pre-cool mode during cooling or the pre-heat mode during heating"
    annotation (Placement(transformation(extent={{-20,80},{0,100}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquShe
    "Check whether it is the load-shed mode"
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntShe(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.loadShed)
    "Integer constant for the load-shed mode"
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquReb
    "Check whether it is the load-rebound mode"
    annotation (Placement(transformation(extent={{-40,-90},{-20,-70}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntReb(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.loadRebound)
    "Integer constant for the load-rebound mode"
    annotation (Placement(transformation(extent={{-80,-110},{-60,-90}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntPreCoo(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.preCool)
    if use_pre and airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "Integer constant for the pre-cool mode"
    annotation (Placement(transformation(extent={{-100,60},{-80,80}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntPreHea(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.preHeat)
    if use_pre and airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "Integer constant for the pre-heat mode"
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
equation
  connect(uPre, swiPre.u1)
    annotation (Line(points={{-180,40},{-150,40},{-150,128},{18,128}},
      color={0,0,127}));
  connect(swiReb.y, y)
    annotation (Line(points={{122,-60},{130,-60},{130,0},{160,0}},
      color={0,0,127}));
  connect(intEquPre.y, swiPre.u2)
    annotation (Line(points={{2,90},{10,90},{10,120},{18,120}},   color={255,0,255}));
  connect(conIntShe.y, intEquShe.u2)
    annotation (Line(points={{-58,-30},{-50,-30},{-50,-18},{-42,-18}},
      color={255,127,0}));
  connect(demFleMod, intEquShe.u1)
    annotation (Line(points={{-180,80},{-110,80},{-110,-10},{-42,-10}},
      color={255,127,0}));
  connect(demFleMod, intEquReb.u1)
    annotation (Line(points={{-180,80},{-110,80},{-110,-80},{-42,-80}},
      color={255,127,0}));
  connect(conIntReb.y, intEquReb.u2)
    annotation (Line(points={{-58,-100},{-50,-100},{-50,-88},{-42,-88}},
      color={255,127,0}));
  connect(intEquShe.y, swiShe.u2)
    annotation (Line(points={{-18,-10},{20,-10},{20,0},{58,0}}, color={255,0,255}));
  connect(intEquReb.y, swiReb.u2)
    annotation (Line(points={{-18,-80},{40,-80},{40,-60},{98,-60}},
      color={255,0,255}));
  connect(uShe, swiShe.u1)
    annotation (Line(points={{-180,-40},{-120,-40},{-120,8},{58,8}}, color={0,0,127}));
  connect(uReb, swiReb.u1)
    annotation (Line(points={{-180,-80},{-120,-80},{-120,-52},{98,-52}}, color={0,0,127}));
  connect(swiPre.y, swiShe.u3)
    annotation (Line(points={{42,120},{50,120},{50,-8},{58,-8}}, color={0,0,127}));
  connect(swiShe.y, swiReb.u3)
    annotation (Line(points={{82,0},{90,0},{90,-68},{98,-68}}, color={0,0,127}));
  connect(uDef, swiPre.u3)
    annotation (Line(points={{-180,0},{-140,0},{-140,112},{18,112}},
      color={0,0,127}));
  connect(demFleMod, intEquPre.u1)
    annotation (Line(points={{-180,80},{-110,80},{-110,90},{-22,90}},
      color={255,127,0}));
  connect(uDef, pasThrDef.u)
    annotation (Line(points={{-180,0},{-140,0},{-140,30},{18,30}},
      color={0,0,127}));
  connect(pasThrDef.y, swiShe.u3)
    annotation (Line(points={{42,30},{50,30},{50,-8},{58,-8}}, color={0,0,127}));
  connect(conIntPreCoo.y, intEquPre.u2) annotation (Line(points={{-78,70},{-60,70},
          {-60,82},{-22,82}}, color={255,127,0}));
  connect(conIntPreHea.y, intEquPre.u2) annotation (Line(points={{-38,50},{-30,50},
          {-30,82},{-22,82}}, color={255,127,0}));
  annotation (defaultComponentName="reaValSelByMod",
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
    extent={{-160,-120},{140,140}},
    grid={2,2})),
    Documentation(info="<html>
<p>
This block selects the Real output <code>y</code> from the Real inputs for the
default mode (<code>uDef</code>), load-shed mode (<code>uShe</code>), load-rebound
mode (<code>uReb</code>), and pre-cool or pre-heat mode (<code>uPre</code>). The
selection is based on the integer demand flexibility mode input
<code>demFleMod</code>, the Boolean parameter <code>use_pre</code>, and the air
conditioning mode parameter <code>airConMod</code>, according to the following table:
</p>
<table border=\"1\" summary=\"Output selection by demand flexibility mode\">
<tr>
<th>Demand flexibility mode</th>
<th>Output <code>y</code></th>
</tr>
<tr>
<td><code>default = 1</code></td>
<td><code>uDef</code></td>
</tr>
<tr>
<td><code>loadShed = 2</code></td>
<td><code>uShe</code></td>
</tr>
<tr>
<td><code>loadRebound = 3</code></td>
<td><code>uReb</code></td>
</tr>
<tr>
<td><code>preCool = 4</code></td>
<td>
<code>uPre</code> if <code>use_pre = true</code> and
<code>airConMod = AirConditioningMode.Cooling</code>; otherwise <code>uDef</code>.
</td>
</tr>
<tr>
<td><code>preHeat = 5</code></td>
<td>
<code>uPre</code> if <code>use_pre = true</code> and
<code>airConMod = AirConditioningMode.Heating</code>; otherwise <code>uDef</code>.
</td>
</tr>
</table>
<p>
If <code>use_pre = false</code>, the input <code>uPre</code> is not present. For any
value of <code>demFleMod</code> not listed above, the output is <code>y = uDef</code>.
The demand flexibility mode constants are defined in
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes\">Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes</a>,
and the air conditioning modes are defined in
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode\">Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode</a>.
</p>
</html>", revisions="<html>
<ul>
<li>
June 11, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end RealValueSelectionByMode;
