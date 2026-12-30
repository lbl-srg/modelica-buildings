within Buildings.Fluid.DataCenters.CDUs.BaseClasses;
block PumpFailover "Selection of the running pumps of a CDU with standby pumps"
  extends Modelica.Blocks.Icons.Block;

  parameter Integer nPum(min=1)
    "Total number of pumps";
  parameter Integer nRun(
    min=1,
    max=nPum)
    "Number of pumps that run in normal operation";
  parameter Modelica.Units.SI.Time tDel(min=0)
    "Time a pump must be unavailable before a standby pump is commanded on";

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1Ava[nPum]
    "True if the pump can run, false if it failed or is out of service"
    annotation (Placement(transformation(extent={{-140,20},{-100,60}}),
        iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput u(
    final unit="1")
    "Speed signal for the running pumps"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}}),
        iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput y1[nPum]
    "Pump enable command"
    annotation (Placement(transformation(extent={{100,20},{140,60}}),
        iconTransformation(extent={{100,20},{140,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput y[nPum](
    each final unit="1")
    "Pump speed signal"
    annotation (Placement(transformation(extent={{100,-80},{140,-40}}),
        iconTransformation(extent={{100,-60},{140,-20}})));

protected
  discrete Modelica.Units.SI.Time tLos[nPum]
    "Time at which a pump that is unavailable counts as lost";
  Boolean los[nPum]
    "True if the pump is lost, i.e., unavailable for at least tDel";

initial equation
  // A pump that is unavailable at the start of the simulation is lost at once
  pre(tLos) = fill(time, nPum);

equation
  for i in 1:nPum loop
    when not u1Ava[i] then
      tLos[i] = time + tDel;
    end when;
    los[i] = not u1Ava[i] and time >= tLos[i];

    // Pump i is one of the first nRun pumps that are not lost if at least i - nRun of the
    // i - 1 pumps before it are lost. This is always true for i <= nRun.
    y1[i] = u1Ava[i] and
      sum(if los[j] then 1 else 0 for j in 1:i-1) >= i - nRun;
    y[i] = if y1[i] then u else 0;
  end for;
  annotation (
  Icon(graphics={
        Text(
          extent={{-90,20},{90,-20}},
          textColor={0,0,0},
          textString="%nRun of %nPum")}),
  defaultComponentName="pumFai",
  Documentation(info="<html>
<p>
Block that sends the speed signal <code>u</code> to the pumps of a coolant distribution unit (CDU)
that should run, and zero to all other pumps.
</p>
<p>
A pump is lost if it has been unavailable for the time <code>tDel</code>, or if it is
unavailable at the start of the simulation.
This time represents the time the CDU controller needs to detect the loss.
The block selects the first <code>nRun</code> pumps that are not lost,
and a selected pump runs if it is available.
Therefore, the speed signal of a pump that becomes unavailable is zero at once, and a
standby pump replaces it after the time <code>tDel</code>.
A pump that is available again has priority over the pumps with a higher index.
If an operator must release a pump after a fault, keep <code>u1Ava</code> false until then.
</p>
<p>
The block contains no rotation of the standby pumps by run time or by schedule.
</p>
</html>", revisions="<html>
<ul>
<li>
November 25, 2026, by Nauman Rafique:<br/>
First implementation.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4932\">Buildings, #4932</a>.
</li>
</ul>
</html>"));
end PumpFailover;
