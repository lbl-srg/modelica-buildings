within Buildings.Fluid.Geothermal.Boreholes.BaseClasses;
function powerSeries "Power series used to compute far-field temperature"
  input Real u "u";
  input Integer N "Number of coefficients";
  output Real W "Power series";
protected
  Real term "Current term (-1)^(j+1) * u^j / j!";
  Real serSum "Accumulated series sum";
algorithm
  if N <= 0 then
    serSum := 0;
  else
    term := u;
    serSum := u;
    for j in 2:N loop
      term := -term*u/j;
      serSum := serSum + term/j;
    end for;
  end if;
  W := -Modelica.Constants.gamma - Modelica.Math.log(u) + serSum;
  annotation ( Documentation(info="<html>
          <p>
This function computes the power series that is used to compute the far-field
temperature.
</p>
</html>", revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Computed power series terms iteratively in floating-point arithmetic to avoid
integer factorial overflow for <code>N &gt;= 13</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
July 28 2011, by Pierre Vigouroux:<br/>
First implementation.
</li>
</ul>
</html>"));
end powerSeries;