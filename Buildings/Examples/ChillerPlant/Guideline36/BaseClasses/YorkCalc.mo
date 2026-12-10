within Buildings.Examples.ChillerPlant.Guideline36.BaseClasses;
model YorkCalc
  "Cooling tower with variable speed using the York calculation for the approach temperature and output the actual fan speed"
  extends Buildings.Fluid.HeatExchangers.CoolingTowers.YorkCalc;

  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yFanSpe "Actual fan speed"
    annotation (Placement(transformation(extent={{100,30},{120,50}}),
        iconTransformation(extent={{100,20},{140,60}})));

protected
  Modelica.Blocks.Sources.RealExpression actSpe(
    y=Buildings.Utilities.Math.Functions.spliceFunction(
      pos=y,
      neg=0,
      x=y - yMin + yMin/20,
      deltax=yMin/20))
    "Actual fan speed"
    annotation (Placement(transformation(extent={{60,30},{80,50}})));

equation
  connect(actSpe.y, yFanSpe)
    annotation (Line(points={{81,40},{110,40}}, color={0,0,127}));

annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(extent={{72,34},{106,16}}, textColor={0,0,127}, textString="yFanSpe")}),
  Diagram(coordinateSystem(preserveAspectRatio=false)),
Documentation(info="<HTML>
<p>
This model extends <a href=\"modelica://Buildings.Fluid.HeatExchangers.CoolingTowers.YorkCalc\">
Buildings.Fluid.HeatExchangers.CoolingTowers.YorkCalc</a>, with the output of the
actual fan speed, which transitions smoothly to zero when <code>y</code> falls below
the minimum speed <code>yMin</code>.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Changed <code>yFanSpe</code> to transition smoothly to zero below <code>yMin</code> for consistency with the base class.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
March 12, 2024, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end YorkCalc;
