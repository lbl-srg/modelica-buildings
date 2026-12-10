within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Generic.PlantEnable;
block DisableChillers
  "Disable devices when the plant is disabled from chiller mode"
  parameter Boolean have_airCoo=false
    "True: the plant has air cooled chiller";
  parameter Boolean have_WSE=true
    "True if the plant has waterside economizer. When the plant has waterside economizer, the condenser water pump speed must be variable"
    annotation (Dialog(enable=not have_airCoo));
  parameter Integer nChi=2
    "Total number of chillers";
  parameter Integer nChiWatPum = 2
    "Total number of chilled water pumps";
  parameter Integer nConWatPum = 2
    "Total number of condenser water pumps"
    annotation (Dialog(enable=not have_airCoo));
  parameter Integer nTowCel = 2
    "Total number of cooling tower cells"
    annotation (Dialog(enable=not have_airCoo));
  parameter Boolean have_fixSpeConWatPum = false
    "True: the plant has fixed speed condenser water pumps. When the plant has waterside economizer, it must be false"
    annotation (Dialog(enable=not have_airCoo));
  parameter Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator chiIsoValTyp=
    Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chilled water isolation valve type";

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChi[nChi]
    "Chiller commanded on"
    annotation (Placement(transformation(extent={{-240,260},{-200,300}}),
        iconTransformation(extent={{-140,130},{-100,170}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiWatReq[nChi]
    "Chilled water request status for each chiller"
    annotation (Placement(transformation(extent={{-240,230},{-200,270}}),
      iconTransformation(extent={{-140,110},{-100,150}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1ChiWatIsoVal[nChi]
    "Chilled water isolation valve position"
    annotation (Placement(transformation(extent={{-240,170},{-200,210}}),
      iconTransformation(extent={{-140,90},{-100,130}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uChiWatIsoVal[nChi](
    final min=fill(0, nChi),
    final max=fill(1, nChi),
    final unit=fill("1", nChi)) if chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chiller chilled water isolation valve position"
    annotation (Placement(transformation(extent={{-240,150},{-200,190}}),
      iconTransformation(extent={{-140,70},{-100,110}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uConWatReq[nChi]
    if not have_airCoo
    "Condenser water request status for each chiller"
    annotation (Placement(transformation(extent={{-240,80},{-200,120}}),
      iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uConWatIsoVal[nChi](
    final min=fill(0, nChi),
    final max=fill(1, nChi),
    final unit=fill("1", nChi)) if not have_airCoo
    "Chiller condenser water isolation valve position"
    annotation (Placement(transformation(extent={{-240,40},{-200,80}}),
        iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1ConWatIsoVal[nChi]
    if not have_airCoo
    "Condenser water isolation valve commanded setpoint"
    annotation (Placement(transformation(extent={{-240,10},{-200,50}}),
        iconTransformation(extent={{-140,0},{-100,40}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiWatPum[nChiWatPum]
    "Chilled water pump commanded status"
    annotation (Placement(transformation(extent={{-240,-20},{-200,20}}),
        iconTransformation(extent={{-140,-30},{-100,10}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uChiWatPumSpe
    "Chilled water pump speed"
    annotation (Placement(transformation(extent={{-240,-90},{-200,-50}}),
        iconTransformation(extent={{-140,-50},{-100,-10}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput chaPro
    "Indicate if there is a stage up or stage down command"
    annotation (Placement(transformation(extent={{-240,-120},{-200,-80}}),
        iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uConWatPumSpe
    if not have_fixSpeConWatPum and not have_airCoo
    "Condenser water pump speed"
    annotation (Placement(transformation(extent={{-240,-170},{-200,-130}}),
        iconTransformation(extent={{-140,-110},{-100,-70}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uConWatPum[nConWatPum]
    if not have_airCoo "Condenser water pump commanded status"
    annotation (Placement(transformation(extent={{-240,-220},{-200,-180}}),
        iconTransformation(extent={{-140,-130},{-100,-90}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uWSE
    if have_WSE and not have_airCoo
    "Water side economizer status: true = ON, false = OFF"
    annotation (Placement(transformation(extent={{-240,-290},{-200,-250}}),
        iconTransformation(extent={{-140,-160},{-100,-120}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput y1ChiWatIsoVal[nChi]
    "Chiller chilled water isolation valve commanded setpoint"
    annotation (Placement(transformation(extent={{200,230},{240,270}}),
      iconTransformation(extent={{100,80},{140,120}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiWatIsoVal[nChi](
    final unit=fill("1", nChi),
    final min=fill(0, nChi),
    final max=fill(1, nChi)) if chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chiller chilled water isolation valve position setpoints"
    annotation (Placement(transformation(extent={{200,190},{240,230}}),
        iconTransformation(extent={{100,60},{140,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yConWatIsoVal[nChi](
    final unit=fill("1", nChi),
    final min=fill(0, nChi),
    final max=fill(1, nChi)) if not have_airCoo
    "Chiller condenser water isolation valve position setpoints"
    annotation (Placement(transformation(extent={{200,100},{240,140}}),
        iconTransformation(extent={{100,30},{140,70}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput y1ConWatIsoVal[nChi]
    if not have_airCoo
    "Condenser water isolation valve commanded setpoint"
    annotation (Placement(transformation(extent={{200,60},{240,100}}),
        iconTransformation(extent={{100,10},{140,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yChiWatPum[nChiWatPum]
    "Chilled water pump commanded status: true-commanded on"
    annotation (Placement(transformation(extent={{200,20},{240,60}}),
        iconTransformation(extent={{100,-40},{140,0}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiWatPumSpe(
    final unit="1",
    final min=0,
    final max=1) "Chilled water pump speed"
    annotation (Placement(transformation(extent={{200,-70},{240,-30}}),
        iconTransformation(extent={{100,-60},{140,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yConWatPumSpe(
    final unit="1",
    final min=0,
    final max=1) if not have_fixSpeConWatPum and not have_airCoo
    "Condenser water pump speed"
    annotation (Placement(transformation(extent={{200,-150},{240,-110}}),
        iconTransformation(extent={{100,-100},{140,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yConWatPum[nConWatPum]
    if not have_airCoo
    "Condenser water pump commanded status: true-commanded on"
    annotation (Placement(transformation(extent={{200,-230},{240,-190}}),
        iconTransformation(extent={{100,-120},{140,-80}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yTowCel if not
    have_airCoo
    "True: the tower cells should be enabled"
    annotation (Placement(transformation(extent={{200,-270},{240,-230}}),
        iconTransformation(extent={{100,-160},{140,-120}})));

  Buildings.Controls.OBC.CDL.Logical.TrueDelay truDel(
    final delayTime=180)
    "Threshold time after chiller being disabled"
    annotation (Placement(transformation(extent={{-100,270},{-80,290}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr mulOr(
    final nin=nChi)
    "Check if there is any chilled water request"
    annotation (Placement(transformation(extent={{-180,240},{-160,260}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRep1(
    final nout=nChi)
    "Replicate boolean input"
    annotation (Placement(transformation(extent={{80,240},{100,260}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr mulOr1(
    final nin=nChi) if not have_airCoo
    "Check if there is any condenser water request"
    annotation (Placement(transformation(extent={{-180,90},{-160,110}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRep2(
    final nout=nChi) if not have_airCoo
    "Replicate boolean input"
    annotation (Placement(transformation(extent={{60,130},{80,150}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRep5(
    final nout=nConWatPum) if not have_airCoo
    "Replicate boolean input"
    annotation (Placement(transformation(extent={{100,-180},{120,-160}})));
  Buildings.Controls.OBC.CDL.Logical.Not noChi
    "No enabled chiller"
    annotation (Placement(transformation(extent={{-140,270},{-120,290}})));
  Buildings.Controls.OBC.CDL.Logical.Not noChiWatReq
    "No chilled water request"
    annotation (Placement(transformation(extent={{-40,240},{-20,260}})));
  Buildings.Controls.OBC.CDL.Logical.Or cloChiIsoVal
    "Close all chilled water isolation valve"
    annotation (Placement(transformation(extent={{0,270},{20,290}})));
  Buildings.Controls.OBC.CDL.Logical.Switch logSwi[nChi] "Close valve"
    annotation (Placement(transformation(extent={{140,240},{160,260}})));
  Buildings.Controls.OBC.CDL.Logical.Or cloConIsoVal if not have_airCoo
    "Close all condenser water isolation valve"
    annotation (Placement(transformation(extent={{-20,130},{0,150}})));
  Buildings.Controls.OBC.CDL.Logical.Not noConWatReq if not have_airCoo
    "No condenser water request"
    annotation (Placement(transformation(extent={{-60,110},{-40,130}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swi1[nChi] if not have_airCoo
    "Close valve"
    annotation (Placement(transformation(extent={{140,110},{160,130}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swi2 "Disable pumps"
    annotation (Placement(transformation(extent={{160,-60},{180,-40}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swi3
    if not have_fixSpeConWatPum and not have_airCoo "Disable pumps"
    annotation (Placement(transformation(extent={{160,-140},{180,-120}})));
  Buildings.Controls.OBC.CDL.Logical.And and2
    "Plant is disabled and it is not in staging process"
    annotation (Placement(transformation(extent={{40,240},{60,260}})));
  Buildings.Controls.OBC.CDL.Logical.And and1 if not have_airCoo
    "Plant is disabled and it is not in staging process"
    annotation (Placement(transformation(extent={{20,130},{40,150}})));
  Buildings.Controls.OBC.CDL.Logical.Not not4 "Not in staging process"
    annotation (Placement(transformation(extent={{-80,-110},{-60,-90}})));
  Buildings.Controls.OBC.CDL.Logical.And disChi1
    "Chillers are disabled and it is not in staging process"
    annotation (Placement(transformation(extent={{20,-60},{40,-40}})));
  Buildings.Controls.OBC.CDL.Logical.And disChi if not have_airCoo
    "Chillers are disabled and it is not in staging process"
    annotation (Placement(transformation(extent={{20,-140},{40,-120}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr chiMod(
    final nin=nChi)
    "True: the plant has chiller mode"
    annotation (Placement(transformation(extent={{-180,270},{-160,290}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con[nChi](
    final k=fill(0, nChi)) "Constant zero"
    annotation (Placement(transformation(extent={{100,160},{120,180}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con1(final k=0)
    "Constant zero"
    annotation (Placement(transformation(extent={{20,-30},{40,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con2(final k=0)
    if not have_fixSpeConWatPum and not have_airCoo "Constant zero"
    annotation (Placement(transformation(extent={{100,-100},{120,-80}})));
  Buildings.Controls.OBC.CDL.Logical.Not not1 if have_WSE and not have_airCoo
    "Not in staging process"
    annotation (Placement(transformation(extent={{-80,-240},{-60,-220}})));
  Buildings.Controls.OBC.CDL.Logical.And disPla1
    "Plant is disabled and it is not in staging process"
    annotation (Placement(transformation(extent={{60,-60},{80,-40}})));
  Buildings.Controls.OBC.CDL.Logical.And disPla if not have_airCoo
    "Plant is disabled and it is not in staging process"
    annotation (Placement(transformation(extent={{60,-140},{80,-120}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con3(
    final k=true) if not have_WSE or have_airCoo
    "Logical true"
    annotation (Placement(transformation(extent={{-80,-190},{-60,-170}})));
  Buildings.Controls.OBC.CDL.Logical.Or disTow if not have_airCoo
    "Disable cooling tower"
    annotation (Placement(transformation(extent={{80,-260},{100,-240}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con4(
    final k=false) if not have_WSE and not have_airCoo
    "Logical false"
    annotation (Placement(transformation(extent={{-20,-290},{0,-270}})));
  Buildings.Controls.OBC.CDL.Logical.And conWatPum[nConWatPum]
    if not have_airCoo
    "Condenser water pump commanded status"
    annotation (Placement(transformation(extent={{160,-220},{180,-200}})));
  Buildings.Controls.OBC.CDL.Logical.Not not2[nConWatPum] if not have_airCoo
    "Not disable pumps"
    annotation (Placement(transformation(extent={{160,-180},{180,-160}})));
  Buildings.Controls.OBC.CDL.Logical.And chiWatPum1[nChiWatPum]
    "Chilled water pump commanded status"
    annotation (Placement(transformation(extent={{160,30},{180,50}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRep3(
    final nout=nChiWatPum)
    "Replicate boolean input"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  Buildings.Controls.OBC.CDL.Logical.Not not3[nChiWatPum]
    "Not disable pumps"
    annotation (Placement(transformation(extent={{140,-10},{160,10}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con6[nChi](
    final k=fill(false, nChi))
    "Logical false"
    annotation (Placement(transformation(extent={{80,280},{100,300}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swi4[nChi] if chiIsoValTyp ==
    Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Close valve"
    annotation (Placement(transformation(extent={{160,200},{180,220}})));
  Buildings.Controls.OBC.CDL.Logical.Latch enaIsoVal
    "Enable isolation valve"
    annotation (Placement(transformation(extent={{-140,200},{-120,220}})));
  Buildings.Controls.OBC.CDL.Logical.Change chiWatReqCha
    "Any change on the chilled water request"
    annotation (Placement(transformation(extent={{-180,194},{-160,214}})));
  Buildings.Controls.OBC.CDL.Logical.Or enaChiIsoVal
    "Enable chilled water isolation valve"
    annotation (Placement(transformation(extent={{-80,240},{-60,260}})));
  Buildings.Controls.OBC.CDL.Logical.Change conWatReqCha if not have_airCoo
    "Any change on the condenser water request"
    annotation (Placement(transformation(extent={{-180,124},{-160,144}})));
  Buildings.Controls.OBC.CDL.Logical.Latch enaIsoVal1 if not have_airCoo
    "Enable isolation valve"
    annotation (Placement(transformation(extent={{-140,130},{-120,150}})));
  Buildings.Controls.OBC.CDL.Logical.Or enaConIsoVal if not have_airCoo
    "Enable condenser water isolation valve"
    annotation (Placement(transformation(extent={{-100,110},{-80,130}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con5[nChi](
    final k=fill(false, nChi))
    "Logical false"
    annotation (Placement(transformation(extent={{20,90},{40,110}})));
  Buildings.Controls.OBC.CDL.Logical.Switch logSwi1[nChi] if not have_airCoo
    "Condenser water isolation valve commended setpoint"
    annotation (Placement(transformation(extent={{140,70},{160,90}})));

protected
  Buildings.Controls.OBC.CDL.Logical.And disMod
    "True when all chillers are commanded off and plant is not staging"
    annotation (Placement(transformation(extent={{-40,200},{-20,220}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator disModRep(
    final nout=nChi)
    "Replicate disable mode status"
    annotation (Placement(transformation(extent={{-10,200},{10,220}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator truDelRep(
    final nout=nChi)
    "Replicate spin-down timer status"
    annotation (Placement(transformation(extent={{-68,260},{-48,280}})));
  Buildings.Controls.OBC.CDL.Logical.Not noChiReq[nChi]
    "True when chiller does not request chilled water flow"
    annotation (Placement(transformation(extent={{-100,220},{-80,240}})));
  Buildings.Controls.OBC.CDL.Logical.Or chiTimOrReq[nChi]
    "True when spin-down timer elapsed or chiller does not request chilled water"
    annotation (Placement(transformation(extent={{-40,224},{-20,244}})));
  Buildings.Controls.OBC.CDL.Logical.And cloChiVal[nChi]
    "Close chilled water isolation valve for each chiller"
    annotation (Placement(transformation(extent={{40,210},{60,230}})));
  Buildings.Controls.OBC.CDL.Logical.MultiAnd allChiClo(
    final nin=nChi)
    "True when all chilled water isolation valves are closed"
    annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  Buildings.Controls.OBC.CDL.Logical.Not noConReq[nChi] if not have_airCoo
    "True when chiller does not request condenser water flow"
    annotation (Placement(transformation(extent={{-100,70},{-80,90}})));
  Buildings.Controls.OBC.CDL.Logical.Or conTimOrReq[nChi] if not have_airCoo
    "True when spin-down timer elapsed or chiller does not request condenser water"
    annotation (Placement(transformation(extent={{-40,70},{-20,90}})));
  Buildings.Controls.OBC.CDL.Logical.And cloConVal[nChi] if not have_airCoo
    "Close condenser water isolation valve for each chiller"
    annotation (Placement(transformation(extent={{60,70},{80,90}})));
  Buildings.Controls.OBC.CDL.Logical.MultiAnd allConClo(
    final nin=nChi) if not have_airCoo
    "True when all condenser water isolation valves are closed"
    annotation (Placement(transformation(extent={{-10,-140},{10,-120}})));
  Buildings.Controls.OBC.CDL.Logical.Not notDisPla if not have_airCoo
    "Enable cooling towers unless condenser water loop is disabled"
    annotation (Placement(transformation(extent={{140,-260},{160,-240}})));

equation
  connect(uChiWatReq, mulOr.u)
    annotation (Line(points={{-220,250},{-182,250}}, color={255,0,255}));
  connect(truDel.y, cloChiIsoVal.u1)
    annotation (Line(points={{-78,280},{-2,280}}, color={255,0,255}));
  connect(noChiWatReq.y, cloChiIsoVal.u2) annotation (Line(points={{-18,250},{-10,
          250},{-10,272},{-2,272}},  color={255,0,255}));
  connect(noChi.y, disMod.u1) annotation (Line(points={{-118,280},{-110,280},{
          -110,210},{-42,210}}, color={255,0,255}));
  connect(not4.y, disMod.u2) annotation (Line(points={{-58,-100},{-50,-100},{
          -50,202},{-42,202}}, color={255,0,255}));
  connect(uChiWatReq, noChiReq.u) annotation (Line(points={{-220,250},{-196,250},
          {-196,230},{-102,230}}, color={255,0,255}));
  connect(truDel.y, truDelRep.u) annotation (Line(points={{-78,280},{-70,270}},
        color={255,0,255}));
  connect(truDelRep.y, chiTimOrReq.u1) annotation (Line(points={{-46,270},{-44,270},
          {-44,234},{-42,234}}, color={255,0,255}));
  connect(noChiReq.y, chiTimOrReq.u2) annotation (Line(points={{-78,230},{-60,
          230},{-60,226},{-42,226}}, color={255,0,255}));
  connect(disMod.y, disModRep.u) annotation (Line(points={{-18,210},{-12,210}},
      color={255,0,255}));
  connect(disModRep.y, cloChiVal.u1) annotation (Line(points={{12,210},{24,210},{
          24,220},{38,220}}, color={255,0,255}));
  connect(chiTimOrReq.y, cloChiVal.u2) annotation (Line(points={{-18,234},{10,
          234},{10,212},{38,212}}, color={255,0,255}));
  connect(cloChiVal.y, allChiClo.u) annotation (Line(points={{62,220},{70,220},{
          70,-36},{-16,-36},{-16,-50},{-12,-50}}, color={255,0,255}));
  connect(cloChiVal.y, logSwi.u2)
    annotation (Line(points={{62,220},{102,220},{102,250},{138,250}}, color={255,0,255}));
  connect(truDel.y, cloConIsoVal.u1) annotation (Line(points={{-78,280},{-50,280},
          {-50,140},{-22,140}}, color={255,0,255}));
  connect(uConWatReq, mulOr1.u)
    annotation (Line(points={{-220,100},{-182,100}}, color={255,0,255}));
  connect(uConWatReq, noConReq.u) annotation (Line(points={{-220,100},{-196,100},
          {-196,80},{-102,80}}, color={255,0,255}));
  connect(truDelRep.y, conTimOrReq.u1) annotation (Line(points={{-46,270},{-44,270},
          {-44,80},{-42,80}}, color={255,0,255}));
  connect(noConReq.y, conTimOrReq.u2) annotation (Line(points={{-78,80},{-60,80},
          {-60,72},{-42,72}}, color={255,0,255}));
  connect(disModRep.y, cloConVal.u1) annotation (Line(points={{12,210},{24,210},{
          24,80},{58,80}}, color={255,0,255}));
  connect(conTimOrReq.y, cloConVal.u2) annotation (Line(points={{-18,80},{10,80},
          {10,72},{58,72}}, color={255,0,255}));
  connect(cloConVal.y, allConClo.u) annotation (Line(points={{82,80},{90,80},{90,
          -116},{-16,-116},{-16,-130},{-12,-130}}, color={255,0,255}));
  connect(noConWatReq.y, cloConIsoVal.u2) annotation (Line(points={{-38,120},{-30,
          120},{-30,132},{-22,132}}, color={255,0,255}));
  connect(cloConVal.y, swi1.u2)
    annotation (Line(points={{82,80},{100,80},{100,120},{138,120}},
          color={255,0,255}));
  connect(uConWatIsoVal, swi1.u3) annotation (Line(points={{-220,60},{60,60},{60,
          112},{138,112}}, color={0,0,127}));
  connect(uChiWatPumSpe, swi2.u3) annotation (Line(points={{-220,-70},{140,-70},
          {140,-58},{158,-58}}, color={0,0,127}));
  connect(uConWatPumSpe, swi3.u3) annotation (Line(points={{-220,-150},{140,-150},
          {140,-138},{158,-138}}, color={0,0,127}));
  connect(and2.y, booScaRep1.u)
    annotation (Line(points={{62,250},{78,250}}, color={255,0,255}));
  connect(cloChiIsoVal.y, and2.u1)
    annotation (Line(points={{22,280},{30,280},{30,250},{38,250}}, color={255,0,255}));
  connect(and1.y, booScaRep2.u)
    annotation (Line(points={{42,140},{58,140}}, color={255,0,255}));
  connect(cloConIsoVal.y, and1.u1)
    annotation (Line(points={{2,140},{18,140}}, color={255,0,255}));
  connect(chaPro, not4.u)
    annotation (Line(points={{-220,-100},{-82,-100}}, color={255,0,255}));
  connect(not4.y, and1.u2) annotation (Line(points={{-58,-100},{10,-100},{10,132},
          {18,132}}, color={255,0,255}));
  connect(not4.y, and2.u2) annotation (Line(points={{-58,-100},{10,-100},{10,242},
          {38,242}}, color={255,0,255}));
  connect(not4.y, disChi.u2) annotation (Line(points={{-58,-100},{10,-100},{10,-138},
          {18,-138}}, color={255,0,255}));
  connect(not4.y, disChi1.u2) annotation (Line(points={{-58,-100},{10,-100},{10,
          -58},{18,-58}}, color={255,0,255}));
  connect(swi3.y, yConWatPumSpe)
    annotation (Line(points={{182,-130},{220,-130}}, color={0,0,127}));
  connect(swi2.y, yChiWatPumSpe)
    annotation (Line(points={{182,-50},{220,-50}}, color={0,0,127}));
  connect(swi1.y, yConWatIsoVal)
    annotation (Line(points={{162,120},{220,120}}, color={0,0,127}));
  connect(uChi, chiMod.u)
    annotation (Line(points={{-220,280},{-182,280}}, color={255,0,255}));
  connect(chiMod.y, noChi.u)
    annotation (Line(points={{-158,280},{-142,280}}, color={255,0,255}));
  connect(con.y, swi1.u1) annotation (Line(points={{122,170},{130,170},{130,128},
          {138,128}}, color={0,0,127}));
  connect(con1.y, swi2.u1) annotation (Line(points={{42,-20},{100,-20},{100,-42},
          {158,-42}}, color={0,0,127}));
  connect(con2.y, swi3.u1) annotation (Line(points={{122,-90},{140,-90},{140,-122},
          {158,-122}}, color={0,0,127}));
  connect(uWSE, not1.u)
    annotation (Line(points={{-220,-270},{-180,-270},{-180,-230},{-82,-230}},
          color={255,0,255}));
  connect(disChi1.y, disPla1.u1)
    annotation (Line(points={{42,-50},{58,-50}}, color={255,0,255}));
  connect(disChi.y, disPla.u1)
    annotation (Line(points={{42,-130},{58,-130}}, color={255,0,255}));
  connect(disPla.y, booScaRep5.u) annotation (Line(points={{82,-130},{90,-130},
          {90,-170},{98,-170}}, color={255,0,255}));
  connect(not1.y, disPla1.u2) annotation (Line(points={{-58,-230},{50,-230},{50,
          -58},{58,-58}}, color={255,0,255}));
  connect(not1.y, disPla.u2) annotation (Line(points={{-58,-230},{50,-230},{50,
          -138},{58,-138}}, color={255,0,255}));
  connect(con3.y, disPla1.u2) annotation (Line(points={{-58,-180},{50,-180},{50,
          -58},{58,-58}}, color={255,0,255}));
  connect(con3.y, disPla.u2) annotation (Line(points={{-58,-180},{50,-180},{50,
          -138},{58,-138}}, color={255,0,255}));
  connect(chiMod.y, disTow.u1) annotation (Line(points={{-158,280},{-150,280},{-150,
          -250},{78,-250}}, color={255,0,255}));
  connect(disPla.y, notDisPla.u) annotation (Line(points={{82,-130},{130,-130},{
          130,-250},{138,-250}}, color={255,0,255}));
  connect(notDisPla.y, yTowCel)
    annotation (Line(points={{162,-250},{220,-250}}, color={255,0,255}));
  connect(uWSE, disTow.u2) annotation (Line(points={{-220,-270},{-180,-270},{-180,
          -258},{78,-258}}, color={255,0,255}));
  connect(con4.y, disTow.u2) annotation (Line(points={{2,-280},{60,-280},{60,-258},
          {78,-258}}, color={255,0,255}));
  connect(noChi.y, truDel.u)
    annotation (Line(points={{-118,280},{-102,280}}, color={255,0,255}));
  connect(booScaRep5.y, not2.u) annotation (Line(points={{122,-170},{158,-170}},
          color={255,0,255}));
  connect(not2.y, conWatPum.u1) annotation (Line(points={{182,-170},{190,-170},{
          190,-188},{150,-188},{150,-210},{158,-210}}, color={255,0,255}));
  connect(uConWatPum, conWatPum.u2) annotation (Line(points={{-220,-200},{80,-200},
          {80,-218},{158,-218}},  color={255,0,255}));
  connect(conWatPum.y, yConWatPum)
    annotation (Line(points={{182,-210},{220,-210}}, color={255,0,255}));
  connect(disPla1.y, swi2.u2)
    annotation (Line(points={{82,-50},{158,-50}}, color={255,0,255}));
  connect(disPla.y, swi3.u2)
    annotation (Line(points={{82,-130},{158,-130}}, color={255,0,255}));
  connect(disPla1.y, booScaRep3.u) annotation (Line(points={{82,-50},{90,-50},{
          90,0},{98,0}}, color={255,0,255}));
  connect(not3.y, chiWatPum1.u2) annotation (Line(points={{162,0},{170,0},{170,20},
          {150,20},{150,32},{158,32}}, color={255,0,255}));
  connect(booScaRep3.y, not3.u)
    annotation (Line(points={{122,0},{138,0}}, color={255,0,255}));
  connect(chiWatPum1.y, yChiWatPum)
    annotation (Line(points={{182,40},{220,40}}, color={255,0,255}));
  connect(logSwi.y, y1ChiWatIsoVal)
    annotation (Line(points={{162,250},{220,250}}, color={255,0,255}));
  connect(u1ChiWatIsoVal, logSwi.u3) annotation (Line(points={{-220,190},{120,190},
          {120,242},{138,242}}, color={255,0,255}));
  connect(con6.y, logSwi.u1) annotation (Line(points={{102,290},{120,290},{120,258},
          {138,258}}, color={255,0,255}));
  connect(swi4.y, yChiWatIsoVal)
    annotation (Line(points={{182,210},{220,210}}, color={0,0,127}));
  connect(cloChiVal.y, swi4.u2) annotation (Line(points={{62,220},{110,220},{110,
          210},{158,210}}, color={255,0,255}));
  connect(con.y, swi4.u1) annotation (Line(points={{122,170},{130,170},{130,218},
          {158,218}}, color={0,0,127}));
  connect(uChiWatIsoVal, swi4.u3) annotation (Line(points={{-220,170},{40,170},{
          40,202},{158,202}},   color={0,0,127}));
  connect(allChiClo.y, disChi1.u1) annotation (Line(points={{12,-50},{18,-50}},
      color={255,0,255}));
  connect(allConClo.y, disChi.u1) annotation (Line(points={{12,-130},{18,-130}},
      color={255,0,255}));
  connect(mulOr.y, enaChiIsoVal.u1)
    annotation (Line(points={{-158,250},{-82,250}}, color={255,0,255}));
  connect(enaIsoVal.y, enaChiIsoVal.u2) annotation (Line(points={{-118,210},{-100,
          210},{-100,242},{-82,242}}, color={255,0,255}));
  connect(enaChiIsoVal.y, noChiWatReq.u)
    annotation (Line(points={{-58,250},{-42,250}}, color={255,0,255}));
  connect(chiMod.y, enaIsoVal.u) annotation (Line(points={{-158,280},{-150,280},
          {-150,210},{-142,210}}, color={255,0,255}));
  connect(chiWatReqCha.y, enaIsoVal.clr)
    annotation (Line(points={{-158,204},{-142,204}}, color={255,0,255}));
  connect(mulOr.y, chiWatReqCha.u) annotation (Line(points={{-158,250},{-140,250},
          {-140,230},{-190,230},{-190,204},{-182,204}}, color={255,0,255}));
  connect(enaConIsoVal.y, noConWatReq.u)
    annotation (Line(points={{-78,120},{-62,120}}, color={255,0,255}));
  connect(enaIsoVal1.y, enaConIsoVal.u1) annotation (Line(points={{-118,140},{-114,
          140},{-114,120},{-102,120}}, color={255,0,255}));
  connect(mulOr1.y, enaConIsoVal.u2) annotation (Line(points={{-158,100},{-120,100},
          {-120,112},{-102,112}}, color={255,0,255}));
  connect(conWatReqCha.y, enaIsoVal1.clr)
    annotation (Line(points={{-158,134},{-142,134}}, color={255,0,255}));
  connect(mulOr1.y, conWatReqCha.u) annotation (Line(points={{-158,100},{-120,100},
          {-120,120},{-190,120},{-190,134},{-182,134}}, color={255,0,255}));
  connect(chiMod.y, enaIsoVal1.u) annotation (Line(points={{-158,280},{-150,280},
          {-150,140},{-142,140}}, color={255,0,255}));
  connect(uChiWatPum, chiWatPum1.u1) annotation (Line(points={{-220,0},{80,0},{80,
          40},{158,40}}, color={255,0,255}));
  connect(cloConVal.y, logSwi1.u2) annotation (Line(points={{82,80},{100,80},
          {100,80},{138,80}}, color={255,0,255}));
  connect(con5.y, logSwi1.u1) annotation (Line(points={{42,100},{120,100},{120,88},
          {138,88}}, color={255,0,255}));
  connect(u1ConWatIsoVal, logSwi1.u3) annotation (Line(points={{-220,30},{70,30},
          {70,72},{138,72}}, color={255,0,255}));
  connect(logSwi1.y, y1ConWatIsoVal)
    annotation (Line(points={{162,80},{220,80}}, color={255,0,255}));
annotation (defaultComponentName = "disChi",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-160},{100,160}}),
    graphics={
        Rectangle(
          extent={{-100,-160},{100,160}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,200},{100,160}},
          textColor={0,0,255},
          textString="%name")}),
  Diagram(coordinateSystem(preserveAspectRatio=false,extent={{-200,-300},{200,300}})),
  Documentation(info="<html>
<p>
It disables the devices when the chiller plant is disabled in chiller mode.
It is implemented as ASHRAE Guideline 36-2021, section 5.20.2.5 and 5.20.2.7.
</p>
<p>
When the plant is disabled:
</p>
<ul>
<li>
Shut off all enabled chillers, if any.
</li>
<li>
For each enabled chiller, close the chilled water isolation valve after
3 minutes or the chiller is not requesting chilled water flow.
</li>
<li>
For each enabled chiller, close the condenser water isolation valve after
3 minutes or the chiller is not requesting condenser water flow.
</li>
<li>
Disable the operating primary chilled water pumps, condenser water pumps, and
cooling towers.
</li>
</ul>
</html>",
revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Gated isolation valve closing per chiller with <code>noChi</code> and <code>not4</code>,
delayed pump and cooling tower shutdown until isolation valves close, and kept
<code>yTowCel</code> true during staging from stage zero.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
July 20, 2022, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end DisableChillers;
