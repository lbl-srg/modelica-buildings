within Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Relay.BaseClasses;
block TuningMonitor "Monitor the tuning process"
  constant Modelica.Units.SI.Time eps = 1E-5
    "A small tolerance applied to determine whether a variable is greater than zero";
  Buildings.Controls.OBC.CDL.Interfaces.RealInput tOn(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Length for the on period"
    annotation (Placement(transformation(extent={{-200,60},{-160,100}}),
    iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput tOff(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Length for the off period"
    annotation (Placement(transformation(extent={{-200,-100},{-160,-60}}),
    iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput triSta
    "A boolean signal, true if the tuning starts"
    annotation (Placement(transformation(extent={{160,40},{200,80}}),
    iconTransformation(extent={{100,40},{140,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput triEnd
    "A boolean signal, true if the tuning completes"
    annotation (Placement(transformation(extent={{160,-20},{200,20}}),
    iconTransformation(extent={{100,-80},{140,-40}})));

protected
  Buildings.Controls.OBC.CDL.Reals.Max tMax
    "Maximum value of the length for the on and off period"
    annotation (Placement(transformation(origin={-50,-10}, extent={{-80,60},{-60,80}})));
  Buildings.Controls.OBC.CDL.Reals.Greater greThr
    "Check if either the length for the on period or the length for the off period is larger than 0"
    annotation (Placement(transformation(origin={-40,10}, extent={{-40,40},{-20,60}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant minLen(
    final k=eps)
    "Minimum value for the horizon length"
    annotation (Placement(transformation(extent={{-140,90},{-120,110}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler samtOn
    "Sample the on period when both periods become positive"
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler samtOff
    "Sample the off period when both periods become positive"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract subOn
    "Difference between current and sampled on period"
    annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract subOff
    "Difference between current and sampled off period"
    annotation (Placement(transformation(extent={{-20,-50},{0,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Abs absOn
    "Absolute change of the on period"
    annotation (Placement(transformation(extent={{10,20},{30,40}})));
  Buildings.Controls.OBC.CDL.Reals.Abs absOff
    "Absolute change of the off period"
    annotation (Placement(transformation(extent={{10,-50},{30,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Greater chaOn
    "Check if the length for the on period changes after both periods become positive"
    annotation (Placement(transformation(extent={{40,20},{60,40}})));
  Buildings.Controls.OBC.CDL.Reals.Greater chaOff
    "Check if the length for the off period changes after both periods become positive"
    annotation (Placement(transformation(extent={{40,-50},{60,-30}})));
  Buildings.Controls.OBC.CDL.Logical.Or tCha
    "Block that checks if the length for the on period or the length for the off period changes"
    annotation (Placement(transformation(extent={{74,-10},{94,10}})));
  Buildings.Controls.OBC.CDL.Logical.And bothPosAndCha
    "Check that both periods are positive when a period change is detected"
    annotation (Placement(transformation(extent={{100,-10},{116,10}})));
  Buildings.Controls.OBC.CDL.Logical.Edge edgTunSta
    "Detect if the tuning process starts"
    annotation (Placement(transformation(extent={{120,50},{140,70}})));
  Buildings.Controls.OBC.CDL.Logical.Edge edgTunEnd
    "Detect if the tuning process ends"
    annotation (Placement(transformation(extent={{126,-10},{146,10}})));
  Buildings.Controls.OBC.CDL.Reals.Min tMin
    "Minimum value of the length for the on and off period"
    annotation (Placement(transformation(extent={{-130,-90},{-110,-70}})));
  Buildings.Controls.OBC.CDL.Reals.Greater greThr1
    "Check if both the length for the on period and the length for the off period are larger than 0"
    annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));

equation
  connect(tMax.u1, tOn)
    annotation (Line(points={{-132,66},{-150,66},{-150,80},{-180,80}}, color={0,0,127}));
  connect(tMax.u2, tOff)
    annotation (Line(points={{-132,54},{-140,54},{-140,-80},{-180,-80}}, color={0,0,127}));
  connect(tMin.u1, tOn)
    annotation (Line(points={{-132,-74},{-150,-74},{-150,80},{-180,80}}, color={0,0,127}));
  connect(tMin.u2, tOff)
    annotation (Line(points={{-132,-86},{-140,-86},{-140,-80},{-180,-80}}, color={0,0,127}));
  connect(tMax.y, greThr.u1)
    annotation (Line(points={{-108,60},{-82,60}}, color={0,0,127}));
  connect(minLen.y, greThr.u2)
    annotation (Line(points={{-118,100},{-90,100},{-90,52},{-82,52}}, color={0,0,127}));
  connect(greThr.y, edgTunSta.u)
    annotation (Line(points={{-58,60},{118,60}}, color={255,0,255}));
  connect(edgTunSta.y, triSta)
    annotation (Line(points={{142,60},{180,60}}, color={255,0,255}));
  connect(tMin.y, greThr1.u1)
    annotation (Line(points={{-108,-80},{-82,-80}}, color={0,0,127}));
  connect(minLen.y, greThr1.u2)
    annotation (Line(points={{-118,100},{-90,100},{-90,-88},{-82,-88}}, color={0,0,127}));
  connect(tOn, samtOn.u)
    annotation (Line(points={{-180,80},{-150,80},{-150,20},{-62,20}}, color={0,0,127}));
  connect(greThr1.y, samtOn.trigger)
    annotation (Line(points={{-58,-80},{-50,-80},{-50,8}}, color={255,0,255}));
  connect(tOff, samtOff.u)
    annotation (Line(points={{-180,-80},{-140,-80},{-140,-40},{-62,-40}}, color={0,0,127}));
  connect(greThr1.y, samtOff.trigger)
    annotation (Line(points={{-58,-80},{-50,-80},{-50,-52}}, color={255,0,255}));
  connect(tOn, subOn.u1)
    annotation (Line(points={{-180,80},{-150,80},{-150,36},{-22,36}}, color={0,0,127}));
  connect(samtOn.y, subOn.u2)
    annotation (Line(points={{-38,20},{-30,20},{-30,24},{-22,24}}, color={0,0,127}));
  connect(tOff, subOff.u1)
    annotation (Line(points={{-180,-80},{-140,-80},{-140,-34},{-22,-34}}, color={0,0,127}));
  connect(samtOff.y, subOff.u2)
    annotation (Line(points={{-38,-40},{-30,-40},{-30,-46},{-22,-46}}, color={0,0,127}));
  connect(subOn.y, absOn.u)
    annotation (Line(points={{2,30},{8,30}}, color={0,0,127}));
  connect(subOff.y, absOff.u)
    annotation (Line(points={{2,-40},{8,-40}}, color={0,0,127}));
  connect(absOn.y, chaOn.u1)
    annotation (Line(points={{32,30},{38,30}}, color={0,0,127}));
  connect(minLen.y, chaOn.u2)
    annotation (Line(points={{-118,100},{34,100},{34,22},{38,22}}, color={0,0,127}));
  connect(absOff.y, chaOff.u1)
    annotation (Line(points={{32,-40},{38,-40}}, color={0,0,127}));
  connect(minLen.y, chaOff.u2)
    annotation (Line(points={{-118,100},{34,100},{34,-48},{38,-48}}, color={0,0,127}));
  connect(chaOn.y, tCha.u1)
    annotation (Line(points={{62,30},{68,30},{68,0},{72,0}}, color={255,0,255}));
  connect(chaOff.y, tCha.u2)
    annotation (Line(points={{62,-40},{68,-40},{68,-8},{72,-8}}, color={255,0,255}));
  connect(greThr1.y, bothPosAndCha.u1)
    annotation (Line(points={{-58,-80},{96,-80},{96,0},{98,0}}, color={255,0,255}));
  connect(tCha.y, bothPosAndCha.u2)
    annotation (Line(points={{96,0},{96,-8},{98,-8}}, color={255,0,255}));
  connect(bothPosAndCha.y, edgTunEnd.u)
    annotation (Line(points={{118,0},{124,0}}, color={255,0,255}));
  connect(edgTunEnd.y, triEnd)
    annotation (Line(points={{148,0},{180,0}}, color={255,0,255}));
annotation (defaultComponentName = "tunMon",
        Diagram(
           coordinateSystem(
           extent={{-160,-120},{160,120}})),
        Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}}), graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,140},{100,100}},
          textString="%name",
          textColor={0,0,255})}),
    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Monitored changes in <code>tOn</code> and <code>tOff</code> directly in units of seconds
and gated <code>triEnd</code> detection with <code>greThr1.y</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
March 31, 2026, by Michael Wetter:<br/>
Corrected unit propagation error that causes Dymola 2026x to not show certain units.<br/>
See <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2100\">#2100</a>.
</li>
<li>
September 20, 2023, by Sen Huang:<br/>
First implementation.<br/>
</li>
</ul>
</html>", info="<html>
<p>
This block detects when a PID tuning period should start and end.
Specifically, the tuning period is triggered to begin when either <code>tOn</code>
or <code>tOff</code> becomes greater than 0.
The tuning period is triggered to end when either <code>tOn</code>
or <code>tOff</code> changes after the tuning period starts, as illustrated below:
</p>
<p align=\"center\">
<img alt=\"image\" src=\"modelica://Buildings/Resources/Images/Controls/OBC/Utilities/PIDWithAutotuning/Relay/BaseClasses/algorithm.png\"/>
</p>
<p>Note:</p>
This block monitors the values of <code>tOn</code> and <code>tOff</code> to detect the start and end of the tuning period.
Rapid changes in these values can cause unreliable event triggering during variable time-step integration.
To enhance robustness, a small tolerance <code>eps</code> is introduced.
Increasing <code>eps</code> can help ensure correct event detection if any events are missed.

<h4>References</h4>
<p>
J. Berner (2017).
<a href=\"https://lucris.lub.lu.se/ws/portalfiles/portal/33100749/ThesisJosefinBerner.pdf\">
\"Automatic Controller Tuning using Relay-based Model Identification.\"</a>
Department of Automatic Control, Lund University.
</p>
</html>"));
end TuningMonitor;
