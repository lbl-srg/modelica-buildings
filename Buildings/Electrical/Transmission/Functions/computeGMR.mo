within Buildings.Electrical.Transmission.Functions;
function computeGMR
  "This function computes the geometric mean radius of a cable with 1 to 4 conductors"
  input Modelica.Units.SI.Length d "Diameter of the conductor";
  input Integer N = 1 "Number of conductors";
  output Modelica.Units.SI.Length GMR "Geometric Mean Radius";
protected
  Modelica.Units.SI.Length Ds "Self geometric mean radius of a single conductor";
algorithm
  assert(d > 0, "Conductor diameter d must be strictly positive.");
  assert(N > 0 and N < 5,
    "The number of conductors N must be between 1 and 4, received N=" + String(N) + ".");
  Ds := 0.5*d*0.7788;
  if N==1 then
    GMR := Ds;
  elseif N==2 then
    GMR := sqrt(Ds*d);
  elseif N==3 then
    GMR := (Ds*d^2)^(1.0/3.0);
  else // N == 4
    GMR := (2.0^(1.0/8.0))*(Ds*d^3)^(1.0/4.0);
  end if;
annotation(Inline = true, Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Included single-conductor self geometric mean radius <code>Ds</code> in
multi-conductor <code>GMR</code> formulas for <code>N &gt; 1</code> and updated
documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
June 3, 2014, by Marco Bonvini:<br/>
Added User's guide.
</li>
</ul>
</html>", info="<html>
<p>
This function computes the Geometric Mean Radius (GMR) of a cable.
</p>
<p>
Depending on the number of conductors <i>N</i> in the cable and the conductor
diameter <i>d</i>, let <i>D<sub>s</sub> = 0.7788 (d/2)</i> denote the self
geometric mean radius of a single cylindrical conductor. Assuming symmetrically
arranged touching conductors with center-to-center spacing <i>d</i>, the GMR is
computed as follows.
</p>

<table summary=\"equations\" border = \"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr><th>Equation</th><th>Condition</th></tr>
<tr>
<td>0.7788 (d/2)</td>
<td>N = 1</td>
</tr>
<!-- ************ -->
<tr>
<td>(D<sub>s</sub> d)<sup>1/2</sup></td>
<td>N = 2</td>
</tr>
<!-- ************ -->
<tr>
<td>(D<sub>s</sub> d<sup>2</sup>)<sup>1/3</sup></td>
<td>N = 3</td>
</tr>
<!-- ************ -->
<tr>
<td>2<sup>1/8</sup> (D<sub>s</sub> d<sup>3</sup>)<sup>1/4</sup></td>
<td>N = 4</td>
</tr>
<!-- ************ -->
</table>

</html>"));
end computeGMR;
