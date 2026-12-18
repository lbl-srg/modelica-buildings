within Buildings.Examples.DocFilterDemo;
model DialogAndIconTextChanged "Duct fitting with configurable dialog group and icon label"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.PressureDifference dp_nominal = 500
    "Nominal pressure drop"
    annotation (Dialog(group="Nominal condition"));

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
          textString="%name")}),
    Documentation(
      info="<html>
<p>
Linearized resistance used to verify UI dialog and icon text change detection.
</p>
</html>"));
end DialogAndIconTextChanged;
