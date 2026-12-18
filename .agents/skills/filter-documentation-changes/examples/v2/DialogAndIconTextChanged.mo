within Buildings.Examples.DocFilterDemo;
model DialogAndIconTextChanged "Duct fitting with configurable dialog group and icon label"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.PressureDifference dp_nominal = 500
    "Design pressure drop at full flow"
    annotation (Dialog(group="Flow resistance"));

  Modelica.Blocks.Interfaces.RealInput m_flow(
    unit="kg/s")
    "Mass flow rate"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput dp(
    unit="Pa")
    "Pressure drop"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  dp = dp_nominal * m_flow;

  annotation (
    Icon(
      coordinateSystem(extent={{-100,-100},{100,100}}),
      graphics={
        Text(
          extent={{-100,40},{100,80}},
          textColor={0,0,255},
          textString="dp=%dp_nominal")}),
    Documentation(
      info="<html>
<p>
Linearized resistance used to verify UI dialog and icon text change detection.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jane Doe:<br/>
Updated parameter description, dialog group, and icon label.
</li>
</ul>
</html>"));
end DialogAndIconTextChanged;
