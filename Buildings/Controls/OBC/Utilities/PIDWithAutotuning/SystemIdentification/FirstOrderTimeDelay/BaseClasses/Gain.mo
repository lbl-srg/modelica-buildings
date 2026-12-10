within Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses;
block Gain "Identify the gain of a first-order plus time-delay model"
  parameter Real yHig(min=1E-6)
    "Higher value for the output (assuming the reference output is 0)";
  parameter Real yLow(min=1E-6)
    "Lower value for the output (assuming the reference output is 0)";
  Buildings.Controls.OBC.CDL.Interfaces.RealInput u
    "Relay controller output, (measurement - setpoint)"
    annotation (Placement(transformation(extent={{-140,50},{-100,90}}),
        iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput tOn(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Length for the on period"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
    iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput tOff(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Length for the off period"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}}),
    iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput triSta
    "Relay tuning status, true if the tuning starts"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}},
        rotation=90, origin={0,-120})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput k
    "Gain"
    annotation (Placement(transformation(extent={{100,-20},{140,20}})));
protected
  constant Real eps=1E-6
    "Small positive number to avoid division by zero";
  Buildings.Controls.OBC.CDL.Reals.Add Iu
    "Integral of the relay output"
    annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  Buildings.Controls.OBC.CDL.Reals.IntegratorWithReset Iy(
    final k=1, final y_start=1E-3)
    "Integral of the process output"
    annotation (Placement(transformation(extent={{-10,60},{10,80}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant refRelOut(
    final k=0) "Reference value of the relay control output"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  Buildings.Controls.OBC.CDL.Reals.Divide divIyIu "Calculate the gain"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant conEps(
    final k=eps)
    "Positive lower magnitude bound for denominator"
    annotation (Placement(transformation(extent={{-40,-80},{-20,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant conNegEps(
    final k=-eps)
    "Negative upper magnitude bound for denominator"
    annotation (Placement(transformation(extent={{-40,-110},{-20,-90}})));
  Buildings.Controls.OBC.CDL.Reals.Max maxIu
    "Guard positive integral against zero"
    annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  Buildings.Controls.OBC.CDL.Reals.Min minIu
    "Guard negative integral against zero"
    annotation (Placement(transformation(extent={{-10,-100},{10,-80}})));
  Buildings.Controls.OBC.CDL.Reals.LessThreshold lesZer(
    final t=0)
    "Check if relay output integral is negative"
    annotation (Placement(transformation(extent={{-10,-30},{10,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swiIu
    "Select sign-preserving non-zero denominator"
    annotation (Placement(transformation(extent={{25,-50},{45,-30}})));
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter gaiOnyHig(
    final k=yHig)
    "Product of tOn and yHig"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter gaiOffyLow(
    final k=-yLow)
    "Product of tOff and yLow"
    annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
equation
  connect(refRelOut.y, Iy.y_reset_in) annotation (Line(points={{-38,40},{-20,40},
          {-20,62},{-12,62}}, color={0,0,127}));
  connect(Iy.trigger, triSta) annotation (Line(points={{0,58},{0,-120}},
          color={255,0,255}));
  connect(divIyIu.u1, Iy.y) annotation (Line(points={{58,6},{20,6},{20,70},{12,
          70}}, color={0,0,127}));
  connect(Iu.y, lesZer.u)
    annotation (Line(points={{-18,-40},{-14,-40},{-14,-20},{-12,-20}}, color={0,0,127}));
  connect(Iu.y, maxIu.u1)
    annotation (Line(points={{-18,-40},{-14,-40},{-14,-44},{-12,-44}}, color={0,0,127}));
  connect(conEps.y, maxIu.u2)
    annotation (Line(points={{-18,-70},{-14,-70},{-14,-56},{-12,-56}}, color={0,0,127}));
  connect(Iu.y, minIu.u1)
    annotation (Line(points={{-18,-40},{-14,-40},{-14,-84},{-12,-84}}, color={0,0,127}));
  connect(conNegEps.y, minIu.u2)
    annotation (Line(points={{-18,-100},{-14,-100},{-14,-96},{-12,-96}}, color={0,0,127}));
  connect(minIu.y, swiIu.u1)
    annotation (Line(points={{12,-90},{18,-90},{18,-32},{23,-32}}, color={0,0,127}));
  connect(lesZer.y, swiIu.u2)
    annotation (Line(points={{12,-20},{20,-20},{20,-40},{23,-40}}, color={255,0,255}));
  connect(maxIu.y, swiIu.u3)
    annotation (Line(points={{12,-50},{18,-50},{18,-48},{23,-48}}, color={0,0,127}));
  connect(swiIu.y, divIyIu.u2)
    annotation (Line(points={{47,-40},{50,-40},{50,-6},{58,-6}}, color={0,0,127}));
  connect(gaiOnyHig.u, tOn) annotation (Line(points={{-82,0},{-120,0}},
          color={0,0,127}));
  connect(gaiOnyHig.y, Iu.u1) annotation (Line(points={{-58,0},{-50,0},{-50,-34},
          {-42,-34}},      color={0,0,127}));
  connect(gaiOffyLow.u, tOff)
    annotation (Line(points={{-82,-80},{-120,-80}}, color={0,0,127}));
  connect(gaiOffyLow.y, Iu.u2) annotation (Line(points={{-58,-80},{-50,-80},{-50,
          -46},{-42,-46}}, color={0,0,127}));
  connect(divIyIu.y, k)
    annotation (Line(points={{82,0},{120,0}}, color={0,0,127}));
  connect(u, Iy.u)
    annotation (Line(points={{-120,70},{-12,70}}, color={0,0,127}));
  annotation (
        defaultComponentName = "gai",
        Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,140},{100,100}},
          textString="%name",
          textColor={0,0,255})}), Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Replaced constant offset on <code>Iu</code> with a sign-preserving magnitude guard to prevent division by zero.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
June 1, 2022, by Sen Huang:<br/>
First implementation.<br/>
</li>
</ul>
</html>", info="<html>
<p>This block calculates the gain of a first-order plus time-delay model.
</p>
<p align=\"center\" style=\"font-style:italic;\">
k = I<sub>y</sub>/I<sub>u</sub>,
</p>
<p><i>I<sub>y</sub></i> is calculated by </p>
<p align=\"center\" style=\"font-style:italic;\">
I<sub>y</sub> = &int; u(t) dt;</p>
<p>
where <i>u(t)</i> is the relay output at <i>t</i> (see details in <a href=\"modelica://Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Relay.Controller\">
Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Relay.Controller</a>).
</p>
<p><i>I<sub>u</sub></i> is calculated by </p>
<p align=\"center\" style=\"font-style:italic;\">
I<sub>u</sub> = t<sub>on</sub> y<sub>hig</sub> - t<sub>off</sub>y<sub>low</sub>,
</p>
<p>
where <i>y<sub>hig</sub></i> and <i>y<sub>low</sub></i> are constants related to
an asymmetric relay output.
<i>t<sub>on</sub></i> and <i>t<sub>off</sub></i> are the length of the on
period and the off period of the same asymmetric relay output, respectively.
</p>
<h4>References</h4>
<p>
J. Berner (2017).
<a href=\"https://lucris.lub.lu.se/ws/portalfiles/portal/33100749/ThesisJosefinBerner.pdf\">
\"Automatic Controller Tuning using Relay-based Model Identification.\"</a>
Department of Automatic Control, Lund University.
</p>
</html>"));
end Gain;
