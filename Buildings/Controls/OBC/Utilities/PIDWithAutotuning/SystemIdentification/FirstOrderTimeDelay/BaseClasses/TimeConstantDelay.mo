within Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses;
block TimeConstantDelay
  "Calculate the time constant and the time delay of a first-order plus time-delay model"
  parameter Real yHig(min=1E-6)
    "Higher value for the output (assuming the reference output is 0)";
  parameter Real yLow(min=1E-6)
    "Lower value for the output (assuming the reference output is 0)";
  parameter Real deaBan(min=1E-6)
    "Deadband for holding the output value";
  Buildings.Controls.OBC.CDL.Interfaces.RealInput tOn(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Length for the on period"
    annotation (Placement(transformation(extent={{-220,100},{-180,140}}),
        iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput k
    "Gain"
    annotation (Placement(transformation(extent={{-220,-10},{-180,30}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput rat
    "Ratio between the time constant and the time delay"
    annotation (Placement(transformation(extent={{-220,-70},{-180,-30}}),
        iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput T(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Time constant"
    annotation (Placement(transformation(extent={{180,90},{220,130}}),
        iconTransformation(extent={{100,60},{140,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput L(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Time delay"
    annotation (Placement(transformation(extent={{180,-10},{220,30}}),
        iconTransformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput triFai
    "True when an error occurs in the autotuning process"
    annotation (Placement(transformation(extent={{180,-150},{220,-110}}),
    iconTransformation(extent={{100,-100},{140,-60}})));
protected
  constant Real eps=1E-6
    "Small positive number to avoid division by zero";
  Buildings.Controls.OBC.CDL.Reals.Abs absGai "Absolute value of the gain"
    annotation (Placement(transformation(extent={{-160,0},{-140,20}})));
  Buildings.Controls.OBC.CDL.Reals.Exp exp
    "Exponential value of the ratio between time constant and the time delay"
    annotation (Placement(transformation(extent={{-160,-60},{-140,-40}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yHigSig(
    final k=yHig)
    "Higher value for the output"
    annotation (Placement(transformation(extent={{-160,60},{-140,80}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yLowSig(
    final k=yLow)
    "Lower value for the output"
    annotation (Placement(transformation(extent={{-100,60},{-80,80}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant relDeaBan(
    final k=deaBan)
    "Dead band of the relay controller"
    annotation (Placement(transformation(extent={{-100,0},{-80,20}})));
  Buildings.Controls.OBC.CDL.Reals.Add add1
    "Sum of the inputs"
    annotation (Placement(transformation(extent={{80,-20},{100,0}})));
  Buildings.Controls.OBC.CDL.Reals.Add add2
    "Sum of the higher value for the output and the lower value for the output"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  Buildings.Controls.OBC.CDL.Reals.Divide div1
    "Quotient of deadband divided by the absolute value of the gain"
    annotation (Placement(transformation(extent={{-20,-20},{0,0}})));
  Buildings.Controls.OBC.CDL.Reals.Divide div2
    "Blocks that calculates input 1 divided by input 2"
    annotation (Placement(transformation(extent={{120,-80},{140,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Divide div3
    "Blocks that calculates the time constant"
    annotation (Placement(transformation(extent={{40,100},{60,120}})));
  Buildings.Controls.OBC.CDL.Reals.Multiply mul1
    "Product of the two inputs"
    annotation (Placement(transformation(extent={{40,50},{60,70}})));
  Buildings.Controls.OBC.CDL.Reals.Multiply mul2
    "Blocks that calculates time delay"
    annotation (Placement(transformation(extent={{100,120},{120,140}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub1
    "Blocks that calculates the difference of the two inputs"
    annotation (Placement(transformation(extent={{40,-80},{60,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub2
    "Blocks that calculates the difference of the two inputs"
    annotation (Placement(transformation(extent={{40,-40},{60,-20}})));
  Buildings.Controls.OBC.CDL.Reals.Log log
    "Natural logarithm of the input"
    annotation (Placement(transformation(extent={{-40,-90},{-20,-70}})));
  Buildings.Controls.OBC.CDL.Reals.Max max1
    "Ensure argument of the log function exceeds one"
    annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con(
    final k=eps)
    "Small positive constant"
    annotation (Placement(transformation(extent={{-160,-110},{-140,-90}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant conLogMin(
    final k=1 + eps)
    "Lower bound for logarithm input"
    annotation (Placement(transformation(extent={{-160,-85},{-140,-65}})));
  Buildings.Controls.OBC.CDL.Reals.Max maxGai
    "Guard absolute gain against zero"
    annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Max maxSub1
    "Guard denominator of div2 against zero"
    annotation (Placement(transformation(extent={{80,-80},{100,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Max maxRat
    "Ensure positive delay ratio for output L"
    annotation (Placement(transformation(extent={{60,125},{80,145}})));
  Buildings.Controls.OBC.CDL.Reals.AddParameter subOne(
    final p=-1)
    "Difference between div2 output and one"
    annotation (Placement(transformation(extent={{-120,-135},{-100,-115}})));
  Buildings.Controls.OBC.CDL.Reals.Min min1
    "Minimum of log margin and delay ratio"
    annotation (Placement(transformation(extent={{-80,-150},{-60,-130}})));
  Buildings.Controls.OBC.CDL.Reals.Min min2
    "Minimum of absolute gain and sub1 denominator"
    annotation (Placement(transformation(extent={{-80,-120},{-60,-100}})));
  Buildings.Controls.OBC.CDL.Reals.Min minAll
    "Minimum validity margin across all inputs"
    annotation (Placement(transformation(extent={{-30,-140},{-10,-120}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greVal(
    final t=eps)
    "Check if all validity conditions are satisfied"
    annotation (Placement(transformation(extent={{30,-140},{50,-120}})));
  Buildings.Controls.OBC.CDL.Logical.Not notVal
    "True when tuning parameters are invalid"
    annotation (Placement(transformation(extent={{90,-140},{110,-120}})));
equation
  connect(absGai.u, k)
    annotation (Line(points={{-162,10},{-200,10}}, color={0,0,127}));
  connect(rat, exp.u)
    annotation (Line(points={{-200,-50},{-162,-50}},color={0,0,127}));
  connect(relDeaBan.y, div1.u1) annotation (Line(points={{-78,10},{-40,10},{-40,
          -4},{-22,-4}}, color={0,0,127}));
  connect(sub2.u1, div1.y) annotation (Line(points={{38,-24},{20,-24},{20,-10},
          {2,-10}}, color={0,0,127}));
  connect(sub2.u2, yLowSig.y) annotation (Line(points={{38,-36},{-70,-36},{-70,70},
          {-78,70}}, color={0,0,127}));
  connect(yHigSig.y, add2.u1) annotation (Line(points={{-138,70},{-130,70},{-130,
          46},{-62,46}}, color={0,0,127}));
  connect(add2.u2, yLowSig.y) annotation (Line(points={{-62,34},{-70,34},{-70,70},
          {-78,70}},color={0,0,127}));
  connect(add2.y, mul1.u2) annotation (Line(points={{-38,40},{-20,40},{-20,54},
          {38,54}},
          color={0,0,127}));
  connect(exp.y, mul1.u1) annotation (Line(points={{-138,-50},{-30,-50},{-30,66},
          {38,66}}, color={0,0,127}));
  connect(sub2.y, add1.u2) annotation (Line(points={{62,-30},{70,-30},{70,-16},{
          78,-16}}, color={0,0,127}));
  connect(add1.u1, mul1.y) annotation (Line(points={{78,-4},{70,-4},{70,60},{62,
          60}}, color={0,0,127}));
  connect(sub1.y, maxSub1.u1)
    annotation (Line(points={{62,-70},{78,-64}}, color={0,0,127}));
  connect(con.y, maxSub1.u2)
    annotation (Line(points={{-138,-100},{70,-100},{70,-76},{78,-76}}, color={0,0,127}));
  connect(maxSub1.y, div2.u2)
    annotation (Line(points={{102,-70},{118,-76}}, color={0,0,127}));
  connect(div2.u1, add1.y) annotation (Line(points={{118,-64},{110,-64},{110,
          -10},{102,-10}},
                      color={0,0,127}));
  connect(tOn, div3.u1) annotation (Line(points={{-200,120},{-140,120},{-140,116},
          {38,116}}, color={0,0,127}));
  connect(div3.y, T) annotation (Line(points={{62,110},{200,110}},
        color={0,0,127}));
  connect(div3.y, mul2.u2)
    annotation (Line(points={{62,110},{80,110},{80,124},{98,124}}, color={0,0,127}));
  connect(rat, maxRat.u1)
    annotation (Line(points={{-200,-50},{-170,-50},{-170,141},{58,141}}, color={0,0,127}));
  connect(con.y, maxRat.u2)
    annotation (Line(points={{-138,-100},{-130,-100},{-130,129},{58,129}}, color={0,0,127}));
  connect(maxRat.y, mul2.u1)
    annotation (Line(points={{82,135},{98,136}}, color={0,0,127}));
  connect(mul2.y, L) annotation (Line(points={{122,130},{130,130},{130,10},{200,
          10}},  color={0,0,127}));
  connect(sub1.u2, div1.y) annotation (Line(points={{38,-76},{20,-76},{20,-10},
          {2,-10}},color={0,0,127}));
  connect(absGai.y, maxGai.u1)
    annotation (Line(points={{-138,10},{-110,10},{-110,-14},{-102,-14}}, color={0,0,127}));
  connect(con.y, maxGai.u2)
    annotation (Line(points={{-138,-100},{-120,-100},{-120,-26},{-102,-26}}, color={0,0,127}));
  connect(maxGai.y, div1.u2)
    annotation (Line(points={{-78,-20},{-22,-16}}, color={0,0,127}));
  connect(yHigSig.y, sub1.u1) annotation (Line(points={{-138,70},{-130,70},{
          -130,-64},{38,-64}},
                          color={0,0,127}));
  connect(log.y, div3.u2) annotation (Line(points={{-18,-80},{10,-80},{10,104},
          {38,104}},color={0,0,127}));
  connect(div2.y, max1.u1) annotation (Line(points={{142,-70},{160,-70},{160,
          -100},{-100,-100},{-100,-74},{-82,-74}},
                                          color={0,0,127}));
  connect(log.u, max1.y)
    annotation (Line(points={{-42,-80},{-58,-80}},   color={0,0,127}));
  connect(conLogMin.y, max1.u2)
    annotation (Line(points={{-138,-75},{-120,-75},{-120,-86},{-82,-86}}, color={0,0,127}));
  connect(div2.y, subOne.u)
    annotation (Line(points={{142,-70},{160,-70},{160,-125},{-122,-125}}, color={0,0,127}));
  connect(subOne.y, min1.u1)
    annotation (Line(points={{-98,-125},{-90,-125},{-90,-134},{-82,-134}}, color={0,0,127}));
  connect(rat, min1.u2)
    annotation (Line(points={{-200,-50},{-170,-50},{-170,-146},{-82,-146}}, color={0,0,127}));
  connect(absGai.y, min2.u1)
    annotation (Line(points={{-138,10},{-110,10},{-110,-104},{-82,-104}}, color={0,0,127}));
  connect(sub1.y, min2.u2)
    annotation (Line(points={{62,-70},{66,-70},{66,-116},{-82,-116}}, color={0,0,127}));
  connect(min1.y, minAll.u2)
    annotation (Line(points={{-58,-140},{-44,-140},{-44,-136},{-32,-136}}, color={0,0,127}));
  connect(min2.y, minAll.u1)
    annotation (Line(points={{-58,-110},{-44,-110},{-44,-124},{-32,-124}}, color={0,0,127}));
  connect(minAll.y, greVal.u)
    annotation (Line(points={{-8,-130},{28,-130}}, color={0,0,127}));
  connect(greVal.y, notVal.u)
    annotation (Line(points={{52,-130},{88,-130}}, color={255,0,255}));
  connect(notVal.y, triFai)
    annotation (Line(points={{112,-130},{200,-130}}, color={255,0,255}));
  annotation (
        defaultComponentName = "timConDel",
        Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,140},{100,100}},
          textString="%name",
          textColor={0,0,255})}), Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-180,
            -160},{180,160}})),
    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Guarded divisions by zero and logarithm bounds, made <code>triFai</code> stateless across all validity conditions, and corrected equation for <code>T</code> in documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
March 8, 2024, by Michael Wetter:<br/>
Changed deadband to be consistent within the package.
</li>
<li>
June 1, 2022, by Sen Huang:<br/>
First implementation.<br/>
</li>
</ul>
</html>", info="<html>
<p>
This block calculates the time constant and the time delay of a first-order plus time-delay (FOPTD) model.
</p>
<h4>Main equations</h4>
<p>
The time constant, <code>T</code>, is calculated by
</p>
<p align=\"center\" style=\"font-style:italic;\">
T = t<sub>on</sub>/(ln((&delta;/|k|-y<sub>low</sub>+exp(&tau;/(1 - &tau;))(y<sub>hig</sub> + y<sub>low</sub>))/(y<sub>hig</sub>-&delta;/|k|))),
</p>
<p>
where <i>y<sub>hig</sub></i> and <i>y<sub>low</sub></i> are constants related to
an asymmetric relay output.
<code>t<sub>on</sub></code> is the length of the on period of the same asymmetric relay output.
<code>&delta;</code> is the dead band of the same asymmetric relay output.
<code>k</code> is the gain of this FOPTD model.
<code>&tau;</code> is the normalized time delay.
</p>
<p>
The time delay, <code>L</code>, is calculated by
</p>
<p align=\"center\" style=\"font-style:italic;\">
L = T &tau;/(1 - &tau;),
</p>
<h4>References</h4>
<p>
J. Berner (2017).
<a href=\"https://lucris.lub.lu.se/ws/portalfiles/portal/33100749/ThesisJosefinBerner.pdf\">
\"Automatic Controller Tuning using Relay-based Model Identification.\"</a>
Department of Automatic Control, Lund University.
</p>
</html>"));
end TimeConstantDelay;
