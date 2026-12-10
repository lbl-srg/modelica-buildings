within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences;
block CHWIsoVal "Sequence of enable or disable chilled water isolation valve"

  parameter Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator valTyp=
    Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chiller CHW isolation valve type";
  parameter Boolean have_twoPosEndSwi=false
    "True for chiller CHW isolation valves with end switch status feedback"
    annotation (Dialog(enable=valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition));

  parameter Integer nChi=2
    "Total number of chiller, which is also the total number of chilled water isolation valve";
  parameter Real chaChiWatIsoTim(
    start=120,
    unit="s")=0
    "Time to slowly change isolation valve, should be determined in the field";
  parameter Boolean is_inUpEnd=false
    "True: it is used in the up ending process"
    annotation (Dialog(tab="Advanced"));

  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput nexChaChi
    "Index of next chiller that should change status"
    annotation (Placement(transformation(extent={{-260,238},{-220,278}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChi[nChi]
    "Chiller status: true=ON"
    annotation (Placement(transformation(extent={{-260,130},{-220,170}}),
      iconTransformation(extent={{-140,30},{-100,70}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1ChiWatIsoValOpe[nChi] if
    have_twoPosEndSwi and valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition
    "Chiller chilled water isolation valve open end switch. True: the valve is fully open"
    annotation (Placement(transformation(extent={{-260,90},{-220,130}}),
        iconTransformation(extent={{-140,0},{-100,40}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1ChiWatIsoValClo[nChi] if
    have_twoPosEndSwi and valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition
    "Chiller chilled water isolation valve close end switch. True: the valve is fully closed"
    annotation (Placement(transformation(extent={{-260,30},{-220,70}}),
        iconTransformation(extent={{-140,-30},{-100,10}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uUpsDevSta
    "Status of resetting status of device before enabling or disabling isolation valve"
    annotation (Placement(transformation(extent={{-260,-260},{-220,-220}}),
      iconTransformation(extent={{-140,-70},{-100,-30}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uStaPro
    "Indicate if there is a stage up or stage down command"
    annotation (Placement(transformation(extent={{-260,-320},{-220,-280}}),
        iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput y1ChiWatIsoVal[nChi]
    "Chiller chilled water isolation valve command"
    annotation (Placement(transformation(extent={{220,170},{260,210}}),
      iconTransformation(extent={{100,-80},{140,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiWatIsoVal[nChi](
    final min=fill(0, nChi),
    final max=fill(1, nChi),
    unit=fill("1", nChi)) if valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chiller chilled water isolation valve position setpoint"
    annotation (Placement(transformation(extent={{220,-120},{260,-80}}),
        iconTransformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yChaChiWatIsoVal
    "Status of chilled water isolation valve control: true=completed change of the isolation valve position"
    annotation (Placement(transformation(extent={{220,-220},{260,-180}}),
      iconTransformation(extent={{100,40},{140,80}})));

protected
  final parameter Integer chiInd[nChi]={i for i in 1:nChi}
    "Chiller index, {1,2,...,n}";
  final parameter Boolean use_endSwi=
    have_twoPosEndSwi and valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition
    "True if two-position valve end switches are active";
  final parameter Boolean use_ram=
    chaChiWatIsoTim > 100*Buildings.Controls.OBC.CDL.Constants.eps
    "True if valve position ramps over a positive duration";
  Buildings.Controls.OBC.CDL.Logical.Timer tim(
    final t=chaChiWatIsoTim)
    "Count the time after changing up-stream device status"
    annotation (Placement(transformation(extent={{0,-250},{20,-230}})));
  Buildings.Controls.OBC.CDL.Logical.Edge edg
    "Rising edge, output true at the moment when input turns from false to true"
    annotation (Placement(transformation(extent={{-180,-250},{-160,-230}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat
    "Logical latch, maintain ON signal until condition changes"
    annotation (Placement(transformation(extent={{-80,-250},{-60,-230}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler triSam
    if use_endSwi
    "Record the old chiller chilled water isolation valve status"
    annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
  Buildings.Controls.OBC.CDL.Logical.And and2
    "Check if it is time to change isolation valve position"
    annotation (Placement(transformation(extent={{-140,-250},{-120,-230}})));
  Buildings.Controls.OBC.CDL.Logical.Not not1 "Logical not"
    annotation (Placement(transformation(extent={{-140,-310},{-120,-290}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEqu[nChi]
    "Check next enabling isolation valve"
    annotation (Placement(transformation(extent={{-80,240},{-60,260}})));
  Buildings.Controls.OBC.CDL.Routing.IntegerScalarReplicator intRep(
    final nout=nChi)
    "Replicate integer input"
    annotation (Placement(transformation(extent={{-120,240},{-100,260}})));
  Buildings.Controls.OBC.CDL.Logical.And and5 if use_endSwi
    "Check if the isolation valve has been fully open"
    annotation (Placement(transformation(extent={{180,-210},{200,-190}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conInt[nChi](
    final k=chiInd) "Chiller index array"
    annotation (Placement(transformation(extent={{-120,270},{-100,290}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat1
    "Logical latch, maintain ON signal until condition changes"
    annotation (Placement(transformation(extent={{0,-210},{20,-190}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat2 if not use_endSwi
    "Logical latch, maintain ON signal until condition changes"
    annotation (Placement(transformation(extent={{140,-270},{160,-250}})));
  Buildings.Controls.OBC.CDL.Logical.TrueDelay truDel(
    final delayTime=5) "Delay the true input"
    annotation (Placement(transformation(extent={{-80,-310},{-60,-290}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal cloVal[nChi] if use_endSwi
    "1: valve is fully closed"
    annotation (Placement(transformation(extent={{-200,40},{-180,60}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal opeVal[nChi] if use_endSwi
    "1: valve is fully open"
    annotation (Placement(transformation(extent={{-200,100},{-180,120}})));
  Buildings.Controls.OBC.CDL.Discrete.TriggeredSampler triSam1
    if use_endSwi
    "Record the old chiller chilled water isolation valve status"
    annotation (Placement(transformation(extent={{-80,100},{-60,120}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal booToRea1[nChi]
    "Convert boolean input to real output"
    annotation (Placement(transformation(extent={{-160,200},{-140,220}})));
  Buildings.Controls.OBC.CDL.Reals.MultiSum mulSum(nin=nChi) if use_endSwi
    "Total number of full open valves"
    annotation (Placement(transformation(extent={{-160,100},{-140,120}})));
  Buildings.Controls.OBC.CDL.Reals.MultiSum mulSum1(nin=nChi) if use_endSwi
    "Total number of full closed valves"
    annotation (Placement(transformation(extent={{-160,40},{-140,60}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub1[2] if use_endSwi
    "Output the difference"
    annotation (Placement(transformation(extent={{0,70},{20,90}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greThr1[2](final t=fill(0.5, 2))
    if use_endSwi "Check if the isolation valve position has changed"
    annotation (Placement(transformation(extent={{80,70},{100,90}})));
  Buildings.Controls.OBC.CDL.Reals.Abs abs2[2] if use_endSwi "Output the absolute"
    annotation (Placement(transformation(extent={{40,70},{60,90}})));
  Buildings.Controls.OBC.CDL.Integers.Switch intSwi
    "Next enabled or disabled chiller"
    annotation (Placement(transformation(extent={{-160,240},{-140,260}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant zer(final k=0) "Constant zero"
    annotation (Placement(transformation(extent={{-200,220},{-180,240}})));
  Buildings.Controls.OBC.CDL.Logical.Switch isoValCha if use_endSwi
    "Check if isolation valve change is completed"
    annotation (Placement(transformation(extent={{140,70},{160,90}})));
  Buildings.Controls.OBC.CDL.Logical.Switch isoValCha1[nChi] "Isolation valve command"
    annotation (Placement(transformation(extent={{180,180},{200,200}})));
  Buildings.Controls.OBC.CDL.Reals.Line lin
    "Slowly changing the valve position"
    annotation (Placement(transformation(extent={{80,-50},{100,-30}})));
  Buildings.Controls.OBC.CDL.Routing.RealScalarReplicator reaScaRep(
    final nout=nChi)
    "Duplicate position setpoint"
    annotation (Placement(transformation(extent={{120,-50},{140,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con(
    final k=0) "Zero constant"
    annotation (Placement(transformation(extent={{20,-20},{40,0}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con1(
    final k=max(chaChiWatIsoTim, 100*Buildings.Controls.OBC.CDL.Constants.eps))
    "Isolation valve position changing time"
    annotation (Placement(transformation(extent={{20,-80},{40,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Switch iniPos
    "Initial position of the being changed valve"
    annotation (Placement(transformation(extent={{-80,-30},{-60,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant opePos(final k=1)
    "Open valve"
    annotation (Placement(transformation(extent={{-200,-10},{-180,10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant cloPos(final k=0)
    "Closed valve"
    annotation (Placement(transformation(extent={{-200,-60},{-180,-40}})));
  Buildings.Controls.OBC.CDL.Reals.Switch endPos
    "Ending position of the being changed valve"
    annotation (Placement(transformation(extent={{-80,-80},{-60,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swi1[nChi]
    "Chilled water isolation valve position setpoint"
    annotation (Placement(transformation(extent={{180,-110},{200,-90}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assMes(
    final message="It cannot have end switches feedback when it is the modulating valve.")
    "Generate warning"
    annotation (Placement(transformation(extent={{-160,290},{-140,310}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con2(
    final k=not (have_twoPosEndSwi and
                 valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating))
    "Not have ends switches feedback when it is the modulating valve"
    annotation (Placement(transformation(extent={{-200,290},{-180,310}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat5
    "Hold valve disabling status"
    annotation (Placement(transformation(extent={{180,110},{200,130}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant useRam(final k=use_ram)
    "True if ramp duration is positive"
    annotation (Placement(transformation(extent={{60,-90},{80,-70}})));
  Buildings.Controls.OBC.CDL.Reals.Switch posSet
    "Select ramped or step valve position"
    annotation (Placement(transformation(extent={{102,-50},{116,-30}})));
  Buildings.Controls.OBC.CDL.Logical.Not notLat
    "True before isolation valve change is triggered"
    annotation (Placement(transformation(extent={{-54,-220},{-38,-204}})));
  Buildings.Controls.OBC.CDL.Logical.Or notLatOrTri
    "True prior to and at isolation valve trigger instant"
    annotation (Placement(transformation(extent={{-32,-220},{-16,-204}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator notLatRep(
    final nout=nChi)
    "Replicate pre-trigger gate"
    annotation (Placement(transformation(extent={{-12,-220},{4,-204}})));
  Buildings.Controls.OBC.CDL.Logical.And befTri[nChi]
    "Chiller status prior to trigger"
    annotation (Placement(transformation(extent={{-120,140},{-104,156}})));
  Buildings.Controls.OBC.CDL.Logical.FallingEdge falEdgChi[nChi]
    "Detect chiller shutoff transition"
    annotation (Placement(transformation(extent={{-180,140},{-164,156}})));
  Buildings.Controls.OBC.CDL.Logical.And falBefTri[nChi]
    "Chiller shutoff prior to or at trigger"
    annotation (Placement(transformation(extent={{-148,140},{-132,156}})));
  Buildings.Controls.OBC.CDL.Logical.Or chiWasOn[nChi]
    "True if chiller was operating prior to valve trigger"
    annotation (Placement(transformation(extent={{-96,140},{-80,156}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator staProRep(
    final nout=nChi)
    "Replicate staging status"
    annotation (Placement(transformation(extent={{-74,140},{-58,156}})));
  Buildings.Controls.OBC.CDL.Logical.And setPreVal[nChi]
    "Latch input for pre-trigger valve status"
    annotation (Placement(transformation(extent={{-52,140},{-36,156}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator clrPreVal(
    final nout=nChi)
    "Clear pre-trigger valve status when not staging"
    annotation (Placement(transformation(extent={{-52,118},{-36,134}})));
  Buildings.Controls.OBC.CDL.Logical.Latch preValOpe[nChi]
    "Hold pre-trigger open status of each isolation valve"
    annotation (Placement(transformation(extent={{-28,140},{-12,156}})));
  Buildings.Controls.OBC.CDL.Logical.Not notPreVal[nChi]
    "Post-trigger command for target valve"
    annotation (Placement(transformation(extent={{0,170},{16,186}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal preValRea[nChi]
    "Real pre-trigger valve position"
    annotation (Placement(transformation(extent={{0,-140},{16,-124}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator latRep(
    final nout=nChi)
    "Replicate valve trigger latch"
    annotation (Placement(transformation(extent={{28,170},{44,186}})));
  Buildings.Controls.OBC.CDL.Logical.Switch tarCmd[nChi]
    "Command for target isolation valve during staging"
    annotation (Placement(transformation(extent={{80,180},{96,196}})));
  Buildings.Controls.OBC.CDL.Reals.Switch tarPos[nChi]
    "Position for target isolation valve during staging"
    annotation (Placement(transformation(extent={{140,-140},{156,-124}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant oneIdx(final k=1)
    "Minimum chiller index"
    annotation (Placement(transformation(extent={{-80,200},{-64,216}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant maxIdx(final k=nChi)
    "Maximum chiller index"
    annotation (Placement(transformation(extent={{-80,180},{-64,196}})));
  Buildings.Controls.OBC.CDL.Integers.Max idxLow
    "Lower-bound target chiller index"
    annotation (Placement(transformation(extent={{-56,200},{-40,216}})));
  Buildings.Controls.OBC.CDL.Integers.Min idxCla
    "Clamped target chiller index"
    annotation (Placement(transformation(extent={{-32,200},{-16,216}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanExtractor wasOpeExt(final nin=nChi)
    "Extract pre-trigger open status of target valve"
    annotation (Placement(transformation(extent={{16,110},{32,126}})));
  Buildings.Controls.OBC.CDL.Logical.And andWasOpe
    "True when triggered to close an open target valve"
    annotation (Placement(transformation(extent={{80,110},{96,126}})));

equation
  connect(uUpsDevSta, edg.u)
    annotation (Line(points={{-240,-240},{-182,-240}}, color={255,0,255}));
  connect(uStaPro, and2.u2)
    annotation (Line(points={{-240,-300},{-150,-300},{-150,-248},{-142,-248}},
      color={255,0,255}));
  connect(edg.y, and2.u1)
    annotation (Line(points={{-158,-240},{-142,-240}}, color={255,0,255}));
  connect(and2.y, lat.u)
    annotation (Line(points={{-118,-240},{-82,-240}},
      color={255,0,255}));
  connect(uStaPro, not1.u) annotation (Line(points={{-240,-300},{-142,-300}},
      color={255,0,255}));
  connect(intRep.y, intEqu.u1)
    annotation (Line(points={{-98,250},{-82,250}},  color={255,127,0}));
  connect(lat.y, tim.u)
    annotation (Line(points={{-58,-240},{-2,-240}}, color={255,0,255}));
  connect(conInt.y, intEqu.u2)
    annotation (Line(points={{-98,280},{-90,280},{-90,242},{-82,242}},
      color={255,127,0}));
  connect(lat1.y, and5.u2)
    annotation (Line(points={{22,-200},{80,-200},{80,-208},{178,-208}},
      color={255,0,255}));
  connect(uUpsDevSta, lat1.u) annotation (Line(points={{-240,-240},{-200,-240},{
          -200,-200},{-2,-200}},color={255,0,255}));
  connect(not1.y, truDel.u) annotation (Line(points={{-118,-300},{-82,-300}},
         color={255,0,255}));
  connect(tim.passed, lat2.u) annotation (Line(points={{22,-248},{120,-248},{
          120,-260},{138,-260}}, color={255,0,255}));
  connect(u1ChiWatIsoValOpe, opeVal.u)
    annotation (Line(points={{-240,110},{-202,110}}, color={255,0,255}));
  connect(u1ChiWatIsoValClo, cloVal.u)
    annotation (Line(points={{-240,50},{-202,50}}, color={255,0,255}));
  connect(uChi, booToRea1.u)
    annotation (Line(points={{-240,150},{-200,150},{-200,210},{-162,210}},
          color={255,0,255}));
  connect(opeVal.y, mulSum.u)
    annotation (Line(points={{-178,110},{-162,110}}, color={0,0,127}));
  connect(cloVal.y, mulSum1.u)
    annotation (Line(points={{-178,50},{-162,50}}, color={0,0,127}));
  connect(mulSum.y, triSam1.u)
    annotation (Line(points={{-138,110},{-82,110}}, color={0,0,127}));
  connect(mulSum1.y, triSam.u)
    annotation (Line(points={{-138,50},{-82,50}},  color={0,0,127}));
  connect(and2.y, triSam.trigger) annotation (Line(points={{-118,-240},{-100,-240},
          {-100,30},{-70,30},{-70,38}},   color={255,0,255}));
  connect(and2.y, triSam1.trigger) annotation (Line(points={{-118,-240},{-100,-240},
          {-100,90},{-70,90},{-70,98}},color={255,0,255}));
  connect(triSam1.y, sub1[1].u1) annotation (Line(points={{-58,110},{-50,110},{-50,
          86},{-2,86}}, color={0,0,127}));
  connect(triSam.y, sub1[2].u1) annotation (Line(points={{-58,50},{-50,50},{-50,
          86},{-2,86}}, color={0,0,127}));
  connect(mulSum.y, sub1[1].u2) annotation (Line(points={{-138,110},{-110,110},{
          -110,74},{-2,74}},  color={0,0,127}));
  connect(mulSum1.y, sub1[2].u2) annotation (Line(points={{-138,50},{-110,50},{-110,
          74},{-2,74}},  color={0,0,127}));
  connect(sub1.y, abs2.u)
    annotation (Line(points={{22,80},{38,80}}, color={0,0,127}));
  connect(abs2.y, greThr1.u)
    annotation (Line(points={{62,80},{78,80}}, color={0,0,127}));
  connect(lat2.y,yChaChiWatIsoVal)  annotation (Line(points={{162,-260},{210,
          -260},{210,-200},{240,-200}}, color={255,0,255}));
  connect(and5.y,yChaChiWatIsoVal)  annotation (Line(points={{202,-200},{240,-200}},
          color={255,0,255}));
  connect(intSwi.y, intRep.u)
    annotation (Line(points={{-138,250},{-122,250}}, color={255,127,0}));
  connect(zer.y, intSwi.u3) annotation (Line(points={{-178,230},{-170,230},{-170,
          242},{-162,242}}, color={255,127,0}));
  connect(nexChaChi, intSwi.u1)
    annotation (Line(points={{-240,258},{-162,258}}, color={255,127,0}));
  connect(uStaPro, intSwi.u2) annotation (Line(points={{-240,-300},{-210,-300},
          {-210,250},{-162,250}}, color={255,0,255}));
  connect(isoValCha.y, and5.u1) annotation (Line(points={{162,80},{166,80},{166,
          -200},{178,-200}}, color={255,0,255}));
  connect(isoValCha1.y, y1ChiWatIsoVal)
    annotation (Line(points={{202,190},{240,190}}, color={255,0,255}));
  connect(tarCmd.y, isoValCha1.u1)
    annotation (Line(points={{98,188},{178,188},{178,198}}, color={255,0,255}));
  connect(intEqu.y, isoValCha1.u2)
    annotation (Line(points={{-58,250},{140,250},{140,190},{178,190}},
      color={255,0,255}));
  connect(uChi, isoValCha1.u3)
    annotation (Line(points={{-240,150},{-200,150},{-200,182},{178,182}},
      color={255,0,255}));
  connect(lin.y, posSet.u1)
    annotation (Line(points={{101,-40},{101,-32}}, color={0,0,127}));
  connect(useRam.y, posSet.u2)
    annotation (Line(points={{82,-80},{96,-80},{96,-40},{101,-40}},
      color={255,0,255}));
  connect(endPos.y, posSet.u3)
    annotation (Line(points={{-58,-70},{92,-70},{92,-48},{101,-48}},
      color={0,0,127}));
  connect(posSet.y, reaScaRep.u)
    annotation (Line(points={{117,-40},{118,-40}}, color={0,0,127}));
  connect(con.y, lin.x1) annotation (Line(points={{42,-10},{60,-10},{60,-32},{78,
          -32}}, color={0,0,127}));
  connect(con1.y, lin.x2) annotation (Line(points={{42,-70},{60,-70},{60,-44},{78,
          -44}}, color={0,0,127}));
  connect(tim.y, lin.u) annotation (Line(points={{22,-240},{50,-240},{50,-40},{78,
          -40}}, color={0,0,127}));
  connect(opePos.y, iniPos.u1) annotation (Line(points={{-178,0},{-160,0},{-160,
          -12},{-82,-12}}, color={0,0,127}));
  connect(cloPos.y, iniPos.u3) annotation (Line(points={{-178,-50},{-148,-50},{-148,
          -28},{-82,-28}}, color={0,0,127}));
  connect(iniPos.y, lin.f1) annotation (Line(points={{-58,-20},{0,-20},{0,-36},{
          78,-36}}, color={0,0,127}));
  connect(cloPos.y, endPos.u1) annotation (Line(points={{-178,-50},{-148,-50},{-148,
          -62},{-82,-62}}, color={0,0,127}));
  connect(opePos.y, endPos.u3) annotation (Line(points={{-178,0},{-160,0},{-160,
          -78},{-82,-78}}, color={0,0,127}));
  connect(endPos.y, lin.f2) annotation (Line(points={{-58,-70},{0,-70},{0,-48},{
          78,-48}}, color={0,0,127}));
  connect(reaScaRep.y, tarPos.u1)
    annotation (Line(points={{142,-40},{138,-40},{138,-126}}, color={0,0,127}));
  connect(latRep.y, tarPos.u2)
    annotation (Line(points={{46,178},{134,178},{134,-132},{138,-132}},
      color={255,0,255}));
  connect(preValRea.y, tarPos.u3)
    annotation (Line(points={{18,-132},{138,-132},{138,-138}}, color={0,0,127}));
  connect(tarPos.y, swi1.u1)
    annotation (Line(points={{158,-132},{170,-132},{170,-92},{178,-92}},
      color={0,0,127}));
  connect(intEqu.y, swi1.u2)
    annotation (Line(points={{-58,250},{164,250},{164,-100},{178,-100}},
      color={255,0,255}));
  connect(booToRea1.y, swi1.u3)
    annotation (Line(points={{-138,210},{-120,210},{-120,-108},{178,-108}},
      color={0,0,127}));
  connect(swi1.y, yChiWatIsoVal)
    annotation (Line(points={{202,-100},{240,-100}}, color={0,0,127}));
  connect(con2.y, assMes.u)
    annotation (Line(points={{-178,300},{-162,300}}, color={255,0,255}));
  connect(truDel.y, lat2.clr) annotation (Line(points={{-58,-300},{120,-300},{
          120,-266},{138,-266}}, color={255,0,255}));
  connect(truDel.y, lat1.clr) annotation (Line(points={{-58,-300},{-20,-300},{-20,
          -206},{-2,-206}},     color={255,0,255}));
  connect(lat.y, notLat.u)
    annotation (Line(points={{-58,-240},{-56,-240},{-56,-212}},
      color={255,0,255}));
  connect(notLat.y, notLatOrTri.u1)
    annotation (Line(points={{-36,-212},{-34,-212}}, color={255,0,255}));
  connect(and2.y, notLatOrTri.u2)
    annotation (Line(points={{-118,-240},{-34,-240},{-34,-218}},
      color={255,0,255}));
  connect(notLatOrTri.y, notLatRep.u)
    annotation (Line(points={{-14,-212},{-12,-212}}, color={255,0,255}));
  connect(notLatRep.y, befTri.u1)
    annotation (Line(points={{6,-212},{6,148},{-122,148}}, color={255,0,255}));
  connect(uChi, befTri.u2)
    annotation (Line(points={{-240,150},{-122,150},{-122,142}},
      color={255,0,255}));
  connect(uChi, falEdgChi.u)
    annotation (Line(points={{-240,150},{-182,150}}, color={255,0,255}));
  connect(notLatRep.y, falBefTri.u1)
    annotation (Line(points={{6,-212},{6,154},{-150,154}}, color={255,0,255}));
  connect(falEdgChi.y, falBefTri.u2)
    annotation (Line(points={{-162,148},{-150,148},{-150,142}},
      color={255,0,255}));
  connect(befTri.y, chiWasOn.u1)
    annotation (Line(points={{-102,148},{-98,148}}, color={255,0,255}));
  connect(falBefTri.y, chiWasOn.u2)
    annotation (Line(points={{-130,148},{-98,148},{-98,142}},
      color={255,0,255}));
  connect(uStaPro, staProRep.u)
    annotation (Line(points={{-240,-300},{-76,-300},{-76,148}},
      color={255,0,255}));
  connect(staProRep.y, setPreVal.u1)
    annotation (Line(points={{-56,148},{-54,148}}, color={255,0,255}));
  connect(chiWasOn.y, setPreVal.u2)
    annotation (Line(points={{-78,148},{-54,148},{-54,142}},
      color={255,0,255}));
  connect(not1.y, clrPreVal.u)
    annotation (Line(points={{-118,-300},{-54,-300},{-54,126}},
      color={255,0,255}));
  connect(setPreVal.y, preValOpe.u)
    annotation (Line(points={{-34,148},{-30,148}}, color={255,0,255}));
  connect(clrPreVal.y, preValOpe.clr)
    annotation (Line(points={{-34,126},{-30,126},{-30,143}},
      color={255,0,255}));
  connect(preValOpe.y, notPreVal.u)
    annotation (Line(points={{-10,148},{-2,148},{-2,178}}, color={255,0,255}));
  connect(preValOpe.y, preValRea.u)
    annotation (Line(points={{-10,148},{-2,148},{-2,-132}}, color={255,0,255}));
  connect(lat.y, latRep.u)
    annotation (Line(points={{-58,-240},{26,-240},{26,178}}, color={255,0,255}));
  connect(notPreVal.y, tarCmd.u1)
    annotation (Line(points={{18,178},{78,178},{78,194}}, color={255,0,255}));
  connect(latRep.y, tarCmd.u2)
    annotation (Line(points={{46,178},{78,178},{78,188}}, color={255,0,255}));
  connect(preValOpe.y, tarCmd.u3)
    annotation (Line(points={{-10,148},{78,148},{78,182}}, color={255,0,255}));
  connect(nexChaChi, idxLow.u1)
    annotation (Line(points={{-240,258},{-58,258},{-58,212}},
      color={255,127,0}));
  connect(oneIdx.y, idxLow.u2)
    annotation (Line(points={{-62,208},{-58,208},{-58,204}},
      color={255,127,0}));
  connect(idxLow.y, idxCla.u1)
    annotation (Line(points={{-38,208},{-34,208},{-34,212}},
      color={255,127,0}));
  connect(maxIdx.y, idxCla.u2)
    annotation (Line(points={{-62,188},{-34,188},{-34,204}},
      color={255,127,0}));
  connect(idxCla.y, wasOpeExt.index)
    annotation (Line(points={{-14,208},{24,208},{24,108}}, color={255,127,0}));
  connect(preValOpe.y, wasOpeExt.u)
    annotation (Line(points={{-10,148},{14,148},{14,118}}, color={255,0,255}));
  connect(lat.y, andWasOpe.u1)
    annotation (Line(points={{-58,-240},{78,-240},{78,124}}, color={255,0,255}));
  connect(wasOpeExt.y, andWasOpe.u2)
    annotation (Line(points={{34,118},{78,118},{78,112}}, color={255,0,255}));
  connect(andWasOpe.y, lat5.u)
    annotation (Line(points={{98,118},{178,118}}, color={255,0,255}));
  connect(lat5.y, iniPos.u2) annotation (Line(points={{202,120},{210,120},{210,20},
          {-90,20},{-90,-20},{-82,-20}}, color={255,0,255}));
  connect(lat5.y, endPos.u2) annotation (Line(points={{202,120},{210,120},{210,20},
          {-90,20},{-90,-70},{-82,-70}}, color={255,0,255}));
  connect(greThr1[2].y, isoValCha.u1) annotation (Line(points={{102,80},{120,80},
          {120,88},{138,88}}, color={255,0,255}));
  connect(greThr1[1].y, isoValCha.u3) annotation (Line(points={{102,80},{120,80},
          {120,72},{138,72}}, color={255,0,255}));
  connect(lat5.y, isoValCha.u2) annotation (Line(points={{202,120},{210,120},{210,
          100},{130,100},{130,80},{138,80}}, color={255,0,255}));
  connect(truDel.y, lat5.clr) annotation (Line(points={{-58,-300},{172,-300},{
          172,114},{178,114}}, color={255,0,255}));
  connect(not1.y, lat.clr) annotation (Line(points={{-118,-300},{-100,-300},{
          -100,-246},{-82,-246}}, color={255,0,255}));
annotation (
  defaultComponentName="enaChiIsoVal",
  Diagram(coordinateSystem(preserveAspectRatio=false,
          extent={{-220,-320},{220,320}})),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}}),
         graphics={
        Rectangle(
        extent={{-100,-100},{100,100}},
        lineColor={0,0,127},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
        Text(extent={{-120,146},{100,108}},
          textColor={0,0,255},
          textString="%name"),
        Text(
          extent={{-100,-74},{-64,-86}},
          textColor={255,0,255},
          textString="uStaPro"),
        Text(
          extent={{-98,-42},{-50,-56}},
          textColor={255,0,255},
          textString="uUpsDevSta"),
        Text(
          extent={{-100,86},{-52,74}},
          textColor={255,127,0},
          textString="nexChaChi"),
        Text(
          extent={{-98,58},{-76,46}},
          textColor={255,0,255},
          textString="uChi"),
        Text(
          extent={{32,70},{96,54}},
          textColor={255,0,255},
          textString="yChaChiWatIsoVal"),
        Polygon(
          points={{-60,40},{-60,-40},{0,0},{-60,40}},
          lineColor={200,200,200},
          fillColor={207,207,207},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{60,40},{60,-40},{0,0},{60,40}},
          lineColor={200,200,200},
          fillColor={207,207,207},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{44,-54},{98,-66}},
          textColor={255,0,255},
          textString="y1ChiWatIsoVal"),
        Text(
          extent={{-98,28},{-48,14}},
          textColor={255,0,255},
          textString="u1ChiWatIsoValOpe",
          visible=have_twoPosEndSwi and valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition),
        Text(
          extent={{-98,-4},{-52,-18}},
          textColor={255,0,255},
          visible=have_twoPosEndSwi and valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition,
          textString="u1ChiWatIsoValClo"),
        Text(
          extent={{44,8},{98,-4}},
          textColor={0,0,127},
          textString="yChiWatIsoVal",
          visible=valTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating)}),
 Documentation(info="<html>
<p>
Block updates chiller chilled water isolation valve enabling-disabling status when 
there is stage change command (<code>uStaPro=true</code>). It will also generate 
status to indicate if the valve reset process has finished.
This development is based on ASHRAE Guideline 36-2021, 
section 5.20.4.16, item e, and section 5.20.4.17, item c, which specifies when 
and how the isolation valve should be controlled when it is in the stage changing process.
</p>
<ul>
<li>
When there is the stage up command (<code>uStaPro=true</code>) and next chiller 
head pressure control has been enabled (<code>uUpsDevSta=true</code>),
the chilled water isolation valve of the next enabling chiller indicated 
by <code>nexChaChi</code> will be enabled. 
</li>
<li>
When there is the stage down command (<code>uStaPro=true</code>) and the disabling chiller 
(<code>nexChaChi</code>) has been shut off (<code>uUpsDevSta=true</code>),
the chiller's isolation valve will be disabled. 
</li>
</ul>
<p>
The valve should open or close slowly. 
The valve time <code>chaChiWatIsoTim</code> should be determined in the field. 
</p>
<p>
This sequence will generate array <code>y1ChiWatIsoVal</code>, which indicates 
chilled water isolation valve position command. <code>yChaChiWatIsoVal</code> 
will be true when all the enabled valves are fully open and all the disabled valves
are fully closed. 
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Guarded <code>lin</code> against zero <code>chaChiWatIsoTim</code>, aligned conditional end-switch components with <code>valTyp</code>, and held the target isolation valve at its pre-trigger state until <code>uUpsDevSta</code> becomes true.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
February 4, 2020, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end CHWIsoVal;
