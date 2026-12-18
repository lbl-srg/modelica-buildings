within Buildings.Examples.DocFilterDemo;
model HtmlInfoAndRevisions "Fixed-resistance damper element for airflow network"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal = 1.2
    "Design air mass flow rate";

  parameter Modelica.Units.SI.PressureDifference dp_nominal(
    displayUnit="Pa") = 250
    "Pressure drop at design mass flow rate";

  Modelica.Blocks.Interfaces.RealInput m_flow(
    unit="kg/s")
    "Prescribed air mass flow rate"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput dp(
    unit="Pa")
    "Pressure difference across damper"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  dp = dp_nominal * (m_flow / m_flow_nominal) * abs(m_flow / m_flow_nominal);

  annotation (
    experiment(
      StopTime=3600,
      Tolerance=1e-06),
    Documentation(
      info="<html>
<p>
This model computes the signed quadratic pressure drop <code>dp</code> across an
air damper from <code>dp_nominal</code> and <code>m_flow_nominal</code>. For full
two-port fluid conservation, see
<a href=\"modelica://Buildings.Fluid.FixedResistances.PressureDrop\">
Buildings.Fluid.FixedResistances.PressureDrop</a> and
<a href=\"modelica://Buildings.Fluid.Actuators.Dampers.Exponential\">
Buildings.Fluid.Actuators.Dampers.Exponential</a>.
</p>" + "
<p>
Note that \"turbulent\" flow scaling uses <code>m_flow * abs(m_flow)</code> so
flow reversal preserves sign; strings such as <code>// inline</code> or
<code>/* block */</code> inside HTML documentation remain pure documentation.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jane Doe:<br/>
Expanded physical documentation with reverse-flow notes and cross-references.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/9999\">Buildings, #9999</a>.
</li>
</ul>
</html>"));
end HtmlInfoAndRevisions;
