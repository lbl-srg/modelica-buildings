within Buildings.Electrical.Transmission.BaseClasses;
partial model PartialTwoPortResistance
  "Partial model of a resistive element that links two electrical connectors"
  extends Interfaces.PartialTwoPort;
  extends Modelica.Electrical.Analog.Interfaces.ConditionalHeatPort(T = T_ref);
  parameter Modelica.Units.SI.Resistance R "Resistance at temperature T_ref";
  parameter Modelica.Units.SI.Temperature T_ref=298.15 "Reference temperature";
  parameter Modelica.Units.SI.Temperature M=507.65
    "Temperature constant (R_actual = R*(to_degC(M) + to_degC(T_heatPort))/(to_degC(M) + to_degC(T_ref)))";
  Modelica.Units.SI.Resistance R_actual
    "Actual resistance = R*(to_degC(M) + to_degC(T_heatPort))/(to_degC(M) + to_degC(T_ref))";
equation
  Connections.branch(terminal_p.theta, terminal_n.theta);
  terminal_p.theta = terminal_n.theta;

  assert(Modelica.Units.Conversions.to_degC(M) +
    Modelica.Units.Conversions.to_degC(T_ref) > 0,
    "The denominator to_degC(M) + to_degC(T_ref) must be strictly positive; M must be specified in Kelvin.");
  assert(R_actual>=0,
   "The value of R_actual must be positive, check reference and actual temperatures.");

  R_actual = R*(Modelica.Units.Conversions.to_degC(M) +
    Modelica.Units.Conversions.to_degC(T_heatPort))/
    (Modelica.Units.Conversions.to_degC(M) +
    Modelica.Units.Conversions.to_degC(T_ref));

  terminal_p.i = - terminal_n.i;

  annotation (Diagram(graphics={
          Rectangle(extent={{-70,30},{70,-30}}, lineColor={0,0,255}),
          Line(points={{-90,0},{-70,0}}, color={0,0,255}),
          Line(points={{70,0},{90,0}},   color={0,0,255})}), Icon(
        coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
                                                                  graphics={
          Text(
            extent={{-142,-30},{144,-62}},
            textColor={0,0,0},
          textString="R=%R"),
          Line(points={{-90,0},{-70,0}}, color={0,0,0}),
          Line(points={{70,0},{90,0}}, color={0,0,0}),
        Rectangle(
          extent={{-70,30},{70,-30}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}),
    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Converted <code>M</code> to degrees Celsius in <code>R_actual</code> and
clarified temperature units in documentation.<br/>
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
Partial model of a resistance that links two generalized electrical connectors.
</p>
<p>
The model computes a resistance <i>R(T)</i> that varies depending on the temperature <i>T</i> as
</p>
<p align=\"center\" style=\"font-style:italic;\">
R(T) = R<sub>ref</sub> (t<sub>M</sub> + t)/(t<sub>M</sub> + t<sub>ref</sub>),
</p>
<p>
where the resistance <i>R<sub>ref</sub></i> is the reference value of the resistance, and
<i>t<sub>M</sub></i>, <i>t</i>, and <i>t<sub>ref</sub></i> are the material
temperature constant <code>M</code>, the conductor temperature, and the reference
temperature <code>T_ref</code> expressed in degrees Celsius via
<code>Modelica.Units.Conversions.to_degC</code>.
The temperature <i>T</i> is the temperature of the heat port
if <code>useHeatPort = true</code>.
</p>
</html>"));
end PartialTwoPortResistance;
