within Buildings.Controls.OBC.CDL.Utilities.Validation;
model SunRiseSetCrossMidnight
  "Validation model for SunRiseSet testing polar midnight-sun start and cross-midnight sunset"
  Buildings.Controls.OBC.CDL.Utilities.SunRiseSet sunArc(
    final lat=1.2566370614359,
    final lon=-1.2566370614359,
    final timZon=-18000)
    "Arctic location starting during midnight sun and transitioning to polar night"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  Buildings.Controls.OBC.CDL.Utilities.SunRiseSet sunCroMid(
    final lat=1.08,
    final lon=-0.1,
    final timZon=7200)
    "High-latitude location with time-zone offset shifting summer sunset past civil midnight"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  annotation (
    experiment(
      StartTime=14688000,
      StopTime=15552000,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Utilities/Validation/SunRiseSetCrossMidnight.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Utilities.SunRiseSet\">
Buildings.Controls.OBC.CDL.Utilities.SunRiseSet</a>
starting at day 170 (<i>t = 14688000</i> s, near summer solstice) for 10 days.
</p>
<ul>
<li>
<code>sunArc</code> models an Arctic location (72&deg;N) during polar midnight
sun (<code>sunUp = true</code>).
</li>
<li>
<code>sunCroMid</code> models a 61.9&deg;N location with a civil time-zone
offset (<code>timZon = 7200</code> s, <code>lon = -0.1</code> rad), shifting
local solar noon past 14:20 civil time so summer sunset occurs past civil
midnight (after 24:00).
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
end SunRiseSetCrossMidnight;
