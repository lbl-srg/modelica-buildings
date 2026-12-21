within Buildings.Controls.OBC.CDL.Integers.Validation;
model StageBoundary
  "Validation model for Stage at boundary stages and non-default initial stage"

  Buildings.Controls.OBC.CDL.Integers.Stage staHol(
    final n=2,
    final holdDuration=5)
    "Stage block with hold duration reaching top stage and stepping down"
    annotation (Placement(transformation(extent={{20,50},{40,70}})));
  Buildings.Controls.OBC.CDL.Integers.Stage staZerHol(
    final n=2,
    final holdDuration=0)
    "Stage block with zero hold duration reaching top stage and stepping down"
    annotation (Placement(transformation(extent={{20,0},{40,20}})));
  Buildings.Controls.OBC.CDL.Integers.Stage staIni(
    final n=3,
    final holdDuration=5,
    final pre_y_start=2)
    "Stage block initialized at non-default stage pre_y_start=2"
    annotation (Placement(transformation(extent={{20,-50},{40,-30}})));

  Buildings.Controls.OBC.CDL.Reals.Sources.TimeTable inpTab(
    table=[
      0, 0.0;
      1, 0.9;
      11, 0.3;
      20, 0.3],
    smoothness=Buildings.Controls.OBC.CDL.Types.Smoothness.ConstantSegments,
    extrapolation=Buildings.Controls.OBC.CDL.Types.Extrapolation.HoldLastPoint)
    "Input signal that enters top stage, dwells longer than holdDuration, then steps down"
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.TimeTable inpIni(
    table=[
      0, 0.5;
      8, 0.2;
      20, 0.2],
    smoothness=Buildings.Controls.OBC.CDL.Types.Smoothness.ConstantSegments,
    extrapolation=Buildings.Controls.OBC.CDL.Types.Extrapolation.HoldLastPoint)
    "Input signal starting inside stage 2 band before stepping down"
    annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));

equation
  connect(inpTab.y[1], staHol.u)
    annotation (Line(points={{-18,40},{0,40},{0,60},{18,60}}, color={0,0,127}));
  connect(inpTab.y[1], staZerHol.u)
    annotation (Line(points={{-18,40},{0,40},{0,10},{18,10}}, color={0,0,127}));
  connect(inpIni.y[1], staIni.u)
    annotation (Line(points={{-18,-40},{18,-40}}, color={0,0,127}));
  annotation (
    experiment(
      StopTime=20.0,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Integers/Validation/StageBoundary.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Integers.Stage\">
Buildings.Controls.OBC.CDL.Integers.Stage</a>
at boundary stages and with a non-default initial stage.
</p>
<ul>
<li>
<code>staHol</code> has <code>n=2</code> and <code>holdDuration=5</code>.
The input starts at <code>0.0</code>, jumps to <code>0.9</code> at <i>t = 1</i> s
(entering top stage <code>y = 2</code> at <i>t = 5</i> s), remains above the top
threshold past <i>t = 10</i> s (longer than <code>holdDuration</code>), and drops to
<code>0.3</code> at <i>t = 11</i> s. The output must immediately step down to
<code>y = 1</code> at <i>t = 11</i> s without a spurious hold-timer reset at
<i>t = 10</i> s.
</li>
<li>
<code>staZerHol</code> tests the same trajectory with <code>holdDuration=0</code>,
verifying that top stage <code>y = 2</code> does not lock up when the input steps down.
</li>
<li>
<code>staIni</code> starts at <code>pre_y_start = 2</code> with <code>u = 0.5</code>
inside stage 2, verifying that <code>upperThreshold</code> and <code>lowerThreshold</code>
initialize from <code>pre_y_start</code> without spurious transitions.
</li>
</ul>
</html>",
      revisions="<html>
<ul>
<li>
December 17, 2026, by Jianjun Hu:<br/>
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
end StageBoundary;
