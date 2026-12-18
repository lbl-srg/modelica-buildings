within Buildings.Examples.DocFilterDemo.Controls;
block CombinedDocsAndCodeComments "Linear supply air temperature reset schedule"
  extends Modelica.Blocks.Icons.Block;

  parameter Modelica.Units.SI.Temperature TSupMin = 286.15
    "Minimum supply temperature";

  parameter Modelica.Units.SI.Temperature TSupMax = 295.15
    "Maximum supply temperature";

  parameter Modelica.Units.SI.Temperature TOutLow = 268.15
    "Low outdoor temperature";

  parameter Modelica.Units.SI.Temperature TOutHigh = 288.15
    "High outdoor temperature";

  Modelica.Blocks.Interfaces.RealInput TOut(
    unit="K",
    displayUnit="degC")
    "Outdoor air temperature"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));

  Modelica.Blocks.Interfaces.RealOutput TSupSet(
    unit="K",
    displayUnit="degC")
    "Supply air setpoint"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

protected
  Real frac "Normalized outdoor temperature fraction";

equation
  // Normalize outdoor temperature
  frac = min(1.0, max(0.0, (TOut - TOutLow) / (TOutHigh - TOutLow)));

  /* Linearly interpolate between max and min setpoint */
  TSupSet = TSupMax - frac * (TSupMax - TSupMin);

  annotation (
    Documentation(
      info="<html>
<p>
Computes a linear outdoor air reset for supply air temperature.
</p>
</html>",
      revisions="<html>
<ul>
<li>
January 10, 2025, by Alex Rivera:<br/>
First implementation.
</li>
</ul>
</html>"));
end CombinedDocsAndCodeComments;
