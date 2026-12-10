within Buildings.Electrical.Transmission.BaseClasses;
partial model PartialTwoPortRLC
  "Partial model of an RLC element that links two electrical connectors"
  extends Buildings.Electrical.Interfaces.PartialTwoPort;
  extends Modelica.Electrical.Analog.Interfaces.ConditionalHeatPort(T = T_ref);
  parameter Modelica.Units.SI.Resistance R "Resistance at temperature T_ref"
    annotation (Evaluate=true);
  parameter Modelica.Units.SI.Temperature T_ref=298.15 "Reference temperature";
  parameter Modelica.Units.SI.Temperature M=507.65
    "Temperature constant (R_actual = R*(to_degC(M) + to_degC(T_heatPort))/(to_degC(M) + to_degC(T_ref)))";
  parameter Modelica.Units.SI.Capacitance C "Capacity";
  parameter Modelica.Units.SI.Inductance L "Inductance";
  parameter Modelica.Units.SI.Voltage V_nominal(min=0, start=110)
    "Nominal voltage (V_nominal >= 0)"
    annotation (Dialog(group="Nominal conditions"));
  Modelica.Units.SI.Resistance R_actual
    "Actual resistance = R*(to_degC(M) + to_degC(T_heatPort))/(to_degC(M) + to_degC(T_ref))";
equation
  Connections.branch(terminal_p.theta, terminal_n.theta);
  terminal_p.theta = terminal_n.theta;

  assert(Modelica.Units.Conversions.to_degC(M) +
    Modelica.Units.Conversions.to_degC(T_ref) > 0,
    "The denominator to_degC(M) + to_degC(T_ref) must be strictly positive; M must be specified in Kelvin.");
  assert(R_actual>=0,
   "The value of R_actual must be positive, check reference and actual temperatures");

  R_actual = R*(Modelica.Units.Conversions.to_degC(M) +
    Modelica.Units.Conversions.to_degC(T_heatPort))/
    (Modelica.Units.Conversions.to_degC(M) +
    Modelica.Units.Conversions.to_degC(T_ref));

  annotation (Diagram(graphics={
          Rectangle(extent={{-70,30},{70,-30}}, lineColor={0,0,255}),
          Line(points={{-90,0},{-70,0}}, color={0,0,255}),
          Line(points={{70,0},{90,0}},   color={0,0,255})}), Icon(
        coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
                                                                  graphics={
          Text(
            extent={{-148,-28},{138,-60}},
            textColor={0,0,0},
          textString="R=%R, L=%L"),
          Line(points={{-90,0},{-70,0}}, color={0,0,0}),
          Line(points={{70,0},{90,0}}, color={0,0,0}),
        Rectangle(
          extent={{-70,32},{70,-28}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
          Line(
          points={{-6.85214e-44,-8.39117e-60},{96,1.22003e-14}},
          color={0,0,0},
          origin={64,16},
          rotation=180),
          Line(
          visible = C > 0,
          points={{-6.85214e-44,-8.39117e-60},{-4.17982e-15,16}},
          color={0,0,0},
          origin={22,16},
          rotation=180),
          Line(
          visible = C > 0,
          points={{-6.85214e-44,-8.39117e-60},{16,1.95937e-15}},
          color={0,0,0},
          origin={30,0},
          rotation=180),
          Line(
          visible = C > 0,
          points={{-6.85214e-44,-8.39117e-60},{16,1.95937e-15}},
          color={0,0,0},
          origin={30,-4},
          rotation=180),
          Line(
          visible = C > 0,
          points={{-6.85214e-44,-8.39117e-60},{-2.40346e-15,16}},
          color={0,0,0},
          origin={22,-4},
          rotation=180),
        Line(
          points={{-66,16},{-60,16},{-58,20},{-54,12},{-50,20},{-46,12},{-42,20},
              {-38,12},{-36,16},{-32,16}},
          color={0,0,0},
          smooth=Smooth.None),
        Ellipse(
          extent={{-24,22},{-12,10}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-12,22},{0,10}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{0,22},{12,10}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-24,16},{12,4}},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
          Text(
            extent={{-142,-56},{144,-88}},
            textColor={0,0,0},
          textString="C=%C")}),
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
Partial model of an RLC element that links two generalized electrical connectors.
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
The temperature <i>T</i> is the temperature of the heat port if <code>useHeatPort = true</code>.
</p>
<p>
The inductance <i>L</i> and the capacitance <i>C</i> do not vary with respect to the temperature
and are specified by the user.
</p>
</html>"));
end PartialTwoPortRLC;
