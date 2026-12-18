within Buildings.Examples.DocFilterDemo;
model UnitAttributeChanged "Supply air temperature sensor calibration"
  extends Modelica.Icons.Example;

  parameter Real TSup_nominal(
    unit="K",
    displayUnit="degC") = 291.15
    "Nominal supply air temperature";

  Modelica.Blocks.Interfaces.RealInput TMea(
    unit="K")
    "Measured air temperature"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput dT(
    unit="K")
    "Deviation from nominal supply temperature"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  dT = TMea - TSup_nominal;

  annotation (
    Documentation(
      info="<html>
<p>
Computes temperature offset relative to <code>TSup_nominal</code>.
</p>
</html>"));
end UnitAttributeChanged;
