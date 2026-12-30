within Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses;
function FanPressureRise
  "Pressure rise of one fan at full speed for a given volume flow rate"
  extends Modelica.Icons.Function;

  input Modelica.Units.SI.VolumeFlowRate V_flow
    "Volume flow rate of one fan";
  input Modelica.Units.SI.VolumeFlowRate V_flow_data[:]
    "Volume flow rates of the fan curve, in increasing order";
  input Modelica.Units.SI.PressureDifference dp_data[size(V_flow_data, 1)]
    "Pressure rises of the fan curve";
  output Modelica.Units.SI.PressureDifference dp
    "Pressure rise, which is negative above the maximum flow rate of the fan";

protected
  Integer n=size(V_flow_data, 1)
    "Number of data points";
  Integer i=1
    "Index of the data point at the lower end of the interval";

algorithm
  if n < 2 then
    dp := dp_data[1];
  else
    while i < n - 1 and V_flow > V_flow_data[i + 1] loop
      i := i + 1;
    end while;
    dp := dp_data[i] + (V_flow - V_flow_data[i])*(dp_data[i + 1] - dp_data[i])/
      (V_flow_data[i + 1] - V_flow_data[i]);
  end if;

  annotation (Documentation(info="<html>
<p>
Function that returns the pressure rise of one fan at full speed, using linear
interpolation of the fan curve. Outside the range of the data, the curve is
extrapolated linearly.
</p>
<p>
This function is used to check at the start of the simulation whether the fans of an
evaporative cooler match the nominal secondary air mass flow rate. It is not used to
calculate the fan operation.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end FanPressureRise;
