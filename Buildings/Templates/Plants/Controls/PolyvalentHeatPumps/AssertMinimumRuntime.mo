within Buildings.Templates.Plants.Controls.PolyvalentHeatPumps;
block AssertMinimumRuntime
  "Assert that polyvalent heat pumps are not short cycling"
  parameter Boolean use_runTim = true
    "Set to true to assert minimum runtime, false for minimum off time"
    annotation(Evaluate=true);
  parameter Integer nUni(final min=1) "Number of units";
  parameter Real dt_min(final min=0, final unit="s") = 10 * 60
    "Minimum runtime or off-time";
  parameter String message = if use_runTim
    then "Polyvalent HP minimum runtime is not met."
    else "Polyvalent HP minimum off-time is not met."
    "Warning message";
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1Hea[nUni]
    "Polyvalent HP heating on/off command"
    annotation(Placement(transformation(extent={{-160,40},{-120,80}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1Coo[nUni]
    "Polyvalent HP cooling on/off command"
    annotation(Placement(transformation(extent={{-160,-100},{-120,-60}}),
      iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Logical.Nor nor[nUni]
    "True if minimum runtime or off-time is met"
    annotation(Placement(transformation(extent={{50,-10},{70,10}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assRunTim[nUni](
    each message=message)
    "Assert that minimum runtime or off-time is met"
    annotation(Placement(transformation(extent={{90,-10},{110,10}})));
protected
  Buildings.Controls.OBC.CDL.Logical.Not notHea[nUni]
    "True if heating is commanded off"
    annotation(Placement(transformation(extent={{-110,30},{-90,50}})));
  Buildings.Controls.OBC.CDL.Logical.Not notCoo[nUni]
    "True if cooling is commanded off"
    annotation(Placement(transformation(extent={{-110,-110},{-90,-90}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant fal[nUni](
    each final k=false)
    if not use_runTim
    "Constant false signal for one-way latch"
    annotation(Placement(transformation(extent={{-110,-10},{-90,10}})));
  Buildings.Controls.OBC.CDL.Logical.Latch hasRunHea[nUni]
    if not use_runTim
    "True once unit has been commanded on in heating"
    annotation(Placement(transformation(extent={{-84,70},{-64,90}})));
  Buildings.Controls.OBC.CDL.Logical.Latch hasRunCoo[nUni]
    if not use_runTim
    "True once unit has been commanded on in cooling"
    annotation(Placement(transformation(extent={{-84,-70},{-64,-50}})));
  Buildings.Controls.OBC.CDL.Logical.And offHea[nUni]
    if not use_runTim
    "True if unit is off after having run in heating"
    annotation(Placement(transformation(extent={{-58,50},{-38,70}})));
  Buildings.Controls.OBC.CDL.Logical.And offCoo[nUni]
    if not use_runTim
    "True if unit is off after having run in cooling"
    annotation(Placement(transformation(extent={{-58,-90},{-38,-70}})));
  Utilities.PlaceholderLogical monHea[nUni](
    each final have_inp=not use_runTim,
    each final have_inpPh=true)
    "State whose minimum duration is monitored for heating"
    annotation(Placement(transformation(extent={{-32,50},{-12,70}})));
  Utilities.PlaceholderLogical monCoo[nUni](
    each final have_inp=not use_runTim,
    each final have_inpPh=true)
    "State whose minimum duration is monitored for cooling"
    annotation(Placement(transformation(extent={{-32,-90},{-12,-70}})));
  Utilities.PlaceholderLogical exiHea[nUni](
    each final have_inp=use_runTim,
    each final have_inpPh=true)
    "State exit signal for heating"
    annotation(Placement(transformation(extent={{-32,20},{-12,40}})));
  Utilities.PlaceholderLogical exiCoo[nUni](
    each final have_inp=use_runTim,
    each final have_inpPh=true)
    "State exit signal for cooling"
    annotation(Placement(transformation(extent={{-32,-120},{-12,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Timer timHea[nUni](
    each final t=dt_min)
    "Elapsed time in monitored heating state"
    annotation(Placement(transformation(extent={{-6,70},{14,90}})));
  Buildings.Controls.OBC.CDL.Logical.Timer timCoo[nUni](
    each final t=dt_min)
    "Elapsed time in monitored cooling state"
    annotation(Placement(transformation(extent={{-6,-70},{14,-50}})));
  Buildings.Controls.OBC.CDL.Logical.Latch latHea[nUni]
    "True while mandatory heating hold window has not elapsed"
    annotation(Placement(transformation(extent={{-6,44},{14,64}})));
  Buildings.Controls.OBC.CDL.Logical.Latch latCoo[nUni]
    "True while mandatory cooling hold window has not elapsed"
    annotation(Placement(transformation(extent={{-6,-96},{14,-76}})));
  Buildings.Controls.OBC.CDL.Logical.And vioHea[nUni]
    "True if heating minimum runtime or off-time is violated"
    annotation(Placement(transformation(extent={{20,44},{40,64}})));
  Buildings.Controls.OBC.CDL.Logical.And vioCoo[nUni]
    "True if cooling minimum runtime or off-time is violated"
    annotation(Placement(transformation(extent={{20,-96},{40,-76}})));
equation
  connect(u1Hea, notHea.u)
    annotation(Line(points={{-140,60},{-120,60},{-120,40},{-112,40}},
      color={255,0,255}));
  connect(u1Coo, notCoo.u)
    annotation(Line(points={{-140,-80},{-120,-80},{-120,-100},{-112,-100}},
      color={255,0,255}));
  connect(u1Hea, hasRunHea.u)
    annotation(Line(points={{-140,60},{-120,60},{-120,80},{-86,80}},
      color={255,0,255}));
  connect(fal.y, hasRunHea.clr)
    annotation(Line(points={{-88,0},{-86,0},{-86,74}},
      color={255,0,255}));
  connect(u1Coo, hasRunCoo.u)
    annotation(Line(points={{-140,-80},{-120,-80},{-120,-60},{-86,-60}},
      color={255,0,255}));
  connect(fal.y, hasRunCoo.clr)
    annotation(Line(points={{-88,0},{-86,0},{-86,-66}},
      color={255,0,255}));
  connect(hasRunHea.y, offHea.u1)
    annotation(Line(points={{-62,80},{-60,80},{-60,60}},
      color={255,0,255}));
  connect(notHea.y, offHea.u2)
    annotation(Line(points={{-88,40},{-60,40},{-60,52}},
      color={255,0,255}));
  connect(hasRunCoo.y, offCoo.u1)
    annotation(Line(points={{-62,-60},{-60,-60},{-60,-80}},
      color={255,0,255}));
  connect(notCoo.y, offCoo.u2)
    annotation(Line(points={{-88,-100},{-60,-100},{-60,-88}},
      color={255,0,255}));
  connect(offHea.y, monHea.u)
    annotation(Line(points={{-36,60},{-34,60}},
      color={255,0,255}));
  connect(u1Hea, monHea.uPh)
    annotation(Line(points={{-140,60},{-34,60},{-34,54}},
      color={255,0,255}));
  connect(offCoo.y, monCoo.u)
    annotation(Line(points={{-36,-80},{-34,-80}},
      color={255,0,255}));
  connect(u1Coo, monCoo.uPh)
    annotation(Line(points={{-140,-80},{-34,-80},{-34,-86}},
      color={255,0,255}));
  connect(notHea.y, exiHea.u)
    annotation(Line(points={{-88,40},{-34,40},{-34,30}},
      color={255,0,255}));
  connect(u1Hea, exiHea.uPh)
    annotation(Line(points={{-140,60},{-120,60},{-120,24},{-34,24}},
      color={255,0,255}));
  connect(notCoo.y, exiCoo.u)
    annotation(Line(points={{-88,-100},{-34,-100},{-34,-110}},
      color={255,0,255}));
  connect(u1Coo, exiCoo.uPh)
    annotation(Line(points={{-140,-80},{-120,-80},{-120,-116},{-34,-116}},
      color={255,0,255}));
  connect(monHea.y, timHea.u)
    annotation(Line(points={{-10,60},{-8,60},{-8,80}},
      color={255,0,255}));
  connect(monHea.y, latHea.u)
    annotation(Line(points={{-10,60},{-8,60},{-8,54}},
      color={255,0,255}));
  connect(timHea.passed, latHea.clr)
    annotation(Line(points={{16,72},{18,72},{18,48},{-8,48}},
      color={255,0,255}));
  connect(monCoo.y, timCoo.u)
    annotation(Line(points={{-10,-80},{-8,-80},{-8,-60}},
      color={255,0,255}));
  connect(monCoo.y, latCoo.u)
    annotation(Line(points={{-10,-80},{-8,-80},{-8,-86}},
      color={255,0,255}));
  connect(timCoo.passed, latCoo.clr)
    annotation(Line(points={{16,-68},{18,-68},{18,-92},{-8,-92}},
      color={255,0,255}));
  connect(latHea.y, vioHea.u1)
    annotation(Line(points={{16,54},{18,54}},
      color={255,0,255}));
  connect(exiHea.y, vioHea.u2)
    annotation(Line(points={{-10,30},{18,30},{18,46}},
      color={255,0,255}));
  connect(latCoo.y, vioCoo.u1)
    annotation(Line(points={{16,-86},{18,-86}},
      color={255,0,255}));
  connect(exiCoo.y, vioCoo.u2)
    annotation(Line(points={{-10,-110},{18,-110},{18,-94}},
      color={255,0,255}));
  connect(vioHea.y, nor.u1)
    annotation(Line(points={{42,54},{44,54},{44,0},{48,0}},
      color={255,0,255}));
  connect(vioCoo.y, nor.u2)
    annotation(Line(points={{42,-86},{44,-86},{44,-8},{48,-8}},
      color={255,0,255}));
  connect(nor.y, assRunTim.u)
    annotation(Line(points={{72,0},{88,0}},
      color={255,0,255}));
annotation(defaultComponentName="assMinRunTimPhp",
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
  This block asserts that each polyvalent heat pump does not short cycle,
  based on its heating and cooling on/off commands.
</p>
<p>
  If <code>use_runTim=true</code> (default), it asserts that each mode command
  remains <code>true</code> for at least <code>dt_min</code> before it turns
  <code>false</code>.
</p>
<p>
  If <code>use_runTim=false</code>, it asserts that each mode command remains
  <code>false</code> for at least <code>dt_min</code> before it turns
  <code>true</code>.
</p>
</html>",
    revisions="<html>
<ul>
  <li>
    December 9, 2026, by Michael Wetter:<br/>
    Replaced <code>TrueFalseHold</code> comparison with timer and latch logic so initial startup within <code>dt_min</code> does not trigger a false minimum off-time warning and consecutive short cycles are detected.<br/>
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
