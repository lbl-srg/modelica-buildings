within Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples;
model CDU_epsNTU_pumpFailover
  "Example model of a CDU with two running pumps and one standby pump in which a running pump fails"
  extends Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.BaseClasses.PartialCDU_epsNTU(
    datCDU(nPum_nominal=2),
    cdu(
      nRun=2,
      nSta=1));

  Buildings.Controls.OBC.CDL.Reals.Sources.Constant dpSet(
    k=50000)
    "Set point for head"
    annotation(Placement(transformation(extent={{-100,40},{-80,60}})));

  // Each row is the time in seconds, followed by 1 for each pump that is available and 0 otherwise
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable u1Ava(
    table=[
      0, 1, 1, 1;
      1800, 0, 1, 1;
      5400, 1, 1, 1],
    period=7200)
    "Pump available signal"
    annotation(Placement(transformation(extent={{-60,-10},{-40,10}})));

equation
  connect(dpSet.y, cdu.dpSet)
    annotation(Line(points={{-78,50},{-26,50},{-26,24},{-12,24}}, color={0,0,127}));
  connect(TSetRacIn.y, cdu.TSet)
    annotation(Line(points={{-78,80},{-24,80},{-24,28},{-12,28}}, color={0,0,127}));
  connect(u1Ava.y, cdu.u1Ava)
    annotation(Line(points={{-38,0},{-20,0},{-20,18},{-12,18}}, color={255,0,255}));

  annotation(
    experiment(
      StopTime=7200,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/DataCenters/CDUs/LiquidToLiquid/Examples/CDU_epsNTU_pumpFailover.mos"
      "Simulate and plot"),
    Diagram(
      coordinateSystem(extent={{-120,-120},{120,140}})),
    Icon(
      coordinateSystem(extent={{-100,-100},{100,100}})),
    Documentation(
      info="<html>
<p>
Example of a CDU with two running pumps and one standby pump.
Otherwise, the model is the same as
<a href=\"modelica://Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.CDU_epsNTU\">
Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.CDU_epsNTU</a>.
</p>
<p>
Pump <i>1</i> becomes unavailable at <i>1800</i> seconds, while the IT load is at its
design value. Pump <i>2</i> continues to run, and the head controller increases its speed
until the standby pump <i>3</i> has started.
The check valve of pump <i>1</i> limits the reverse flow through this pump.
At <i>5400</i> seconds, pump <i>1</i> is available again and replaces pump <i>3</i>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
November 25, 2026, by Nauman Rafique:<br/>
First implementation.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4932\">Buildings, #4932</a>.
</li>
</ul>
</html>"));
end CDU_epsNTU_pumpFailover;
