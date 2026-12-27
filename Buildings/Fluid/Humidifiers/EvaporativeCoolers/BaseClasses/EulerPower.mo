within Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses;
function EulerPower
  "Computes aggregate power and its derivative using the Euler number for identical movers in parallel"
  extends Modelica.Icons.Function;
  input Buildings.Fluid.Movers.BaseClasses.Euler.peak peak
    "Peak operation point, with volume flow rate scaled for the group";
  input Integer nMovers(min=1)=1 "Number of identical movers in parallel";
  input Buildings.Fluid.Movers.BaseClasses.Characteristics.flowParametersInternal
    pressure "Pressure curve with both max flow rate and max pressure";
  output Buildings.Fluid.Movers.BaseClasses.Euler.powerWithDerivative power(
    V_flow=zeros(11),P=zeros(11),d=zeros(11))
    "Power and its derivative vs. flow rate";
protected
  Modelica.Units.SI.VolumeFlowRate V_flow[11]
    "Volumetric flow rate";
  Modelica.Units.SI.PressureDifference dp[11]
    "Pressure rise";
  Real V_flow_dp_small(
    final unit="m3.Pa/s",
    min = Modelica.Constants.eps) "Small value for regularisation";

algorithm
  // Construct pressure curve of 10% max flow rate increments
  //   from the given pressure curve
  V_flow:={pressure.V_flow[end]*i*0.1 for i in 0:10};
  for i in 1:11 loop
    dp[i]:=Buildings.Utilities.Math.Functions.smoothInterpolation(
             x=V_flow[i],
             xSup=pressure.V_flow,
             ySup=pressure.dp,
             ensureMonotonicity=false);
  end for;

  // Compute the power and derivative on non-boundary points
  //   using efficiency estimated by Euler number method
  power.V_flow:=V_flow;
  // In Euler.efficiency, the two flow-times-pressure terms scale with nMovers^2.
  // Scale the regularization consistently so that the Euler number ratio, and
  // hence the efficiency, are exactly those of one mover at V_flow/nMovers.
  V_flow_dp_small :=nMovers*1E-4*max(pressure.V_flow)*max(pressure.dp);

  for i in 2:10 loop
    power.P[i]:=V_flow[i] * dp[i]
                / Buildings.Fluid.Movers.BaseClasses.Euler.efficiency(
                    peak=peak,
                    dp=dp[i],
                    V_flow=V_flow[i],
                    V_flow_dp_small=V_flow_dp_small/2);
  end for;

  power.d[2:10]:=Buildings.Utilities.Math.Functions.splineDerivatives(
                   x=V_flow[2:10],
                   y=power.P[2:10],
                   ensureMonotonicity=false);

  // Use linear extrapolation to find the boundary points
  power.d[1]:=power.d[2];
  power.d[11]:=power.d[10];
  power.P[1]:=power.P[2]-power.d[2]*V_flow[2];
  power.P[11]:=power.P[10]+power.d[10]*(V_flow[11]-V_flow[10]);

annotation(smoothOrder=1,
              Documentation(info="<html>
<p>
This function is a copy of
<a href=\"modelica://Buildings.Fluid.Movers.BaseClasses.Euler.power\">
Buildings.Fluid.Movers.BaseClasses.Euler.power</a>,
except that it adds the input <code>nMovers</code> and scales the regularization
of the Euler number calculation for a group of identical movers in parallel.
</p>
<p>
The inputs <code>peak</code> and <code>pressure</code> contain the data of the group,
in which the volume flow rates are <code>nMovers</code> times those of one mover.
The function
<a href=\"modelica://Buildings.Fluid.Movers.BaseClasses.Euler.efficiency\">
Buildings.Fluid.Movers.BaseClasses.Euler.efficiency</a>
compares products of pressure rise and squared volume flow rate with a small
regularization value. These products scale with <code>nMovers</code><sup>2</sup>,
whereas the regularization value in the original function scales only with
<code>nMovers</code>. This function therefore multiplies the regularization value
by <code>nMovers</code>.
</p>
<p>
As a result, the efficiency of the group at the volume flow rate <i>V&#775;</i>
equals the efficiency of one mover at <i>V&#775; &frasl; </i><code>nMovers</code>,
and the power of the group is <code>nMovers</code> times the power of one mover.
</p>
</html>",
revisions="<html>
<ul>
<li>
December 14, 2026, by Weiping Huang:<br/>
Copied from
<a href=\"modelica://Buildings.Fluid.Movers.BaseClasses.Euler.power\">
Buildings.Fluid.Movers.BaseClasses.Euler.power</a>,
and added the input <code>nMovers</code> to scale the regularization
for identical movers in parallel.
</li>
</ul>
</html>"));
end EulerPower;
