within Buildings.Templates.Plants.Controls.Utilities;
block HoldReal "Hold value of real signal based on timer and Boolean signal"
  parameter Real dtHol(
    final unit="s")=0
    "Hold time";
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1
    "Boolean signal that triggers fixed output value"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
      iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput u
    "Input signal"
    annotation (Placement(transformation(extent={{-140,-60},{-100,-20}}),
      iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput y
    "Output signal"
    annotation (Placement(transformation(extent={{100,-20},{140,20}}),
      iconTransformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler triSam
    "Sample signal when the Boolean input switches to true"
    annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swi
    "Switch between actual and fixed value"
    annotation (Placement(transformation(extent={{70,-10},{90,10}})));
  Buildings.Controls.OBC.CDL.Logical.TrueFalseHold truHol(
    final falseHoldDuration=0, final trueHoldDuration=dtHol)
    "Hold true value of input signal for given time"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
protected
  Buildings.Controls.OBC.CDL.Discrete.TriggeredMax samIni
    "Capture initial value of input signal";
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant fal(final k=false)
    "Constant false signal";
  Buildings.Controls.OBC.CDL.Logical.Not notHol
    "True when hold is inactive";
  Buildings.Controls.OBC.CDL.Logical.Latch latHasFal
    "True once hold has been inactive at or after initialization";
  Buildings.Controls.OBC.CDL.Reals.Switch swiSam
    "Select initial sample during initial hold or triggered sample thereafter";
equation
  connect(u, triSam.u)
    annotation (Line(points={{-120,-40},{-60,-40},{-60,60},{-12,60}},color={0,0,127}));
  connect(swi.y, y)
    annotation (Line(points={{92,0},{120,0}},color={0,0,127}));
  connect(truHol.y, triSam.trigger)
    annotation (Line(points={{12,0},{20,0},{20,20},{0,20},{0,48}},color={255,0,255}));
  connect(u1, truHol.u)
    annotation (Line(points={{-120,0},{-12,0}},color={255,0,255}));
  connect(u, samIni.u);
  connect(fal.y, samIni.trigger);
  connect(truHol.y, notHol.u);
  connect(notHol.y, latHasFal.u);
  connect(fal.y, latHasFal.clr);
  connect(triSam.y, swiSam.u1);
  connect(latHasFal.y, swiSam.u2);
  connect(samIni.y, swiSam.u3);
  connect(swiSam.y, swi.u1)
    annotation (Line(points={{12,60},{60,60},{60,8},{68,8}},color={0,0,127}));
  connect(u, swi.u3)
    annotation (Line(points={{-120,-40},{60,-40},{60,-8},{68,-8}},color={0,0,127}));
  connect(truHol.y, swi.u2)
    annotation (Line(points={{12,0},{68,0}}, color={255,0,255}));
  annotation (
    defaultComponentName="hol",
    Icon(
      graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-150,150},{150,110}},
          textString="%name",
          textColor={0,0,255})}),
    Diagram(
      coordinateSystem(
        preserveAspectRatio=false)),
    Documentation(
      info="<html>
<p>
Holds input value fixed at its last value while the Boolean signal
<code>u1</code> is true, and for at least the hold time <code>dtHol</code>.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Held initial input value <code>u</code> when <code>u1</code> is true at
initialization and triggered <code>triSam</code> from <code>truHol.y</code>
so active holds are not overwritten before <code>dtHol</code> elapses.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
June 26, 2024, by Antoine Gautier:<br/>
Removed unnecessary conditional pass-through block following the refactoring of the hold block.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/3787\">#3787</a>.
</li>
<li>
March 29, 2024, by Antoine Gautier:<br/>
First implementation.
</li>
</ul>
</html>"));
end HoldReal;
