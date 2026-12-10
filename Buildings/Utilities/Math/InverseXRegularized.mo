within Buildings.Utilities.Math;
block InverseXRegularized
  "Function that approximates 1/x by a twice continuously differentiable function"
  extends Modelica.Blocks.Interfaces.SISO;
  parameter Real delta(min=Modelica.Constants.eps)
    "Abscissa value below which approximation occurs";
initial equation
  assert(delta > 0, "In InverseXRegularized, delta must be strictly positive.");
equation
  y = Buildings.Utilities.Math.Functions.inverseXRegularized(x=u, delta=delta);
  annotation (Documentation(info="<html>
<p>Function that approximates <i>y=1 &frasl; x</i> inside the interval <i>-&delta; &le; x &le; &delta;</i>. The approximation is twice continuously differentiable with a bounded derivative on the whole real line. </p>
<p>See the package <code>Examples</code> for the graph. </p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Set lower bound on <code>delta</code> to <code>Modelica.Constants.eps</code> and added assertion to prevent division by zero.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
November 29, 2013, by Marcus Fuchs:<br/>
Implementation based on Functions.inverseXRegularized.
</li>
</ul>
</html>"), Icon(graphics={   Text(
          extent={{-90,36},{90,-36}},
          textColor={160,160,164},
          textString="inverseXRegularized()")}));
end InverseXRegularized;
