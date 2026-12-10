within Buildings.Electrical.AC.ThreePhasesUnbalanced.Sensors.BaseClasses;
partial model GeneralizedProbe
  "Partial model of a generalized three-phase probe"
  extends Icons.GeneralizedProbe;
  parameter Modelica.Units.SI.Voltage V_nominal(min=0, start=480)
    "RMS Nominal voltage (V_nominal >= 0)";
  parameter Boolean perUnit = true "This flag display voltage in p.u."
    annotation (Evaluate=true);
  Modelica.Blocks.Interfaces.RealOutput V[3](
    each unit=if perUnit then "1" else "V")
    "Voltage phasor magnitude" annotation (Placement(
        transformation(extent={{60,20},{80,40}}), iconTransformation(extent={{60,
            20},{80,40}})));
  Modelica.Blocks.Interfaces.RealOutput theta[3](each unit="rad", each displayUnit="deg") "Angle" annotation (Placement(
        transformation(extent={{60,-40},{80,-20}}), iconTransformation(extent={{60,
            -40},{80,-20}})));
initial equation
  assert(not perUnit or V_nominal > 0,
    "Nominal voltage V_nominal must be strictly positive when perUnit = true.");
  annotation (Icon(graphics={      Text(
          extent={{40,60},{100,40}},
          textColor={0,0,0},
          textString="V"), Text(
          extent={{18,-40},{140,-60}},
          textColor={0,0,0},
          textString="theta")}), Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Set unit of output <code>V</code> to <code>\"V\"</code> when
<code>perUnit = false</code> and added <code>Evaluate=true</code> to
<code>perUnit</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
September 24, 2014, by Marco Bonvini:<br/>
Revised documentation.
</li>
<li>
June 6, 2014, by Marco Bonvini:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This model contains the parameters and connectors that are used by
probe models such as <a href=\"modelica://Buildings.Electrical.AC.ThreePhasesUnbalanced.Sensors.ProbeWye\">
Buildings.Electrical.AC.ThreePhasesUnbalanced.Sensors.ProbeWye</a> and
<a href=\"modelica://Buildings.Electrical.AC.ThreePhasesUnbalanced.Sensors.ProbeDelta\">
Buildings.Electrical.AC.ThreePhasesUnbalanced.Sensors.ProbeDelta</a>.
The output connectors are for the RMS voltage and the angle of the voltage phasors.
</p>
</html>"));
end GeneralizedProbe;
