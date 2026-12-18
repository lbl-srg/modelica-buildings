within Buildings.Examples.DocFilterDemo;
model SupplyTemperatureSensor "First-order duct air temperature sensor"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.Time tau = 15
    "Sensor time constant";

  parameter Modelica.Units.SI.Temperature T_start = 293.15
    "Initial sensor temperature";

  Modelica.Blocks.Interfaces.RealInput TAir(
    unit="K",
    displayUnit="degC")
    "True air stream temperature"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput TSen(
    unit="K",
    displayUnit="degC")
    "Measured sensor temperature"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

initial equation
  TSen = T_start;

equation
  tau * der(TSen) = TAir - TSen;

  annotation (
    experiment(
      StopTime=600,
      Tolerance=1e-06),
    Documentation(
      info="<html>
<p>
First-order lag model representing thermal mass of a duct temperature sensor
with time constant <code>tau</code> and initial state <code>T_start</code>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
June 1, 2024, by Alex Rivera:<br/>
First implementation.
</li>
</ul>
</html>"));
end SupplyTemperatureSensor;
