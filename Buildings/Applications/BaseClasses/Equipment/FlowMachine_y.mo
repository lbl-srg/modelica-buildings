within Buildings.Applications.BaseClasses.Equipment;
model FlowMachine_y "Identical speed controlled flow machines"
  extends Buildings.Applications.DataCenters.ChillerCooled.Equipment.BaseClasses.PartialPumpParallel(
    redeclare final Buildings.Fluid.Movers.SpeedControlled_y pum(final y_start=yPump_start),
    rhoStd=Medium.density_pTX(101325, 273.15+4, Medium.X_default));

protected
  Buildings.Controls.OBC.CDL.Reals.Multiply mul[num]
    "Product of valve switch and speed control signal"
    annotation (Placement(transformation(extent={{-26,12},{-10,28}})));

equation
  connect(swi.y, mul.u1)
    annotation (Line(points={{-26,-30},{-32,-30},{-32,24.8},{-27.6,24.8}},
      color={0,0,127}));
  connect(u, mul.u2)
    annotation (Line(points={{-120,40},{-82,40},{-82,15.2},{-27.6,15.2}},
      color={0,0,127}));
  connect(mul.y, pum.y)
    annotation (Line(points={{-8.4,20},{0,20},{0,12}},
      color={0,0,127}));
  annotation (    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Multiplied <code>swi.y</code> with continuous input <code>u</code> before feeding <code>pum.y</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
November 16, 2022, by Michael Wetter:<br/>
Improved sequence to avoid switching pump on when the valve is commanded off.
</li>
<li>
July 27, 2017, by Yangyang Fu:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>This model implements a parallel of identical pumps with speed being controlled.
The number can be specified by setting a value of <code>num</code>.
The shutoff valves are used to avoid circulating flow among pumps.
</p>
</html>"));
end FlowMachine_y;
