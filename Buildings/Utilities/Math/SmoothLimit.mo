within Buildings.Utilities.Math;
block SmoothLimit
  "Once continuously differentiable approximation to the limit function"
  extends Modelica.Blocks.Interfaces.SISO;
  parameter Real deltaX(min=Modelica.Constants.eps) "Width of transition interval";
  parameter Real upper "Upper limit";
  parameter Real lower "Lower limit";
initial equation
  assert(upper > lower,
    "In SmoothLimit, upper must be greater than lower.");
  assert(deltaX > 0 and deltaX <= 5*(upper - lower),
    "In SmoothLimit, deltaX must satisfy 0 < deltaX <= 5*(upper - lower).");
equation
  y = Buildings.Utilities.Math.Functions.smoothLimit(u, lower, upper, deltaX);
  annotation (Icon(graphics={Text(
          extent={{-88,40},{92,-32}},
          textColor={160,160,164},
          textString="smoothLimit()")}),
Documentation(info="<html>
<p>
Once continuously differentiable approximation to the <i>limit(.,.)</i> function.
</p>
<p>
Because <a href=\"modelica://Buildings.Utilities.Math.Functions.smoothMax\">
Buildings.Utilities.Math.Functions.smoothMax</a> and
<a href=\"modelica://Buildings.Utilities.Math.Functions.smoothMin\">
Buildings.Utilities.Math.Functions.smoothMin</a> can overshoot by up to approximately
<i>0.087 &Delta;x</i>, as illustrated in
<a href=\"modelica://Buildings.Utilities.Math.Examples.SmoothMin\">
Buildings.Utilities.Math.Examples.SmoothMin</a>, the lower and upper thresholds are shifted
inward by <i>0.1 &Delta;x</i>.
With <i>0 &lt; &Delta;x &le; 5 (upper - lower)</i>, the output is bounded in
<i>[lower, upper]</i>.
</p>
</html>",
revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Added parameter bounds and assertions on <code>deltaX</code>, <code>lower</code>, and <code>upper</code>, and clarified bounds in documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
March 12, 2015, by Filip Jorissen:<br/>
Added documentation reference demonstrating overshoot.
</li>
<li>
July 14, 2010, by Wangda Zuo, Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));
end SmoothLimit;
