within Buildings.Templates.Plants.Controls.HeatPumps.Subsequences;
block AssertMinimumRuntime
  "Assert that heat pumps are not short cycling"
  parameter Boolean have_chiWat
    "Set to true for reversible HP, false for heating-only HP"
    annotation(Evaluate=true);
  parameter Boolean use_runTim = true
    "Set to true to assert minimum runtime, false for minimum off time"
    annotation(Evaluate=true);
  parameter Integer nUni(final min=1) "Number of units";
  parameter Real dt_min(final min=0, final unit="s") = 10 * 60
    "Minimum runtime or off-time";
  parameter String message = if use_runTim then "HP minimum runtime is not met."
    else "HP minimum off-time is not met."
    "Warning message";
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1[nUni]
    "HP on/off command"
    annotation(Placement(transformation(extent={{-160,40},{-120,80}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1Hea[nUni]
    if have_chiWat
    "HP heating/cooling mode command: true=heating, false=cooling"
    annotation(Placement(transformation(extent={{-160,-100},{-120,-60}}),
      iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Logical.TrueFalseHold holOn[nUni](
    each final trueHoldDuration=if use_runTim then dt_min else 0,
    each final falseHoldDuration=if use_runTim then 0 else dt_min)
    "On/off command held for minimum runtime or off-time"
    annotation(Placement(transformation(extent={{-60,50},{-40,70}})));
  Buildings.Controls.OBC.CDL.Logical.Xor xorOn[nUni]
    "True if on/off command differs from held command"
    annotation(Placement(transformation(extent={{0,50},{20,70}})));
  Utilities.PlaceholderLogical phHea[nUni](
    each final have_inp=have_chiWat,
    each final u_internal=true)
    "Placeholder signal"
    annotation(Placement(transformation(extent={{-110,-90},{-90,-70}})));
  Buildings.Controls.OBC.CDL.Logical.TrueFalseHold holHea[nUni](
    each final trueHoldDuration=if use_runTim then dt_min else 0,
    each final falseHoldDuration=0)
    "Cooling mode command held for minimum runtime"
    annotation(Placement(transformation(extent={{-60,-90},{-40,-70}})));
  Buildings.Controls.OBC.CDL.Logical.Xor xorHea[nUni]
    "True if cooling runtime or mode-switch off-time is not met"
    annotation(Placement(transformation(extent={{0,-90},{20,-70}})));
  Buildings.Controls.OBC.CDL.Logical.Nor nor[nUni]
    "True if minimum runtime or off-time is met"
    annotation(Placement(transformation(extent={{50,-10},{70,10}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assRunTim[nUni](
    each message=message)
    "Assert that minimum runtime or off-time is met"
    annotation(Placement(transformation(extent={{90,-10},{110,10}})));
protected
  Buildings.Controls.OBC.CDL.Logical.And u1OnHea[nUni]
    "True if HP is commanded on in heating mode"
    annotation(Placement(transformation(extent={{-100,20},{-80,40}})));
  Buildings.Controls.OBC.CDL.Logical.Not u1Coo[nUni]
    "True if cooling mode is selected"
    annotation(Placement(transformation(extent={{-100,-50},{-80,-30}})));
  Buildings.Controls.OBC.CDL.Logical.And u1OnCoo[nUni]
    "True if HP is commanded on in cooling mode"
    annotation(Placement(transformation(extent={{-100,-20},{-80,0}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant conFal[nUni](
    each final k=false)
    if not use_runTim
    "Constant false signal"
    annotation(Placement(transformation(extent={{-100,-120},{-80,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Not notOnHea[nUni]
    if not use_runTim
    "True if HP is not operating in heating mode"
    annotation(Placement(transformation(extent={{-70,20},{-50,40}})));
  Buildings.Controls.OBC.CDL.Logical.Not notOnCoo[nUni]
    if not use_runTim
    "True if HP is not operating in cooling mode"
    annotation(Placement(transformation(extent={{-70,-20},{-50,0}})));
  Buildings.Controls.OBC.CDL.Logical.TrueDelay delOffHea[nUni](
    each final delayTime=dt_min,
    each final delayOnInit=false)
    if not use_runTim
    "True if minimum off-time after heating mode has elapsed"
    annotation(Placement(transformation(extent={{-40,20},{-20,40}})));
  Buildings.Controls.OBC.CDL.Logical.TrueDelay delOffCoo[nUni](
    each final delayTime=dt_min,
    each final delayOnInit=false)
    if not use_runTim
    "True if minimum off-time after cooling mode has elapsed"
    annotation(Placement(transformation(extent={{-40,-20},{-20,0}})));
  Buildings.Controls.OBC.CDL.Logical.Not notDelOffHea[nUni]
    if not use_runTim
    "True if heating mode ended less than dt_min ago"
    annotation(Placement(transformation(extent={{-10,20},{10,40}})));
  Buildings.Controls.OBC.CDL.Logical.Not notDelOffCoo[nUni]
    if not use_runTim
    "True if cooling mode ended less than dt_min ago"
    annotation(Placement(transformation(extent={{-10,-20},{10,0}})));
  Buildings.Controls.OBC.CDL.Logical.And vioCooAftHea[nUni]
    if not use_runTim
    "True if cooling is commanded before dt_min elapsed after heating"
    annotation(Placement(transformation(extent={{20,-20},{40,0}})));
  Buildings.Controls.OBC.CDL.Logical.And vioHeaAftCoo[nUni]
    if not use_runTim
    "True if heating is commanded before dt_min elapsed after cooling"
    annotation(Placement(transformation(extent={{20,20},{40,40}})));
  Buildings.Controls.OBC.CDL.Logical.Or vioModOff[nUni]
    if not use_runTim
    "True if mode reversal violates minimum off-time"
    annotation(Placement(transformation(extent={{-30,-60},{-10,-40}})));
equation
  connect(u1Hea, phHea.u)
    annotation(Line(points={{-140,-80},{-112,-80}},
      color={255,0,255}));
  connect(u1, u1OnHea.u1)
    annotation(Line(points={{-140,60},{-108,60},{-108,30},{-102,30}},
      color={255,0,255}));
  connect(phHea.y, u1OnHea.u2)
    annotation(Line(points={{-88,-80},{-84,-80},{-84,-60},{-104,-60},{-104,22},{-102,22}},
      color={255,0,255}));
  connect(phHea.y, u1Coo.u)
    annotation(Line(points={{-88,-80},{-84,-80},{-84,-60},{-104,-60},{-104,-40},{-102,-40}},
      color={255,0,255}));
  connect(u1, u1OnCoo.u1)
    annotation(Line(points={{-140,60},{-108,60},{-108,-10},{-102,-10}},
      color={255,0,255}));
  connect(u1Coo.y, u1OnCoo.u2)
    annotation(Line(points={{-78,-40},{-74,-40},{-74,-26},{-104,-26},{-104,-18},{-102,-18}},
      color={255,0,255}));
  if use_runTim then
    connect(u1OnHea.y, holOn.u)
      annotation(Line(points={{-78,30},{-70,30},{-70,60},{-62,60}},
        color={255,0,255}));
    connect(u1OnHea.y, xorOn.u1)
      annotation(Line(points={{-78,30},{-70,30},{-70,80},{-10,80},{-10,60},{-2,60}},
        color={255,0,255}));
    connect(u1OnCoo.y, holHea.u)
      annotation(Line(points={{-78,-10},{-70,-10},{-70,-80},{-62,-80}},
        color={255,0,255}));
    connect(u1OnCoo.y, xorHea.u1)
      annotation(Line(points={{-78,-10},{-70,-10},{-70,-60},{-10,-60},{-10,-80},{-2,-80}},
        color={255,0,255}));
  else
    connect(u1, holOn.u)
      annotation(Line(points={{-140,60},{-62,60}},
        color={255,0,255}));
    connect(u1, xorOn.u1)
      annotation(Line(points={{-140,60},{-80,60},{-80,80},{-10,80},{-10,60},{-2,60}},
        color={255,0,255}));
    connect(conFal.y, holHea.u)
      annotation(Line(points={{-78,-110},{-70,-110},{-70,-80},{-62,-80}},
        color={255,0,255}));
    connect(u1OnHea.y, notOnHea.u)
      annotation(Line(points={{-78,30},{-72,30}},
        color={255,0,255}));
    connect(u1OnCoo.y, notOnCoo.u)
      annotation(Line(points={{-78,-10},{-72,-10}},
        color={255,0,255}));
    connect(notOnHea.y, delOffHea.u)
      annotation(Line(points={{-48,30},{-42,30}},
        color={255,0,255}));
    connect(notOnCoo.y, delOffCoo.u)
      annotation(Line(points={{-48,-10},{-42,-10}},
        color={255,0,255}));
    connect(delOffHea.y, notDelOffHea.u)
      annotation(Line(points={{-18,30},{-12,30}},
        color={255,0,255}));
    connect(delOffCoo.y, notDelOffCoo.u)
      annotation(Line(points={{-18,-10},{-12,-10}},
        color={255,0,255}));
    connect(u1OnCoo.y, vioCooAftHea.u1)
      annotation(Line(points={{-78,-10},{-74,-10},{-74,-24},{16,-24},{16,-10},{18,-10}},
        color={255,0,255}));
    connect(notDelOffHea.y, vioCooAftHea.u2)
      annotation(Line(points={{12,30},{14,30},{14,-18},{18,-18}},
        color={255,0,255}));
    connect(u1OnHea.y, vioHeaAftCoo.u1)
      annotation(Line(points={{-78,30},{-74,30},{-74,44},{16,44},{16,30},{18,30}},
        color={255,0,255}));
    connect(notDelOffCoo.y, vioHeaAftCoo.u2)
      annotation(Line(points={{12,-10},{14,-10},{14,22},{18,22}},
        color={255,0,255}));
    connect(vioCooAftHea.y, vioModOff.u1)
      annotation(Line(points={{42,-10},{44,-10},{44,-34},{-34,-34},{-34,-50},{-32,-50}},
        color={255,0,255}));
    connect(vioHeaAftCoo.y, vioModOff.u2)
      annotation(Line(points={{42,30},{46,30},{46,-36},{-36,-36},{-36,-58},{-32,-58}},
        color={255,0,255}));
    connect(vioModOff.y, xorHea.u1)
      annotation(Line(points={{-8,-50},{-4,-50},{-4,-80},{-2,-80}},
        color={255,0,255}));
  end if;
  connect(holOn.y, xorOn.u2)
    annotation(Line(points={{-38,60},{-20,60},{-20,52},{-2,52}},
      color={255,0,255}));
  connect(holHea.y, xorHea.u2)
    annotation(Line(points={{-38,-80},{-20,-80},{-20,-88},{-2,-88}},
      color={255,0,255}));
  connect(xorOn.y, nor.u1)
    annotation(Line(points={{22,60},{40,60},{40,0},{48,0}},
      color={255,0,255}));
  connect(xorHea.y, nor.u2)
    annotation(Line(points={{22,-80},{40,-80},{40,-8},{48,-8}},
      color={255,0,255}));
  connect(nor.y, assRunTim.u)
    annotation(Line(points={{72,0},{88,0}},
      color={255,0,255}));
annotation(defaultComponentName="assMinRunTimHp",
  Icon(coordinateSystem(preserveAspectRatio=false),
    graphics={Text(extent={{-150,150},{150,110}},
      textString="%name",
      textColor={0,0,255}),
    Rectangle(extent={{-100,100},{100,-100}},
      lineColor={0,0,0},
      fillColor={255,255,255},
      fillPattern=FillPattern.Solid),
    Polygon(points={{0,76},{-80,-64},{80,-64},{0,76}},
      fillColor={0,0,0},
      fillPattern=FillPattern.Solid,
      pattern=LinePattern.None,
      lineColor={0,0,0}),
    Polygon(points={{0,68},{-72,-60},{72,-60},{0,68}},
      lineColor={0,0,0},
      fillColor={255,255,170},
      fillPattern=FillPattern.Solid),
    Rectangle(extent={{-4,38},{2,-24}},
      fillColor={0,0,0},
      fillPattern=FillPattern.Solid,
      pattern=LinePattern.None),
    Ellipse(extent={{-6,-32},{4,-42}},
      pattern=LinePattern.None,
      fillColor={0,0,0},
      fillPattern=FillPattern.Solid)}),
  Diagram(coordinateSystem(preserveAspectRatio=false,
    extent={{-120,-140},{120,140}})),
  Documentation(
    info="<html>
<p>
  This block asserts that each heat pump does not short cycle, based on its
  enable and heating/cooling mode commands.
</p>
<p>
  If <code>use_runTim=true</code> (default), it asserts that the heat pump has
  been enabled in the same mode for at least <code>dt_min</code> before its
  enable command turns <code>false</code> or its mode command changes.
</p>
<p>
  If <code>use_runTim=false</code>, it asserts that the heat pump has been
  commanded off for at least <code>dt_min</code> before its enable command
  turns <code>true</code> again or before it is enabled in the opposite mode.
</p>
</html>",
    revisions="<html>
<ul>
  <li>
    December 9, 2026, by Michael Wetter:<br/>
    Evaluated minimum runtime and minimum off-time assertions on mode-qualified active commands rather than holding the raw mode signal <code>u1Hea</code>.<br/>
    This is for
    <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
  </li>
  <li>
    July 10, 2026, by Antoine Gautier:<br />
    First implementation.
  </li>
</ul>
</html>"));
end AssertMinimumRuntime;
