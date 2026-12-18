within Buildings.Controls.OBC.CDL.Discrete.Validation;
model FirstOrderHoldNonMultipleStartTime
  "Validation model for FirstOrderHold with start time not an integer multiple of samplePeriod"
  Buildings.Controls.OBC.CDL.Discrete.FirstOrderHold firOrdHol(
    final samplePeriod=1.0)
    "First order hold block with samplePeriod = 1.0 s"
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Ramp ram(
    final duration=5.0,
    final height=10.0,
    final offset=0.0,
    final startTime=0.0)
    "Linear ramp input u(t) = 2*t"
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));

equation
  connect(ram.y, firOrdHol.u)
    annotation (Line(points={{-18,0},{18,0}}, color={0,0,127}));
  annotation (
    experiment(
      StartTime=0.7,
      StopTime=4.7,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Discrete/Validation/FirstOrderHoldNonMultipleStartTime.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Discrete.FirstOrderHold\">
Buildings.Controls.OBC.CDL.Discrete.FirstOrderHold</a>
when <code>StartTime</code> (<i>0.7</i> s) is not an integer multiple of
<code>samplePeriod</code> (<i>1.0</i> s).
</p>
<p>
The first sample occurs at <i>t = 1.0</i> s where <code>u = 2.0</code>.
On this first sample, <code>firstTrigger</code> must be <code>true</code> so
that <code>c = 0</code> and the output holds <code>y = 2.0</code> over
<i>t &isin; [1.0, 2.0)</i> s before linearly interpolating between consecutive
samples on <i>t &ge; 2.0</i> s.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jianjun Hu:<br/>
First implementation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4971\">Buildings, #4971</a>.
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
end FirstOrderHoldNonMultipleStartTime;
