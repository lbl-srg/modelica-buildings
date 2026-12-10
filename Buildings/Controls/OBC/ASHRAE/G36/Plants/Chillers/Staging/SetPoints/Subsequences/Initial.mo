within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences;
block Initial "Outputs the initial stage"

  parameter Boolean have_WSE = true
    "true = plant has a WSE, false = plant does not have WSE";

  parameter Real wseDt = 1
    "Offset for checking waterside economizer leaving water temperature"
    annotation (Dialog(tab="Advanced", enable=have_WSE));

  parameter Real heaExcAppDes(
    final unit="K",
    final quantity="TemperatureDifference",
    displayUnit="degC")=2
      "Design heat exchanger approach"
    annotation (Dialog(group="Waterside economizer", enable=have_WSE));

  parameter Real cooTowAppDes(
    final unit="K",
    final quantity="TemperatureDifference",
    displayUnit="degC")=2
      "Design cooling tower approach"
    annotation (Dialog(group="Waterside economizer", enable=have_WSE));

  parameter Real TOutWetDes(
    final unit="K",
    final quantity="ThermodynamicTemperature",
    displayUnit="degC")=288.15
      "Design outdoor air wet bulb temperature"
    annotation (Dialog(group="Waterside economizer", enable=have_WSE));

  parameter Real VHeaExcDes_flow(
    final unit="m3/s",
    final quantity="VolumeFlowRate",
    displayUnit="m3/s")=0.01
      "Design heat exchanger chilled water flow rate"
    annotation (Dialog(group="Waterside economizer", enable=have_WSE));

  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uUp
    "First higher available chiller stage"
    annotation (Placement(transformation(extent={{-280,-60},{-240,-20}}),
      iconTransformation(extent={{-140,-20},{-100,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TOutWet(
    final unit="K",
    final quantity="ThermodynamicTemperature") if have_WSE
    "Outdoor air wet bulb temperature"
    annotation (Placement(transformation(extent={{-280,50},{-240,90}}),
      iconTransformation(extent={{-140,70},{-100,110}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput uTunPar if have_WSE
    "Tuning parameter as at last plant disable"
    annotation (Placement(transformation(extent={{-280,-20},{-240,20}}),
      iconTransformation(extent={{-140,40},{-100,80}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TChiWatSupSet(
    final unit="K",
    final quantity="ThermodynamicTemperature") if have_WSE
    "Chilled water supply setpoint"
    annotation (Placement(transformation(extent={{-280,90},{-240,130}}),
      iconTransformation(extent={{-140,10},{-100,50}})));

  Buildings.Controls.OBC.CDL.Interfaces.IntegerOutput yIni
    "Initial chiller plant stage"
    annotation (Placement(transformation(extent={{240,-10},{260,10}}),
    iconTransformation(extent={{100,-10},{120,10}})));

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uPla
    "Plant enable signal"
    annotation (Placement(transformation(extent={{-280,-110},{-240,-70}}),
    iconTransformation(extent={{-140,-80},{-100,-40}})));

  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler triSam
    "Samples first available stage up at plant enable"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

//protected
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Economizers.Subsequences.PredictedOutletTemperature
    wseTOut(
    final heaExcAppDes=heaExcAppDes,
    final cooTowAppDes=cooTowAppDes,
    final TOutWetDes=TOutWetDes,
    final VHeaExcDes_flow=VHeaExcDes_flow) if have_WSE
    "Waterside economizer outlet temperature predictor"
    annotation (Placement(transformation(extent={{-160,20},{-140,40}})));

  Buildings.Controls.OBC.CDL.Conversions.IntegerToReal intToRea "Type converter"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));

  Buildings.Controls.OBC.CDL.Conversions.RealToInteger reaToInt "Type converter"
    annotation (Placement(transformation(extent={{160,80},{180,100}})));

  Buildings.Controls.OBC.CDL.Reals.Sources.Constant staZer(
    final k=0)
    "Zero stage"
    annotation (Placement(transformation(extent={{40,100},{60,120}})));

  Buildings.Controls.OBC.CDL.Reals.Hysteresis hys1(
    final uLow=0,
    final uHigh=wseDt) if have_WSE
    "Check if the initial predicted heat exchange leaving water temperature is greater than chilled water supply temperature setpoint less offset"
    annotation (Placement(transformation(extent={{0,80},{20,100}})));

  Buildings.Controls.OBC.CDL.Reals.Subtract sub1 if have_WSE
    "Difference between predicted heat exchanger leaving water temperature and chilled water supply temperature setpoint"
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));

  Buildings.Controls.OBC.CDL.Reals.Switch swi "Logical switch"
    annotation (Placement(transformation(extent={{100,80},{120,100}})));

  Buildings.Controls.OBC.CDL.Logical.Sources.Constant noWSE(
    final k=false) if not have_WSE "Replacement signal for no WSE case"
    annotation (Placement(transformation(extent={{0,40},{20,60}})));

  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con3(
    final k=VHeaExcDes_flow) if have_WSE
    "Design heat exchanger chiller water flow rate"
    annotation (Placement(transformation(extent={{-220,20},{-200,40}})));

  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler triSam1 if have_WSE
    "Samples the difference at plant enable"
    annotation (Placement(transformation(extent={{-50,80},{-30,100}})));

protected
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant conTru(
    final k=true)
    "Constant true for initialization trigger"
    annotation (Placement(transformation(extent={{-220,-130},{-200,-110}})));

  Buildings.Controls.OBC.CDL.Logical.TrueDelay truDelIni(
    final delayTime=Buildings.Controls.OBC.CDL.Constants.small,
    final delayOnInit=true)
    "Generates a trigger immediately after initialization when plant starts enabled"
    annotation (Placement(transformation(extent={{-180,-130},{-160,-110}})));

  Buildings.Controls.OBC.CDL.Logical.Edge edgIni
    "Detects rising edge of initialization delay"
    annotation (Placement(transformation(extent={{-150,-130},{-130,-110}})));

  Buildings.Controls.OBC.CDL.Logical.Edge edgPla
    "Detects rising edge of plant enable"
    annotation (Placement(transformation(extent={{-180,-90},{-160,-70}})));

  Buildings.Controls.OBC.CDL.Logical.And andEdgPla
    "Plant enable rising edge after initialization"
    annotation (Placement(transformation(extent={{-140,-90},{-120,-70}})));

  Buildings.Controls.OBC.CDL.Logical.And andIniTri
    "Initial plant-enabled trigger"
    annotation (Placement(transformation(extent={{-120,-130},{-100,-110}})));

  Buildings.Controls.OBC.CDL.Logical.Or orTri
    "Combined trigger at startup or plant enable"
    annotation (Placement(transformation(extent={{-90,-100},{-70,-80}})));

  Buildings.Controls.OBC.CDL.Logical.Sources.Constant conFal(
    final k=false)
    "Constant false clear input"
    annotation (Placement(transformation(extent={{-90,-134},{-70,-114}})));

  Buildings.Controls.OBC.CDL.Logical.Latch latSam
    "True once the initial stage has been sampled"
    annotation (Placement(transformation(extent={{-54,-110},{-34,-90}})));

  Buildings.Controls.OBC.CDL.Logical.Not notSam
    "True before the sampler has been triggered"
    annotation (Placement(transformation(extent={{-20,-110},{0,-90}})));

  Buildings.Controls.OBC.CDL.Logical.And andPreSam
    "True at initialization when plant starts enabled before sampler triggers"
    annotation (Placement(transformation(extent={{16,-100},{36,-80}})));

  Buildings.Controls.OBC.CDL.Reals.Switch swiUp
    "Outputs live uUp at initialization before sampler triggers"
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));

  Buildings.Controls.OBC.CDL.Reals.Switch swiWse if have_WSE
    "Outputs live WSE temperature difference at initialization before sampler triggers"
    annotation (Placement(transformation(extent={{-24,40},{-4,60}})));

  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greThrWse(
    final t=wseDt) if have_WSE
    "Checks if predicted WSE leaving water temperature is at least wseDt below chilled water supply setpoint"
    annotation (Placement(transformation(extent={{30,40},{50,60}})));
equation
  connect(reaToInt.y, yIni)
    annotation (Line(points={{182,90},{200,90},{200,0},{250,0}}, color={255,127,0}));
  connect(noWSE.y,swi. u2)
    annotation (Line(points={{22,50},{70,50},{70,90},{98,90}},
      color={255,0,255}));
  connect(greThrWse.y, swi.u2)
    annotation (Line(points={{52,50},{70,50},{70,90},{98,90}}, color={255,0,255}));
  connect(wseTOut.TOutWet,TOutWet)
    annotation (Line(points={{-162,38},{-180,38},{-180,70},{-260,70}},
      color={0,0,127}));
  connect(con3.y,wseTOut. VChiWat_flow)
    annotation (Line(points={{-198,30},{-162,30}},
      color={0,0,127}));
  connect(wseTOut.uTunPar,uTunPar)
    annotation (Line(points={{-162,22},{-180,22},{-180,0},{-260,0}},
      color={0,0,127}));
  connect(TChiWatSupSet,sub1. u1)
    annotation (Line(points={{-260,110},{-170,110},{-170,96},{-102,96}},
      color={0,0,127}));
  connect(staZer.y,swi. u1)
    annotation (Line(points={{62,110},{80,110},{80,98},{98,98}}, color={0,0,127}));
  connect(uUp, intToRea.u) annotation (Line(points={{-260,-40},{-140,-40},{-140,
          0},{-102,0}},color={255,127,0}));
  connect(swi.y, reaToInt.u) annotation (Line(points={{122,90},{158,90}},
                     color={0,0,127}));
  connect(intToRea.y, triSam.u)
    annotation (Line(points={{-78,0},{-12,0}}, color={0,0,127}));
  connect(intToRea.y, swiUp.u1)
    annotation (Line(points={{-78,0},{-70,0},{-70,18},{30,18},{30,8},{38,8}}, color={0,0,127}));
  connect(andPreSam.y, swiUp.u2)
    annotation (Line(points={{38,-90},{34,-90},{34,0},{38,0}}, color={255,0,255}));
  connect(triSam.y, swiUp.u3)
    annotation (Line(points={{12,0},{24,0},{24,-8},{38,-8}}, color={0,0,127}));
  connect(swiUp.y, swi.u3)
    annotation (Line(points={{62,0},{80,0},{80,82},{98,82}}, color={0,0,127}));
  connect(wseTOut.y, sub1.u2) annotation (Line(points={{-138,30},{-120,30},{
          -120,84},{-102,84}}, color={0,0,127}));
  connect(sub1.y, triSam1.u)
    annotation (Line(points={{-78,90},{-52,90}}, color={0,0,127}));
  connect(triSam1.y, hys1.u)
    annotation (Line(points={{-28,90},{-2,90}}, color={0,0,127}));
  connect(sub1.y, swiWse.u1)
    annotation (Line(points={{-78,90},{-70,90},{-70,58},{-26,58}}, color={0,0,127}));
  connect(andPreSam.y, swiWse.u2)
    annotation (Line(points={{38,-90},{44,-90},{44,-30},{-32,-30},{-32,50},{-26,50}}, color={255,0,255}));
  connect(triSam1.y, swiWse.u3)
    annotation (Line(points={{-28,90},{-26,90},{-26,42}}, color={0,0,127}));
  connect(swiWse.y, greThrWse.u)
    annotation (Line(points={{-2,50},{28,50}}, color={0,0,127}));
  connect(conTru.y, truDelIni.u)
    annotation (Line(points={{-198,-120},{-182,-120}}, color={255,0,255}));
  connect(truDelIni.y, edgIni.u)
    annotation (Line(points={{-158,-120},{-152,-120}}, color={255,0,255}));
  connect(uPla, edgPla.u)
    annotation (Line(points={{-260,-90},{-182,-90},{-182,-80}}, color={255,0,255}));
  connect(edgPla.y, andEdgPla.u1)
    annotation (Line(points={{-158,-80},{-142,-80}}, color={255,0,255}));
  connect(truDelIni.y, andEdgPla.u2)
    annotation (Line(points={{-158,-120},{-154,-120},{-154,-88},{-142,-88}}, color={255,0,255}));
  connect(uPla, andIniTri.u1)
    annotation (Line(points={{-260,-90},{-230,-90},{-230,-102},{-126,-102},{-126,-120},{-122,-120}}, color={255,0,255}));
  connect(edgIni.y, andIniTri.u2)
    annotation (Line(points={{-128,-120},{-124,-120},{-124,-128},{-122,-128}}, color={255,0,255}));
  connect(andEdgPla.y, orTri.u1)
    annotation (Line(points={{-118,-80},{-106,-80},{-106,-90},{-92,-90}}, color={255,0,255}));
  connect(andIniTri.y, orTri.u2)
    annotation (Line(points={{-98,-120},{-94,-120},{-94,-98},{-92,-98}}, color={255,0,255}));
  connect(orTri.y, latSam.u)
    annotation (Line(points={{-68,-90},{-62,-90},{-62,-100},{-56,-100}}, color={255,0,255}));
  connect(conFal.y, latSam.clr)
    annotation (Line(points={{-68,-124},{-62,-124},{-62,-106},{-56,-106}}, color={255,0,255}));
  connect(latSam.y, notSam.u)
    annotation (Line(points={{-32,-100},{-22,-100}}, color={255,0,255}));
  connect(uPla, andPreSam.u1)
    annotation (Line(points={{-260,-90},{-230,-90},{-230,-72},{10,-72},{10,-90},{14,-90}}, color={255,0,255}));
  connect(notSam.y, andPreSam.u2)
    annotation (Line(points={{2,-100},{10,-100},{10,-98},{14,-98}}, color={255,0,255}));
  connect(orTri.y, triSam.trigger)
    annotation (Line(points={{-68,-90},{0,-90},{0,-12}}, color={255,0,255}));
  connect(orTri.y, triSam1.trigger) annotation (Line(points={{-68,-90},{-40,-90},{
          -40,78}}, color={255,0,255}));
annotation (defaultComponentName = "iniSta",
        Icon(graphics={
        Rectangle(
        extent={{-100,-100},{100,100}},
        lineColor={0,0,127},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
        Text(
          extent={{-120,146},{100,108}},
          textColor={0,0,255},
          textString="%name"),
        Line(
          points={{-54,-50},{-2,-50},{-2,54},{50,54}},
          color={244,125,35},
          thickness=0.5),
        Text(
          extent={{-68,-44},{58,-114}},
          textColor={0,0,0},
          textString="At Enable")}),
        Diagram(coordinateSystem(preserveAspectRatio=false,
          extent={{-240,-140},{240,140}})),
Documentation(info="<html>
<p>
This subsequence is not directly specified in Guideline 36-2021 as it provides a side
calculation about the generalization of the staging sequences for any
number of chillers and stages provided by the user.
</p>
<p>
Determines the initial stage upon plant startup for both plants with and
without a WSE. It is implemented according to section 5.20.4.15 of Guideline 36-2021,
under part g. (primary-only) and part p. (primary-secondary) plants.
</p>
<p>
The initial stage <code>yIni</code> is defined as:
</p>
<p>
When the plant is enabled and the plant has no waterside economizer
(<code>have_WSE</code>=false), the initial stage will be the lowest available
stage <code>uUp</code>.
</p>
<p>
When the plant is enabled and the plant has the waterside economizer
(<code>have_WSE</code>=true), the initial stage will be:
</p>
<ul>
<li>If predicted waterside economizer outlet temperature calculated using
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Economizers.Subsequences.PredictedOutletTemperature\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Economizers.Subsequences.PredictedOutletTemperature</a>
with predicted heat exchanger part load ratio <code>PLRHeaExc</code> set to 1
is at least <code>wseDt</code> below the chilled water supply temperature
setpoint <code>TChiWatSupSet</code>, then the initial stage will be 0, meaning
that the plant initiates in a waterside economizer only mode.
</li>
<li>
Otherwise, the initial stage will be the lowest available stage <code>uUp</code>.
</li>
</ul>
<p>
The following state machine chart illustrates the initial stage selection for plants with a waterside economizer:
</p>
<p align=\"center\">
<img alt=\"Image of initial stage selection state machine chart\"
src=\"modelica://Buildings/Resources/Images/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/InitialStageSelectionStateGraph.png\"/>
</p>
</html>",
revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Sampled the initial stage when <code>uPla</code> is already <code>true</code> at initialization and replaced cross-startup hysteresis with threshold comparison <code>greThrWse</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
January 19, 2021, by Milica Grahovac:<br/>
Added state chart illustration.
</li>
<li>
March 12, 2020, by Milica Grahovac:<br/>
First implementation.
</li>
</ul>
</html>"));
end Initial;
