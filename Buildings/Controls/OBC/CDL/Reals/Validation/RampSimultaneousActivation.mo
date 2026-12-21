within Buildings.Controls.OBC.CDL.Reals.Validation;
model RampSimultaneousActivation
  "Validation model for Ramp when active and input u step simultaneously"
  Buildings.Controls.OBC.CDL.Reals.Ramp ram(
    final raisingSlewRate=0.2,
    final fallingSlewRate=-0.2)
    "Ramp block with symmetric slew rate +/- 0.2 1/s"
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.TimeTable tabInp(
    table=[
      0, 0.0;
      2, 1.0;
      10, 0.0;
      18, 0.0],
    smoothness=Buildings.Controls.OBC.CDL.Types.Smoothness.ConstantSegments,
    extrapolation=Buildings.Controls.OBC.CDL.Types.Extrapolation.HoldLastPoint)
    "Input signal stepping 0 -> 1 at t=2 s and 1 -> 0 at t=10 s"
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable tabAct(
    table=[
      0, 0;
      2, 1;
      8, 0;
      10, 1],
    period=20)
    "Activation signal switching true simultaneously with u steps at t=2 s and t=10 s"
    annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));

equation
  connect(tabInp.y[1], ram.u)
    annotation (Line(points={{-18,30},{0,30},{0,0},{18,0}}, color={0,0,127}));
  connect(tabAct.y[1], ram.active)
    annotation (Line(points={{-18,-30},{0,-30},{0,-8},{18,-8}}, color={255,0,255}));
  annotation (
    experiment(
      StopTime=18.0,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Reals/Validation/RampSimultaneousActivation.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Reals.Ramp\">
Buildings.Controls.OBC.CDL.Reals.Ramp</a>
when the <code>active</code> input switches from <code>false</code> to
<code>true</code> simultaneously with a step change in <code>u</code>.
</p>
<ul>
<li>
At <i>t = 2</i> s, <code>active</code> becomes <code>true</code> and
<code>u</code> steps from <code>0</code> to <code>1</code>. Output
<code>y</code> must ramp smoothly from <code>0</code> to <code>1</code> at
<code>0.2</code> s<sup>-1</sup> over <i>t &isin; [2, 7]</i> s rather than
jumping immediately to <code>1</code>.
</li>
<li>
At <i>t = 10</i> s, after <code>active</code> was <code>false</code> on
<i>[8, 10)</i> s, <code>active</code> becomes <code>true</code> simultaneously
with <code>u</code> stepping from <code>1</code> to <code>0</code>. Output
<code>y</code> must ramp smoothly down from <code>1</code> to <code>0</code>
at <code>-0.2</code> s<sup>-1</sup> over <i>t &isin; [10, 15]</i> s.
</li>
</ul>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jianjun Hu:<br/>
First implementation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
</li>
</ul>
</html>"),
    Icon(
      graphics={
        Ellipse(
          lineColor={75,138,73},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          extent={{-100,-100},{100,100}}),
        Polygon(
          lineColor={0,0,255},
          fillColor={75,138,73},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid,
          points={{-36,60},{64,0},{-36,-60},{-36,60}})}));
end RampSimultaneousActivation;
