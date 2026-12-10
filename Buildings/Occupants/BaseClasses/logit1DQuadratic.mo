within Buildings.Occupants.BaseClasses;
function logit1DQuadratic "Mapping a continuous input to a binary output through a quadratic logistic relation"
  extends Modelica.Icons.Function;

  input Real x "Continous variable";
  input Real A=1.0 "Parameter defining the quadratic logistic relation";
  input Real B=1.0 "Parameter defining the quadratic logistic relation";
  input Real C=1.0 "Parameter defining the quadratic logistic relation";
  input Real D=1.0 "Parameter defining the quadratic logistic relation";
  input Integer stateIn[Modelica.Math.Random.Generators.Xorshift1024star.nState]
    "State of the random number generator";
  output Boolean y "Binary variable";
  output Integer stateOut[Modelica.Math.Random.Generators.Xorshift1024star.nState]
    "New state of the random number generator";

protected
  Real p(min=0, max=1) "Probability of 1";

algorithm
  if x <= Modelica.Constants.small then
    if B < 0 then
      p := max(0, min(1, A + C));
    elseif B > 0 then
      p := max(0, min(1, A));
    else
      p := max(0, min(1, A + 0.5*C));
    end if;
  else
    p := max(0, min(1, A + C/(1 + Modelica.Math.exp(
      min(500, -B*(Modelica.Math.log10(x) - D))))));
  end if;
  (y, stateOut) := Buildings.Occupants.BaseClasses.binaryVariableGeneration(
    p,
    stateIn);
annotation (
Documentation(info="<html>
<p>
This function generates a random binary variable with the input of a continuous
variable <code>x</code> from a quadratic logistic relation.
</p>
<p>
The probability of being 1 is calculated from the input <code>x</code> from a
quadratic logistic relation with four predefined parameters <code>A</code>,
<code>B</code>, <code>C</code> and <code>D</code>. Then a random generator
generates the output, which should be a binary variable.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Guarded <code>log10</code> against non-positive <code>x</code> and clamped the probability to <code>[0, 1]</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
December 6, 2024, by Michael Wetter:<br/>
Refactored implementation of random number calculations, transfering the local state of
the random number generator from one call to the next.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4069\">#4069</a>.
</li>
<li>
July 20, 2018, by Zhe Wang:<br/>
First implementation.
</li>
</ul>
</html>"));
end logit1DQuadratic;
