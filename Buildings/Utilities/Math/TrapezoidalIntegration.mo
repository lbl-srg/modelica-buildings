within Buildings.Utilities.Math;
block TrapezoidalIntegration "Integration using the trapezoidal rule"
  extends Modelica.Blocks.Interfaces.MISO(nin=N);
  parameter Integer N(min=2) "Number of integrand points";
  parameter Real deltaX "Width of interval for Trapezoidal integration";
initial equation
  assert(nin == N, "In TrapezoidalIntegration, nin and N must be equal.");
equation
  y = Buildings.Utilities.Math.Functions.trapezoidalIntegration(N=N, f=u, deltaX=deltaX);
  annotation (Icon(graphics={Text(
          extent={{-90,36},{90,-36}},
          textColor={160,160,164},
          textString="trapezoidalIntegration()")}), Documentation(info="<html>
<p>This function computes a definite integral using the trapezoidal rule. </p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Changed class from <code>model</code> to <code>block</code>, bound <code>nin=N</code>, and added lower bound on <code>N</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
November 29, 2013 by Marcus Fuchs:<br/>
Implementation based on Functions.trapezoidalIntegration.
</li>
</ul>
</html>"));
end TrapezoidalIntegration;
