within Buildings.Controls.OBC.CDL.Logical.Validation;
model ProofDelayAndDebounce
  "Validation model for Proof testing feedbackDelay, debounce, and fault transition latch clearing"
  Buildings.Controls.OBC.CDL.Logical.Proof proDel(
    final debounce=1,
    final feedbackDelay=3)
    "Measured signal responds within feedbackDelay after setpoint change"
    annotation (Placement(transformation(extent={{20,60},{40,80}})));
  Buildings.Controls.OBC.CDL.Logical.Proof proGli(
    final debounce=2,
    final feedbackDelay=2)
    "Short measurement glitch shorter than debounce while setpoint is steady"
    annotation (Placement(transformation(extent={{20,0},{40,20}})));
  Buildings.Controls.OBC.CDL.Logical.Proof proTra(
    final debounce=2,
    final feedbackDelay=1)
    "Transition from unstable measurement to locked-false fault with feedbackDelay < debounce"
    annotation (Placement(transformation(extent={{20,-60},{40,-40}})));

  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable tabDel(
    table=[
      0, 0, 0;
      5, 1, 0;
      6, 1, 1;
      12, 0, 1;
      13, 0, 0],
    period=25)
    "Setpoint and measured signals with 1 s lag (within feedbackDelay = 3 s)"
    annotation (Placement(transformation(extent={{-40,60},{-20,80}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable tabGli(
    table=[
      0, 1, 1;
      6, 1, 0;
      6.5, 1, 1],
    period=25)
    "Steady setpoint with 0.5 s measurement glitch (shorter than debounce = 2 s)"
    annotation (Placement(transformation(extent={{-40,0},{-20,20}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable tabTra(
    table=[
      0, 1, 0;
      1, 1, 1;
      2, 1, 0;
      3, 1, 1;
      4, 1, 0;
      5, 1, 1;
      6, 1, 0;
      7, 1, 1;
      8, 1, 0;
      15, 1, 1],
    period=25)
    "Unstable measurement that settles to false (locked-false) then matches setpoint"
    annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));

equation
  connect(tabDel.y[1], proDel.u_s)
    annotation (Line(points={{-18,70},{18,70}}, color={255,0,255}));
  connect(tabDel.y[2], proDel.u_m)
    annotation (Line(points={{-18,70},{0,70},{0,54},{30,54},{30,58}}, color={255,0,255}));
  connect(tabGli.y[1], proGli.u_s)
    annotation (Line(points={{-18,10},{18,10}}, color={255,0,255}));
  connect(tabGli.y[2], proGli.u_m)
    annotation (Line(points={{-18,10},{0,10},{0,-6},{30,-6},{30,-2}}, color={255,0,255}));
  connect(tabTra.y[1], proTra.u_s)
    annotation (Line(points={{-18,-50},{18,-50}}, color={255,0,255}));
  connect(tabTra.y[2], proTra.u_m)
    annotation (Line(points={{-18,-50},{0,-50},{0,-66},{30,-66},{30,-62}}, color={255,0,255}));
  annotation (
    experiment(
      StopTime=20.0,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Logical/Validation/ProofDelayAndDebounce.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Logical.Proof\">
Buildings.Controls.OBC.CDL.Logical.Proof</a>
covering three scenarios:
</p>
<ul>
<li>
<code>proDel</code> tests a setpoint change followed <i>1</i> s later by the measured
feedback (within <code>feedbackDelay = 3</code> s). Both fault outputs must remain
<code>false</code>.
</li>
<li>
<code>proGli</code> tests a <i>0.5</i> s measurement glitch (shorter than
<code>debounce = 2</code> s) while the setpoint is steady. Both fault outputs must
remain <code>false</code>.
</li>
<li>
<code>proTra</code> tests <code>feedbackDelay &lt; debounce</code> with an oscillating
measurement that triggers both fault outputs, then settles to <code>u_m = false</code>
while <code>u_s = true</code> (locked-false fault, where <code>yLocTru</code> must clear
while <code>yLocFal</code> stays <code>true</code>), and finally matches <code>u_s</code>.
</li>
</ul>
</html>",
      revisions="<html>
<ul>
<li>
December 17, 2026, by Jianjun Hu:<br/>
First implementation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4971\">Buildings, #4971</a>.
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
end ProofDelayAndDebounce;
