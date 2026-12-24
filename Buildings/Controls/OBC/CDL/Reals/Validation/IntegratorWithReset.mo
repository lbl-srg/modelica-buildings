within Buildings.Controls.OBC.CDL.Reals.Validation;
model IntegratorWithReset
  "Test model for integrator with reset"
  Buildings.Controls.OBC.CDL.Reals.IntegratorWithReset intDef(final
      y_start=-2)
    "Integrator with default values"
    annotation (Placement(transformation(extent={{0,60},{20,80}})));
  Buildings.Controls.OBC.CDL.Reals.IntegratorWithReset intWitRes1(
    final y_start=5,
    final k=0.5)
    "Integrator with reset"
    annotation (Placement(transformation(extent={{0,20},{20,40}})));
  Buildings.Controls.OBC.CDL.Reals.IntegratorWithReset intWitRes2(
    final y_start=-5,
    final k=0.5)
    "Integrator with reset and y_reset = 2"
    annotation (Placement(transformation(extent={{0,-20},{20,0}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant cons(
    final k=10)
    "Constant as source term"
    annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse booleanPulse(
    final width=0.5,
    final period=0.2)
    "Boolean pulse"
    annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.SampleTrigger sampleTrigger(
    final period=0.2,
    final shift=0.1)
    "Sample trigger"
    annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant noTri(
    final k=false)
    "Constant false trigger for integrator without reset"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Ramp ramp(
    final height=-1,
    final duration=1,
    final offset=-2)
    "Ramp as a source term"
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));

equation
  connect(cons.y,intWitRes1.u)
    annotation (Line(points={{-38,70},{-20,70},{-20,30},{-2,30}},color={0,0,127}));
  connect(cons.y,intWitRes2.u)
    annotation (Line(points={{-38,70},{-20,70},{-20,-10},{-2,-10}},color={0,0,127}));
  connect(sampleTrigger.y,intWitRes1.trigger)
    annotation (Line(points={{-38,10},{10,10},{10,18}},color={255,0,255}));
  connect(booleanPulse.y,intWitRes2.trigger)
    annotation (Line(points={{-38,-70},{10,-70},{10,-22}},color={255,0,255}));
  connect(ramp.y,intWitRes2.y_reset_in)
    annotation (Line(points={{-38,-30},{-14,-30},{-14,-18},{-2,-18}},color={0,0,127}));
  connect(cons.y,intDef.u)
    annotation (Line(points={{-38,70},{-2,70}},color={0,0,127}));
  connect(ramp.y,intWitRes1.y_reset_in)
    annotation (Line(points={{-38,-30},{-14,-30},{-14,22},{-2,22}},color={0,0,127}));
  connect(ramp.y,intDef.y_reset_in)
    annotation (Line(points={{-38,-30},{-14,-30},{-14,62},{-2,62}},color={0,0,127}));
  connect(noTri.y,intDef.trigger)
    annotation (Line(points={{-38,40},{10,40},{10,58}},color={255,0,255}));
  annotation (
    experiment(
      StopTime=1.0,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Reals/Validation/IntegratorWithReset.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
This model tests the implementation of
<a href=\"modelica://Buildings.Controls.OBC.CDL.Reals.IntegratorWithReset\">
Buildings.Controls.OBC.CDL.Reals.IntegratorWithReset</a>
with and without reset, and with different start values
and reset values.
</p>
<p>
The integrator <code>intWitRes1</code> is triggered by a sample trigger
with <code>shift=0.1</code> and <code>period=0.2</code>, while <code>intWitRes2</code> is triggered
by a boolean pulse that is already true at <i>t=0</i>.
Hence, both <code>intWitRes1</code> and <code>intWitRes2</code> start with <code>y(0)=y_start</code>,
and <code>intWitRes1</code> resets at <i>t=0.1, 0.3, ...</i> while <code>intWitRes2</code> resets at <i>t=0.2, 0.4, ...</i>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Set <code>intWitRes1.y_start</code> distinct from <code>ramp.offset</code>, added <code>shift=0.1</code> to <code>sampleTrigger</code> to avoid a <i>t=0</i> discontinuity, and connected <code>intDef.trigger</code> to constant <code>false</code> to validate both reset and unreset operation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
</li>
<li>
March 23, 2017, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(
      graphics={
        Ellipse(
          lineColor={75,138,73},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          extent={{-100,-100},{100,100}}),
        Polygon(
          lineColor={0,0,255},
          fillColor={75,138,73},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid,
          points={{-36,60},{64,0},{-36,-60},{-36,60}})}));
end IntegratorWithReset;
