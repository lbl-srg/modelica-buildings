within Buildings.Utilities.Math.Functions;
function smoothLimit
  "Once continuously differentiable approximation to the limit function"
  extends Modelica.Icons.Function;
  input Real x "Variable";
  input Real l "Low limit";
  input Real u "Upper limit";
  input Real deltaX "Width of transition interval";
  output Real y "Result";

protected
  Real cor = deltaX/10;
algorithm
  y := Buildings.Utilities.Math.Functions.smoothMin(
         Buildings.Utilities.Math.Functions.smoothMax(
           x, l + cor, deltaX),
         u - cor, deltaX);
  annotation (smoothOrder = 1, Inline=true,
  Documentation(info="<html>
<p>
Once continuously differentiable approximation to the <code>limit(.,.)</code> function.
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
Consequently, the output is bounded in <i>[l, u]</i> provided that
<i>0 &le; &Delta;x &le; 5 (u - l)</i>. For larger values of <i>&Delta;x</i> or for
<i>&Delta;x &lt; 0</i>, the limits <i>[l, u]</i> need not be respected.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Corrected swapped arguments <code>cor</code> and <code>deltaX</code>, and clarified bounds in documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
July 21, 2025 by Hongxiang Fu:<br/>
Made the function inlined.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4278\">#4278</a>.
</li>
<li>
March 12, 2015, by Filip Jorissen:<br/>
Added documentation reference demonstrating overshoot.
</li>
<li>
February 5, 2015, by Filip Jorissen:<br/>
Added <code>smoothOrder = 1</code>.
</li>
<li>
Sept 1, 2010, by Michael Wetter:<br/>
Changed scaling to make sure that bounds are never violated.
</li>
<li>
July 14, 2010, by Wangda Zuo, Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));
end smoothLimit;
