within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Generic.PlantEnable;
block EnableDevices
  "Enable devices when plants is enabled in chiller mode or waterside economizer mode"

  parameter Integer nChiWatPum = 2
    "Total number of chilled water pumps";
  parameter Integer nConWatPum = 2
    "Total number of condenser water pumps";
  parameter Boolean have_airCoo=false
    "True: the plant has air cooled chiller";

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uPla
    "Plant enable signal"
    annotation (Placement(transformation(extent={{-200,80},{-160,120}}),
        iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uIni
    "Initial chiller stage (at plant enable)"
    annotation (Placement(transformation(extent={{-200,40},{-160,80}}),
        iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uChiSta
    "Current chiller stage"
    annotation (Placement(transformation(extent={{-200,0},{-160,40}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiWatPum[nChiWatPum]
    "Chilled water pump proven on"
    annotation (Placement(transformation(extent={{-200,-80},{-160,-40}}),
        iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uConWatPum[nConWatPum]
    if not have_airCoo
    "Condenser water pump proven on"
    annotation (Placement(transformation(extent={{-200,-130},{-160,-90}}),
        iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yEnaPlaPro
    "True: it is in the plant enabling process"
    annotation (Placement(transformation(extent={{160,80},{200,120}}),
        iconTransformation(extent={{100,70},{140,110}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yChiWatIsoVal
    "Lead chiller chilled water isolation valve commanded open"
    annotation (Placement(transformation(extent={{160,10},{200,50}}),
        iconTransformation(extent={{100,40},{140,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yConWatIsoVal
    if not have_airCoo
    "Lead chiller condenser water isolation valve commanded open"
    annotation (Placement(transformation(extent={{160,-20},{200,20}}),
        iconTransformation(extent={{100,20},{140,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yLeaPriChiPum
    "Lead primary chilled water pump commanded on"
    annotation (Placement(transformation(extent={{160,-50},{200,-10}}),
        iconTransformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yLeaConPum
    if not have_airCoo
    "Lead condenser water pump commanded on"
    annotation (Placement(transformation(extent={{160,-80},{200,-40}}),
        iconTransformation(extent={{100,-50},{140,-10}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yLeaTowCel
    if not have_airCoo
    "Lead cooling tower cell commanded on"
    annotation (Placement(transformation(extent={{160,-110},{200,-70}}),
        iconTransformation(extent={{100,-80},{140,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yLeaChi
    "Lead chiller commanded on"
    annotation (Placement(transformation(extent={{160,-140},{200,-100}}),
        iconTransformation(extent={{100,-110},{140,-70}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEqu1
    "Check if current stage is initial stage"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  Buildings.Controls.OBC.CDL.Logical.Not not1
    "Not in initial stage"
    annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  Buildings.Controls.OBC.CDL.Logical.Latch enaPro
    "True: plant enabled, false once chiller stage departs initial stage"
    annotation (Placement(transformation(extent={{0,90},{20,110}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conInt(
    final k=1)
    "Stage 1, meaning it stages in chiller mode"
    annotation (Placement(transformation(extent={{-120,-10},{-100,10}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intChiMod
    "Output true if it is enabled in chiller mode"
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  Buildings.Controls.OBC.CDL.Logical.And and1
    "Enabled devices associate with chiller mode operation"
    annotation (Placement(transformation(extent={{100,20},{120,40}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr chiWatPumOn(
    final nin=nChiWatPum)
    "Check if there is any chilled water pump proven on"
    annotation (Placement(transformation(extent={{-120,-70},{-100,-50}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr conWatPumOn(
    final nin=nConWatPum)
    if not have_airCoo
    "Check if there is any condenser water pump proven on"
    annotation (Placement(transformation(extent={{-120,-120},{-100,-100}})));
  Buildings.Controls.OBC.CDL.Logical.And and2
    "Check if the lead pumps are proven on"
    annotation (Placement(transformation(extent={{0,-70},{20,-50}})));
  Buildings.Controls.OBC.CDL.Logical.And and3
    "Enable lead chiller"
    annotation (Placement(transformation(extent={{100,-130},{120,-110}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con(
    final k=true) if have_airCoo
    "Constant true"
    annotation (Placement(transformation(extent={{-60,-120},{-40,-100}})));

protected
  Buildings.Controls.OBC.CDL.Logical.Not notPla
    "Plant disabled"
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Buildings.Controls.OBC.CDL.Logical.Or clrPro
    "Clear plant enabling latch when plant disables or stage changes"
    annotation (Placement(transformation(extent={{-40,76},{-20,96}})));
  Buildings.Controls.OBC.CDL.Integers.GreaterThreshold chiMod(
    final t=0)
    "True when initial stage is in chiller mode"
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));

equation
  connect(uIni, intEqu1.u1) annotation (Line(points={{-180,60},{-102,60}},
          color={255,127,0}));
  connect(uChiSta, intEqu1.u2)
    annotation (Line(points={{-180,20},{-140,20},{-140,52},{-102,52}}, color={255,127,0}));
  connect(intEqu1.y, not1.u)
    annotation (Line(points={{-78,60},{-62,60}}, color={255,0,255}));
  connect(enaPro.y, yEnaPlaPro)
    annotation (Line(points={{22,100},{180,100}}, color={255,0,255}));
  connect(conInt.y, intChiMod.u2) annotation (Line(points={{-98,0},{-60,0},{-60,
          22},{-42,22}}, color={255,127,0}));
  connect(uIni, intChiMod.u1) annotation (Line(points={{-180,60},{-120,60},{-120,
          30},{-42,30}}, color={255,127,0}));
  connect(enaPro.y, and1.u2) annotation (Line(points={{22,100},{80,100},{80,22},
          {98,22}}, color={255,0,255}));
  connect(and1.y, yChiWatIsoVal)
    annotation (Line(points={{122,30},{180,30}}, color={255,0,255}));
  connect(and1.y, yConWatIsoVal) annotation (Line(points={{122,30},{140,30},{140,
          0},{180,0}}, color={255,0,255}));
  connect(uChiWatPum, chiWatPumOn.u)
    annotation (Line(points={{-180,-60},{-122,-60}}, color={255,0,255}));
  connect(uConWatPum, conWatPumOn.u)
    annotation (Line(points={{-180,-110},{-122,-110}}, color={255,0,255}));
  connect(chiWatPumOn.y, and2.u1)
    annotation (Line(points={{-98,-60},{-2,-60}},  color={255,0,255}));
  connect(conWatPumOn.y, and2.u2) annotation (Line(points={{-98,-110},{-80,-110},
          {-80,-68},{-2,-68}},  color={255,0,255}));
  connect(and2.y, and3.u2) annotation (Line(points={{22,-60},{40,-60},{40,-128},
          {98,-128}}, color={255,0,255}));
  connect(and1.y, and3.u1) annotation (Line(points={{122,30},{140,30},{140,0},{60,
          0},{60,-120},{98,-120}},color={255,0,255}));
  connect(and3.y, yLeaChi)
    annotation (Line(points={{122,-120},{180,-120}},color={255,0,255}));
  connect(uPla, notPla.u) annotation (Line(points={{-180,100},{-120,100},{-120,
          90},{-102,90}}, color={255,0,255}));
  connect(not1.y, clrPro.u1) annotation (Line(points={{-38,60},{-46,60},{-46,86},
          {-42,86}}, color={255,0,255}));
  connect(notPla.y, clrPro.u2) annotation (Line(points={{-78,90},{-60,90},{-60,
          78},{-42,78}}, color={255,0,255}));
  connect(clrPro.y, enaPro.clr) annotation (Line(points={{-18,86},{-10,86},{-10,
          94},{-2,94}}, color={255,0,255}));
  connect(uIni, chiMod.u) annotation (Line(points={{-180,60},{-120,60},{-120,0},
          {-42,0}}, color={255,127,0}));
  connect(chiMod.y, and1.u1) annotation (Line(points={{-18,0},{40,0},{40,30},{
          98,30}}, color={255,0,255}));
  connect(enaPro.y, yLeaPriChiPum) annotation (Line(points={{22,100},{80,100},{80,
          -30},{180,-30}},    color={255,0,255}));
  connect(enaPro.y, yLeaConPum) annotation (Line(points={{22,100},{80,100},{80,-60},
          {180,-60}},      color={255,0,255}));
  connect(enaPro.y, yLeaTowCel) annotation (Line(points={{22,100},{80,100},{80,-90},
          {180,-90}},      color={255,0,255}));
  connect(con.y, and2.u2) annotation (Line(points={{-38,-110},{-20,-110},{-20,-68},
          {-2,-68}}, color={255,0,255}));
  connect(uPla, enaPro.u)
    annotation (Line(points={{-180,100},{-2,100}}, color={255,0,255}));
annotation (defaultComponentName = "enaDev",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
    graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(extent={{-100,138},{100,98}},
          textColor={0,0,255},
          textString="%name")}),
  Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-160,-140},{160,140}})),
  Documentation(info="<html>
<p>
It controls the devices when the chiller plant is enabled in chiller mode or
waterside economizer mode. It is implemented as provided in sections 5.20.2.4,
section a and b.
</p>
<ol>
<li>
Open the isolation valves,
<ul>
<li>
If the plant is enabled in waterside economizer mode,
open the condenser water isolation valve of the waterside economizer. This control
is implemented in
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Economizers.Controller\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Economizers.Controller</a>.
</li>
<li>
If the plant is enabled in chiller mode,
open the chilled water isolation valve and the condenser water isolation valve
of the lead chiller.
</li>
</ul>
</li>
<li>
Stage on lead primary chilled water pump, condenser water pump, and cooling
tower respectively.
</li>
<li>
If the plant is enabled in chiller mode,
once the lead pumps are proven on, enable lead chiller.
</li>
</ol>
</html>",
revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Cleared <code>enaPro</code> when <code>uPla</code> becomes false, and checked
<code>uIni &gt; 0</code> for chiller mode.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
July 20, 2022, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end EnableDevices;
