within Buildings.Electrical.PhaseSystems;
package ThreePhase_dq "AC system, symmetrically loaded three-phase"
  extends PartialPhaseSystem(phaseSystemName="ThreePhase_dq", n=2, m=1);


  redeclare function extends j "Return vector rotated by 90 degrees"
  algorithm
    y := {-x[2], x[1]};
    annotation(Inline=true);
  end j;


  redeclare function extends rotate
    "Rotate a vector counter-clockwise by angle theta"
  algorithm
    y[1] := cos(theta)*x[1] - sin(theta)*x[2];
    y[2] := sin(theta)*x[1] + cos(theta)*x[2];
    annotation(Inline=true);
  end rotate;


  redeclare function extends product
    "Multiply two complex numbers represented by vectors x[2] and y[2]"
  algorithm
    z := {x[1]*y[1] - x[2]*y[2], x[1]*y[2] + x[2]*y[1]};
    annotation(Inline=true);
  end product;


  redeclare function extends divide
    "Divide two complex numbers represented by vectors x[2] and y[2]"
  algorithm
    z := {x[1]*y[1] + x[2]*y[2], x[2]*y[1] - x[1]*y[2]}/(y[1]^2 + y[2]^2);
    annotation(Inline=true);
  end divide;


  redeclare function extends thetaRel
  "Return absolute angle of rotating system as offset to thetaRef"
  algorithm
    thetaRel := 0;
    annotation(Inline=true);
  end thetaRel;


  redeclare function extends thetaRef
  "Return absolute angle of rotating reference system"
  algorithm
    thetaRef := theta[1];
    annotation(Inline=true);
  end thetaRef;


  redeclare function extends phase "Return phase"
  algorithm
    phase := atan2(x[2], x[1]);
    annotation(Inline=true);
  end phase;


  redeclare function extends phaseVoltages "Return phase voltages"
  algorithm
    v := {V*cos(phi), V*sin(phi)};
    annotation(Inline=true);
  end phaseVoltages;


  redeclare function extends phaseCurrents "Return phase currents"
  algorithm
    i := {I*cos(phi), I*sin(phi)};
    annotation(Inline=true);
  end phaseCurrents;


  redeclare function extends phasePowers "Return phase powers"
  algorithm
    p := {P, P*tan(phi)};
    annotation(Inline=true);
  end phasePowers;


  redeclare function extends phasePowers_vi "Return phase powers"
  algorithm
    p := {v*i, -j(v)*i};
    annotation(Inline=true);
  end phasePowers_vi;


  redeclare function extends systemVoltage
  "Return system voltage as function of phase voltages"
  algorithm
    V := Modelica.Fluid.Utilities.regRoot(v*v, delta = 1e-5);
    annotation(Inline=true);
  end systemVoltage;


  redeclare function extends systemCurrent
  "Return system current as function of phase currents"
  algorithm
    I := Modelica.Fluid.Utilities.regRoot(i*i, delta = 1e-5);
    annotation(Inline=true);
  end systemCurrent;


  redeclare function extends activePower
  "Return total power as function of phase voltages and currents"
  algorithm
    P := v*i;
    annotation(Inline=true);
  end activePower;


  annotation (Icon(graphics={
        Line(
          points={{-70,12},{-58,32},{-38,52},{-22,32},{-10,12},{2,-8},{22,-28},
              {40,-8},{50,12}},
          color={95,95,95},
          smooth=Smooth.Bezier),
        Line(
          points={{-70,-70},{50,-70}},
          color={95,95,95},
          smooth=Smooth.None),
        Line(
          points={{-70,-46},{50,-46}},
          color={95,95,95},
          smooth=Smooth.None)}), Documentation(info="<html>
<p>
This package declares the functions that are used to implement
the AC three-phase balanced models using the DQ representation.
</p>
<p>
This package uses the power-invariant (unitary) Park transformation convention,
in which the norm of the voltage vector <i>v</i> equals the RMS line-to-line
system voltage <i>V</i>, the norm of the current vector <i>i</i> equals
<i>&radic;3</i> times the RMS phase current, and the total three-phase active
power is <i>P = v<sub>d</sub> i<sub>d</sub> + v<sub>q</sub> i<sub>q</sub></i>.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Implemented <code>rotate</code>, <code>product</code>, and <code>divide</code>
functions.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
December 5, 2026, by Michael Wetter:<br/>
Aligned <code>phaseVoltages</code>, <code>systemVoltage</code>, and
<code>activePower</code> with the power-invariant Park convention.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4891\">Buildings, #4891</a>.
</li>
</ul>
</html>"));
end ThreePhase_dq;