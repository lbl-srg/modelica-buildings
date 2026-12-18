within Buildings.Examples.DocFilterDemo.Controls;
block CombinedDocsAndCodeComments "Linear supply air temperature reset schedule"
  extends Modelica.Blocks.Icons.Block;

  parameter Modelica.Units.SI.Temperature TSupMin = 286.15
    "Minimum supply air temperature setpoint during warm weather";

  parameter Modelica.Units.SI.Temperature TSupMax = 295.15
    "Maximum supply air temperature setpoint during cold weather";

  parameter Modelica.Units.SI.Temperature TOutLow = 268.15
    "Outdoor dry-bulb temperature at which maximum supply setpoint applies";

  parameter Modelica.Units.SI.Temperature TOutHigh = 288.15
    "Outdoor dry-bulb temperature at which minimum supply setpoint applies";

  Modelica.Blocks.Interfaces.RealInput TOut(
    unit="K",
    displayUnit="degC")
    "Measured outdoor dry-bulb air temperature"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));

  Modelica.Blocks.Interfaces.RealOutput TSupSet(
    unit="K",
    displayUnit="degC")
    "Reset supply air temperature setpoint"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

protected
  Real frac
    "Clamped interpolation ratio in [0, 1]";

equation
  // Clamp normalized outdoor air temperature between TOutLow and TOutHigh
  frac = min(
    1.0,
    max(0.0, (TOut - TOutLow) / (TOutHigh - TOutLow)));

  /*
   * Reverse-acting reset:
   *   frac = 0 -> TSupMax (heating demand)
   *   frac = 1 -> TSupMin (cooling demand)
   */
  TSupSet = TSupMax - frac * (TSupMax - TSupMin);

  annotation (
    Documentation(
      info="<html>
<p>
Computes a clamped linear outdoor-air reset for <code>TSupSet</code> between
<code>TSupMax</code> and <code>TSupMin</code> as outdoor air temperature
<code>TOut</code> rises from <code>TOutLow</code> to <code>TOutHigh</code>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jane Doe:<br/>
Clarified parameter descriptions, inline comments, and HTML documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/9999\">Buildings, #9999</a>.
</li>
<li>
January 10, 2025, by Alex Rivera:<br/>
First implementation.
</li>
</ul>
</html>"));
end CombinedDocsAndCodeComments;
