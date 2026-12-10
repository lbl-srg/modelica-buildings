within Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay;
block ControlProcessModel
  "Identify the parameters of a first-order plus time-delay (FOPTD) model of the control process"
  parameter Real yHig(min=1E-6)
    "Higher value for the output";
  parameter Real yLow(min=1E-6)
    "Lower value for the output";
  parameter Real deaBan(min=1E-6)
    "Deadband for holding the output value";
  Buildings.Controls.OBC.CDL.Interfaces.RealInput tOn(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Length for the on period"
    annotation (Placement(transformation(extent={{-200,20},{-160,60}}),
    iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput tOff(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Length for the off period"
    annotation (Placement(transformation(extent={{-200,-40},{-160,0}}),
    iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput tau(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Normalized time delay"
    annotation (Placement(transformation(extent={{-200,-80},{-160,-40}}),
        iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput u
    "Output of a relay controller"
    annotation (Placement(transformation(extent={{-200,60},{-160,100}}),
        iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput triSta
    "Relay tuning status, true if the tuning starts"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=90, origin={-110,-120}),
        iconTransformation(extent={{-20,-20},{20,20}}, rotation=90, origin={-60,-120})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput triEnd
    "Relay tuning status, true if the tuning ends"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=90, origin={130,-120}),
        iconTransformation(extent={{-20,-20},{20,20}}, rotation=90, origin={60,-120})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput k
    "Gain"
    annotation (Placement(transformation(extent={{160,60},{200,100}}),
        iconTransformation(extent={{100,60},{140,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput T(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Time constant"
    annotation (Placement(transformation(extent={{160,0},{200,40}}),
        iconTransformation(extent={{100,20},{140,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput L(
    final quantity="Time",
    final unit="s",
    min=100*Buildings.Controls.OBC.CDL.Constants.eps)
    "Time delay"
    annotation (Placement(transformation(extent={{160,-50},{200,-10}}),
        iconTransformation(extent={{100,-60},{140,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput tunSta
    "True when the autotuning completes successfully"
    annotation (Placement(transformation(extent={{160,-90},{200,-50}}),
        iconTransformation(extent={{100,-100},{140,-60}})));

protected
  constant Real eps=2E-3
    "Small positive number to avoid division by zero and overflow when tau approaches one";
  Buildings.Controls.OBC.CDL.Reals.AddParameter addPar(
    final p=1)
    "Block that calculates the difference between 1 and the normalized time delay"
    annotation (Placement(transformation(extent={{-40,-70},{-20,-50}})));
  Buildings.Controls.OBC.CDL.Reals.Divide div
    "The output of samtau divided by that of addPar"
    annotation (Placement(transformation(extent={{0,-50},{20,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant conEps(
    final k=eps)
    "Lower bound for 1 - tau"
    annotation (Placement(transformation(extent={{-40,-105},{-20,-85}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant conOne(
    final k=1)
    "Upper bound for sampled normalized time delay"
    annotation (Placement(transformation(extent={{-80,-35},{-60,-15}})));
  Buildings.Controls.OBC.CDL.Reals.Max maxDen
    "Guard 1 - tau against zero"
    annotation (Placement(transformation(extent={{-15,-75},{5,-55}})));
  Buildings.Controls.OBC.CDL.Reals.Min minTau
    "Bound numerator when computing delay ratio"
    annotation (Placement(transformation(extent={{-40,-35},{-20,-15}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greDen(
    final t=eps)
    "Check that sampled normalized time delay is strictly less than one"
    annotation (Placement(transformation(extent={{10,-105},{30,-85}})));
  Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.Gain
    gain(final yHig=yHig, final yLow=yLow) "Block that calculates the gain"
    annotation (Placement(transformation(extent={{-120,10},{-100,30}})));
  Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.TimeConstantDelay
    timConDel(
    final yHig=yHig,
    final yLow=yLow,
    final deaBan=deaBan)
    "Block that calculate the time constant and the time delay"
    annotation (Placement(transformation(extent={{40,10},{60,30}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler samK(
    final y_start=1)
    "Block that samples the gain when the tuning period ends"
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler samL(
    final y_start=1)
    "Block that samples the time delay when the tuning period ends"
    annotation (Placement(transformation(extent={{100,-40},{120,-20}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler samtOn(
    final y_start=1)
    "Block that samples the length of the on period when the tuning period ends"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler samT(
    final y_start=1)
    "Block that samples the time constant when the tuning period ends"
    annotation (Placement(transformation(extent={{120,10},{140,30}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler samTau(
    final y_start=0.5)
    "Block that samples the normalized time delay when the tuning period ends"
    annotation (Placement(transformation(extent={{-140,-70},{-120,-50}})));
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter gai(
    final k=-1)
    "Product of the normalized time delay and -1"
    annotation (Placement(transformation(extent={{-80,-70},{-60,-50}})));
  Buildings.Controls.OBC.CDL.Logical.Not not1
    "Check if an error occurs during the autotuning process"
    annotation (Placement(transformation(extent={{40,-60},{60,-40}})));
  Buildings.Controls.OBC.CDL.Logical.And andVal
    "Check that both normalized time delay and time constant calculation are valid"
    annotation (Placement(transformation(extent={{65,-80},{85,-60}})));
  Buildings.Controls.OBC.CDL.Logical.Not notVal
    "True when identified parameters are invalid"
    annotation (Placement(transformation(extent={{65,50},{85,70}})));
  Buildings.Controls.OBC.CDL.Logical.Nand nandFai
    "Trigger failure warning only when tuning ends with invalid parameters"
    annotation (Placement(transformation(extent={{95,50},{115,70}})));
  Buildings.Controls.OBC.CDL.Logical.And and2
    "Check if the autotuning completes successfully"
    annotation (Placement(transformation(extent={{100,-80},{120,-60}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assTunFai(
    final message="Autotuning failed. The controller gains are unchanged.")
    "Warning message when an autotuning fails"
    annotation (Placement(transformation(extent={{120,50},{140,70}})));
equation
  connect(gain.u, u) annotation (Line(points={{-122,28},{-140,28},{-140,80},{-180,
          80}},  color={0,0,127}));
  connect(gain.tOn, tOn) annotation (Line(points={{-122,20},{-150,20},{-150,40},
          {-180,40}},color={0,0,127}));
  connect(gain.tOff, tOff) annotation (Line(points={{-122,12},{-150,12},{-150,-20},
          {-180,-20}}, color={0,0,127}));
  connect(gain.triSta, triSta) annotation (Line(points={{-110,8},{-110,-120}},
         color={255,0,255}));
  connect(timConDel.T, samT.u)
    annotation (Line(points={{62,28},{100,28},{100,20},{118,20}}, color={0,0,127}));
  connect(samT.y, T)
    annotation (Line(points={{142,20},{180,20}}, color={0,0,127}));
  connect(samT.trigger, triEnd) annotation (Line(points={{130,8},{130,-120}},
         color={255,0,255}));
  connect(L, samL.y)
    annotation (Line(points={{180,-30},{122,-30}},color={0,0,127}));
  connect(samL.u, timConDel.L) annotation (Line(points={{98,-30},{80,-30},{80,20},
          {62,20}}, color={0,0,127}));
  connect(samL.trigger, triEnd) annotation (Line(points={{110,-42},{110,-50},{130,
          -50},{130,-120}},  color={255,0,255}));
  connect(samK.y, timConDel.k)
    annotation (Line(points={{-38,20},{38,20}}, color={0,0,127}));
  connect(samK.trigger, triEnd) annotation (Line(points={{-50,8},{-50,-90},{130,
          -90},{130,-120}},color={255,0,255}));
  connect(samK.y, k) annotation (Line(points={{-38,20},{-20,20},{-20,80},{180,80}},
                color={0,0,127}));
  connect(timConDel.tOn, samtOn.y) annotation (Line(points={{38,26},{20,26},{20,
          60},{-78,60}},color={0,0,127}));
  connect(samtOn.u, tOn)
    annotation (Line(points={{-102,60},{-150,60},{-150,40},{-180,40}},
        color={0,0,127}));
  connect(samtOn.trigger, triEnd) annotation (Line(points={{-90,48},{-90,-90},{130,
          -90},{130,-120}}, color={255,0,255}));
  connect(gai.y, addPar.u)
    annotation (Line(points={{-58,-60},{-42,-60}}, color={0,0,127}));
  connect(tau,samTau. u)
    annotation (Line(points={{-180,-60},{-142,-60}},color={0,0,127}));
  connect(samTau.y, gai.u)
    annotation (Line(points={{-118,-60},{-82,-60}},color={0,0,127}));
  connect(samTau.y, minTau.u1)
    annotation (Line(points={{-118,-60},{-100,-60},{-100,-19},{-42,-19}}, color={0,0,127}));
  connect(conOne.y, minTau.u2)
    annotation (Line(points={{-58,-25},{-42,-31}}, color={0,0,127}));
  connect(minTau.y, div.u1)
    annotation (Line(points={{-18,-25},{-10,-25},{-10,-34},{-2,-34}}, color={0,0,127}));
  connect(triEnd,samTau. trigger) annotation (Line(points={{130,-120},{130,-90},
          {-130,-90},{-130,-72}}, color={255,0,255}));
  connect(addPar.y, maxDen.u1)
    annotation (Line(points={{-18,-60},{-17,-59}}, color={0,0,127}));
  connect(conEps.y, maxDen.u2)
    annotation (Line(points={{-18,-95},{-18,-71},{-17,-71}}, color={0,0,127}));
  connect(maxDen.y, div.u2)
    annotation (Line(points={{7,-65},{10,-65},{10,-46},{-2,-46}}, color={0,0,127}));
  connect(addPar.y, greDen.u)
    annotation (Line(points={{-18,-60},{-18,-95},{8,-95}}, color={0,0,127}));
  connect(div.y, timConDel.rat) annotation (Line(points={{22,-40},{28,-40},{28,14},
          {38,14}}, color={0,0,127}));
  connect(not1.y, andVal.u1)
    annotation (Line(points={{62,-50},{63,-50},{63,-70},{63,-70}}, color={255,0,255}));
  connect(greDen.y, andVal.u2)
    annotation (Line(points={{32,-95},{55,-95},{55,-78},{63,-78}}, color={255,0,255}));
  connect(andVal.y, and2.u1)
    annotation (Line(points={{87,-70},{98,-70}}, color={255,0,255}));
  connect(and2.y, tunSta) annotation (Line(points={{122,-70},{180,-70}},
          color={255,0,255}));
  connect(and2.u2, triEnd) annotation (Line(points={{98,-78},{80,-78},{80,-90},{
          130,-90},{130,-120}},  color={255,0,255}));
  connect(timConDel.triFai, not1.u) annotation (Line(points={{62,12},{70,12},{70,
          0},{32,0},{32,-50},{38,-50}}, color={255,0,255}));
  connect(gain.k,samK. u)
    annotation (Line(points={{-98,20},{-62,20}}, color={0,0,127}));
  connect(andVal.y, notVal.u)
    annotation (Line(points={{87,-70},{90,-70},{90,60},{63,60}}, color={255,0,255}));
  connect(notVal.y, nandFai.u1)
    annotation (Line(points={{87,60},{93,60}}, color={255,0,255}));
  connect(triEnd, nandFai.u2)
    annotation (Line(points={{130,-120},{130,-90},{92,-90},{92,52},{93,52}}, color={255,0,255}));
  connect(nandFai.y, assTunFai.u)
    annotation (Line(points={{117,60},{118,60}}, color={255,0,255}));
annotation (
        defaultComponentName = "conProMod",
        Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}}),                                       graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,160},{100,120}},
          textString="%name",
          textColor={0,0,255}),
        Polygon(
          points={{-68,76},{-76,54},{-60,54},{-68,76}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{80,-74},{58,-66},{58,-82},{80,-74}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-68,54},{-68,-94}}, color={28,108,200}),
        Line(points={{58,-74},{-90,-74}}, color={28,108,200}),
        Line(points={{-52,-74},{-46,-48},{-26,-14},{0,10},{28,28},{48,34},{62,
              34}}, color={28,108,200}),
        Line(points={{-58,36},{82,36}}, color={28,108,200},
          pattern=LinePattern.Dash)}),
  Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-160,-100},{160,100}})),
    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Guarded division by zero when <code>tau</code> reaches one and gated <code>assTunFai</code> with <code>triEnd</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
March 8, 2024, by Michael Wetter:<br/>
Changed deadband to be consistent within the package.
</li>
<li>
June 1, 2022, by Sen Huang:<br/>
First implementation.<br/>
</li>
</ul>
</html>", info="<html>
<p>
This block calculates the model parameters of a FOPTD model.
Specifically, it employs
<a href=\"modelica://Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.Gain\">
Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.Gain</a>
and
<a href=\"modelica://Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.TimeConstantDelay\">
Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.TimeConstantDelay</a>
to identify the gain, the time constant, and the time delay, respectively.
</p>
<p>
The calculations are disabled by default. They will be enabled once the tuning period starts,
i.e., <code>triSta</code> becomes <code>true</code>.
The calculations complete when the tuning period ends,
i.e., <code>triEnd</code> becomes <code>true</code>.
</p>
<p>
Refer to <a href=\"modelica://Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Relay.Controller\">
Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Relay.Controller</a> for detailed explanation
of the parameters <code>yHig</code>, <code>yLow</code>, and <code>deaBan</code>.
</p>
</html>"));
end ControlProcessModel;
