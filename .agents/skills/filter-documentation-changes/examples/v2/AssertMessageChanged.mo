within Buildings.Examples.DocFilterDemo;
model AssertMessageChanged "Flow orifice with parameter validation assertion"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal = 0.25
    "Design mass flow rate";

  Modelica.Blocks.Interfaces.RealInput u
    "Valve opening signal"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput m_flow(
    unit="kg/s")
    "Resulting mass flow rate"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  assert(
    m_flow_nominal > 0,
    "Parameter m_flow_nominal must be strictly positive");
  m_flow = max(0.0, u) * m_flow_nominal;

  annotation (
    Documentation(
      info="<html>
<p>
Validates positive <code>m_flow_nominal</code> using <code>assert</code>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jane Doe:<br/>
Clarified diagnostic message in assertion.
</li>
</ul>
</html>"));
end AssertMessageChanged;
