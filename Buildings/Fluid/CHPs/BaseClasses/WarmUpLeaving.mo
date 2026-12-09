within Buildings.Fluid.CHPs.BaseClasses;
model WarmUpLeaving
  "Model evaluating the condition for transitioning from warm-up to normal mode"
  extends Modelica.Blocks.Icons.Block;
  parameter Modelica.Units.SI.Time timeDelayStart
    "Time delay between activation and power generation";
  parameter Modelica.Units.SI.Temperature TEngNom
    "Nominal engine operating temperature";
  parameter Modelica.Units.SI.Power PEleMax=0 "Maximum power output"
    annotation (Dialog(enable=not warmUpByTimeDelay));
  parameter Boolean warmUpByTimeDelay
    "If true, the plant will be in warm-up mode depending on the delay time, otherwise depending on engine temperature "
    annotation(Evaluate=true);
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TEng(
    final unit="K",
    displayUnit="degC") if not warmUpByTimeDelay
    "Engine temperature"
    annotation (Placement(transformation(extent={{-140,0},{-100,40}}),
      iconTransformation(extent={{-140,0},{-100,40}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput y "Transition signal"
    annotation (Placement(transformation(extent={{100,-20},{140,20}}),
      iconTransformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput actWarUp
    "Warm-up state active signal"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}}),
      iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput PEle(final unit="W")
 if not warmUpByTimeDelay
    "Power demand"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}}),
      iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput PEleNet(final unit="W")
 if not warmUpByTimeDelay
    "Net power output"
    annotation (Placement(transformation(extent={{-140,-60},{-100,-20}}),
      iconTransformation(extent={{-140,-40},{-100,0}})));

protected
  Buildings.Controls.OBC.CDL.Logical.Timer timer(
    final t=timeDelayStart) if warmUpByTimeDelay
    "Check the time since the warm-up mode is activated"
    annotation (Placement(transformation(extent={{0,50},{20,70}})));
  Buildings.Controls.OBC.CDL.Reals.Hysteresis hysTem(
    final uLow=-0.5,
    final uHigh=0) if not warmUpByTimeDelay
    "Check if actual engine temperature is higher than the nominal value"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub
 if not warmUpByTimeDelay
    "Difference between actual engine temperature and the nominal value"
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant temEngNom(
    y(final unit="K", displayUnit="degC"),
    final k=TEngNom)
    "Nominal engine temperature"
    annotation (Placement(transformation(extent={{-88,-30},{-68,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub1
 if not warmUpByTimeDelay
    "Difference between actual power output and demand"
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  Buildings.Controls.OBC.CDL.Reals.Hysteresis hysPow(
    final uLow=-0.01*PEleMax - 1e-6,
    final uHigh=0) if not warmUpByTimeDelay
    "Check if actual power output is higher than demand"
    annotation (Placement(transformation(extent={{-8,-70},{12,-50}})));
  Buildings.Controls.OBC.CDL.Logical.Or or2 if not warmUpByTimeDelay "OR evaluation"
    annotation (Placement(transformation(extent={{26,-30},{46,-10}})));
  Buildings.Controls.OBC.CDL.Logical.And andWarUp if not warmUpByTimeDelay
    "Gate transition signal by active warm-up state"
    annotation (Placement(transformation(extent={{54,-30},{74,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swiPow if not warmUpByTimeDelay
    "Reset power hysteresis when warm-up is inactive"
    annotation (Placement(transformation(extent={{-32,-80},{-16,-64}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant negLow(
    final k=-PEleMax - 1) if not warmUpByTimeDelay
    "Negative value below hysteresis lower threshold when warm-up is inactive"
    annotation (Placement(transformation(extent={{-70,-106},{-54,-90}})));
  Buildings.Controls.OBC.CDL.Logical.Pre pre if not warmUpByTimeDelay
    "Infinitesimal time delay to break algebraic loop related to power output computation"
    annotation (Placement(transformation(extent={{80,-30},{96,-10}})));

equation
  connect(sub.y, hysTem.u)
    annotation (Line(points={{-28,0},{-12,0}}, color={0,0,127}));
  connect(TEng, sub.u1)
    annotation (Line(points={{-120,20},{-80,20},{-80,6},{-52,6}}, color={0,0,127}));
  connect(temEngNom.y, sub.u2)
    annotation (Line(points={{-66,-20},{-60,-20},{-60, -6},{-52,-6}}, color={0,0,127}));
  connect(actWarUp, timer.u)
    annotation (Line(points={{-120,60},{-2,60}},    color={255,0,255}));
  connect(sub1.y, swiPow.u1)
    annotation (Line(points={{-38,-50},{-36,-50},{-36,-66},{-33.6,-66},{-33.6,
          -65.6}},                                           color={0,0,127}));
  connect(actWarUp, swiPow.u2)
    annotation (Line(points={{-120,60},{-64,60},{-64,-72},{-33.6,-72}},
                                                                      color={255,0,255}));
  connect(negLow.y, swiPow.u3)
    annotation (Line(points={{-52,-98},{-38,-98},{-38,-78},{-34,-78}}, color={0,0,127}));
  connect(swiPow.y, hysPow.u)
    annotation (Line(points={{-14.4,-72},{-10,-72},{-10,-60}},
                                                             color={0,0,127}));
  connect(PEle, sub1.u2) annotation (Line(points={{-120,-80},{-80,-80},{-80,-56},
          {-62,-56}}, color={0,0,127}));
  connect(hysTem.y, or2.u1) annotation (Line(points={{12,0},{20,0},{20,-20},{24,
          -20}}, color={255,0,255}));
  connect(hysPow.y, or2.u2) annotation (Line(points={{14,-60},{20,-60},{20,-28},
          {24,-28}}, color={255,0,255}));
  connect(or2.y, andWarUp.u1)
    annotation (Line(points={{48,-20},{52,-20}}, color={255,0,255}));
  connect(actWarUp, andWarUp.u2)
    annotation (Line(points={{-120,60},{-64,60},{-64,40},{50,40},{50,-28},{52,
          -28}},                                                   color={255,0,255}));
  connect(andWarUp.y, pre.u)
    annotation (Line(points={{76,-20},{78,-20}}, color={255,0,255}));
  connect(pre.y, y) annotation (Line(points={{98,-20},{104,-20},{104,0},{120,0}},
        color={255,0,255}));
  connect(PEleNet, sub1.u1) annotation (Line(points={{-120,-40},{-80,-40},{-80,
          -44},{-62,-44}}, color={0,0,127}));
  connect(timer.passed, y) annotation (Line(points={{22,52},{60,52},{60,0},{120,
          0}}, color={255,0,255}));

annotation (defaultComponentName="warUpCtr", Documentation(info="<html>
<p>
The model computes a boolean variable which is true when warm-up
is over.
CHP will transition from the warm-up mode to the normal mode
</p>
<ul>
<li>
after the specified time delay if <code>warmUpByTimeDelay</code> is true, or
</li>
<li>
when the engine temperature exceeds the nominal value or the net power produced
exceeds that requested by the controller if <code>warmUpByTimeDelay</code> is false.
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Gated temperature-based warm-up exit signal and power hysteresis by <code>actWarUp</code> so subsequent warm-up cycles are not skipped.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
April 8, 2020, by Antoine Gautier:<br/>
Add condition on power output.
</li>
<li>
June 1, 2019, by Tea Zakula:<br/>
First implementation.
</li>
</ul>
</html>"));
end WarmUpLeaving;
