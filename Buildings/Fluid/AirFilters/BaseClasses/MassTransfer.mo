within Buildings.Fluid.AirFilters.BaseClasses;
model MassTransfer
  "Component that sets the trace substance at the filter outlet"
  extends Buildings.Fluid.Interfaces.PartialTwoPort;
  parameter String namCon[:]
    "Name of contaminant substance";
  Buildings.Controls.OBC.CDL.Interfaces.RealInput eps[nConSub](
    each final unit = "1",
    each final min = 0,
    each final max= 1)
    "Filtration efficiency of each contaminant"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mCon_flow[nConSub](
    each final unit = "kg/s")
    "Contaminant mass flow rate"
    annotation (Placement(transformation(extent={{100,40},{140,80}})));

protected
  parameter Integer nConSub=size(namCon,1)
    "Total types of contaminant substances";
  parameter Real s[Medium.nC, nConSub]={
    {if (Modelica.Utilities.Strings.isEqual(string1=Medium.extraPropertiesNames[i],
                                            string2=namCon[j],
                                            caseSensitive=false))
    then 1 else 0 for j in 1:nConSub}
    for i in 1:Medium.nC}
    "Matrix to map trace substances in the medium to the filter performance dataset"
    annotation(Evaluate=true);
initial equation
  for j in 1:nConSub loop
    assert(abs(sum(s[:, j]) - 1) < 0.1,
           "In " + getInstanceName() + ": Specified trace substance '" + namCon[j] +
           "' is not uniquely present in medium '" + Medium.mediumName + "'.\n"
           + "Check filter parameter and medium model.",
           level = AssertionLevel.error);
  end for;

equation
  // Modify the substances individually.
  for i in 1:Medium.nC loop
    if max(s[i, :]) > 0.9 then
      for j in 1:nConSub loop
        if s[i, j] > 0.9 then
          port_b.C_outflow[i] = inStream(port_a.C_outflow[i])*(1 - eps[j]);
          port_a.C_outflow[i] = if allowFlowReversal then inStream(port_b.C_outflow[i])*(1 - eps[j]) else 0;
          mCon_flow[j] = (if allowFlowReversal then
            semiLinear(port_a.m_flow, inStream(port_a.C_outflow[i]), -inStream(port_b.C_outflow[i]))
            else port_a.m_flow*inStream(port_a.C_outflow[i]))*eps[j];
        end if;
      end for;
    else
      port_b.C_outflow[i] = inStream(port_a.C_outflow[i]);
      port_a.C_outflow[i] = if allowFlowReversal then inStream(port_b.C_outflow[i]) else 0;
    end if;
  end for;
  // Mass balance (no storage).
  port_a.Xi_outflow=inStream(port_b.Xi_outflow);
  port_b.Xi_outflow=inStream(port_a.Xi_outflow);
  port_a.m_flow =-port_b.m_flow;
  // Pressure balance (no pressure drop).
  port_a.p=port_b.p;
  // Energy balance (no heat exchange).
  port_a.h_outflow=inStream(port_b.h_outflow);
  port_b.h_outflow=inStream(port_a.h_outflow);

annotation (defaultComponentName="masTra",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                                Rectangle(
        extent={{-100,-100},{100,100}},
        lineColor={0,0,127},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-60,-56},{-54,-62}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-64,-30},{-58,-36}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-48,-34},{-42,-40}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-46,-16},{-40,-22}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-62,-6},{-56,-12}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-62,42},{-56,36}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-50,32},{-44,26}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-64,20},{-58,14}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-54,66},{-48,60}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{40,-20},{46,-26}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{38,34},{44,28}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Line(
          points={{0,86},{0,-84}},
          color={28,108,200},
          thickness=0.5)}),
  Diagram(coordinateSystem(preserveAspectRatio=false)),
Documentation(info="<html>
<p>
This model sets the trace substance
of the medium that leaves <code>port_b</code> by
</p>
<pre>
port_b.C_outflow = inStream(port_a.C_outflow) - eps * C_inflow;
</pre>
<p>
where <code>eps</code> is an input mass transfer efficiency and
<code>C_inflow</code> is an input trace substance rate.
</p>
<p>
This model has no pressure drop.
</p>
</html>", revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Corrected transposed loop bounds in indicator matrix <code>s</code>, multiplied captured contaminant rate <code>mCon_flow</code> by air mass flow rate, indexed medium concentration by medium index <code>i</code>, and corrected reverse-flow outlet concentration.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
December 22, 2023, by Sen Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end MassTransfer;