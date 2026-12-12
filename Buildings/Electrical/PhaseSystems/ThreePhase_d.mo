within Buildings.Electrical.PhaseSystems;
package ThreePhase_d "AC system covering only resistive loads with three symmetric phases"
  extends DirectCurrent(phaseSystemName="ThreePhase_d");


  redeclare function phaseVoltages "Return phase voltages"
    extends Modelica.Icons.Function;
    input Modelica.Units.SI.Voltage V "system voltage";
    input Modelica.Units.SI.Angle phi = 0 "phase angle";
    output Modelica.Units.SI.Voltage v[n] "phase voltages";
  algorithm
    v := {V};
  end phaseVoltages;


  redeclare function systemVoltage
  "Return system voltage as function of phase voltages"
    extends Modelica.Icons.Function;
    input Modelica.Units.SI.Voltage v[n];
    output Modelica.Units.SI.Voltage V;
  algorithm
    V := v[1];
  end systemVoltage;


  annotation (Icon(graphics={
        Line(
          points={{-70,-10},{-58,10},{-38,30},{-22,10},{-10,-10},{2,-30},{22,
              -50},{40,-30},{50,-10}},
          color={95,95,95},
          smooth=Smooth.Bezier)}), Documentation(info="<html>
<p>
This package declares the functions that are used to implement
the AC three-phase balanced and purely resistive models.
</p>
<p>
This package uses the power-invariant (unitary) Park transformation convention,
in which the direct-axis voltage equals the RMS line-to-line system voltage
<i>V</i> and the total three-phase active power is <i>P = v<sub>d</sub> i<sub>d</sub></i>.
</p>
</html>", revisions="<html>
<ul>
<li>
December 5, 2026, by Michael Wetter:<br/>
Aligned <code>phaseVoltages</code> and <code>systemVoltage</code> with the
power-invariant Park convention.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4891\">Buildings, #4891</a>.
</li>
<li>
February 7, 2025, by Jelger Jansen:<br/>
Added <code>Modelica.Units.</code> to relevant types.
This is for
<a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/1961\">IBPSA, #1961</a>.
</li>
</ul>
</html>"));
end ThreePhase_d;