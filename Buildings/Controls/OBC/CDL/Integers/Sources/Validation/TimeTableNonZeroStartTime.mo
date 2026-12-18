within Buildings.Controls.OBC.CDL.Integers.Sources.Validation;
model TimeTableNonZeroStartTime
  "Validation model for TimeTable with non-zero start time and data values exceeding period"
  Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable tabLarVal(
    table=[
      0,10;
      1,20;
      3,30],
    period=5)
    "Time table whose first-row data value exceeds period"
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable tabShi(
    table=[
      0,1,4;
      1,2,2;
      3,0,-1],
    period=5)
    "Time table started at a non-zero start time that is not a multiple of period"
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  annotation (
    experiment(
      StartTime=2.0,
      StopTime=12.0,
      Tolerance=1e-6),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Integers/Sources/Validation/TimeTableNonZeroStartTime.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable\">
Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable</a>
with a non-zero start time that is not a multiple of <code>period</code>,
and with data values in the first row that exceed <code>period</code>.
</p>
<ul>
<li>
<code>tabLarVal</code> has a first-row data value (<code>10</code>) greater than
<code>period = 5</code> while its last time stamp (<code>3</code>) is smaller
than <code>period</code>. This verifies that the period assertion checks
<code>timeStamps[end]</code> rather than <code>table[1,end]</code>.
</li>
<li>
<code>tabShi</code> starts at <code>StartTime = 2.0</code> with
<code>period = 5</code>, verifying that <code>getIndex</code> aligns table
lookups with <code>time - t0</code> and wraps cleanly at periodic boundaries.
</li>
</ul>
</html>",
      revisions="<html>
<ul>
<li>
December 17, 2026, by Jianjun Hu:<br/>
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
end TimeTableNonZeroStartTime;
