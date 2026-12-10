within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes;
block Up "Sequence for control devices when there is stage-up command"

  parameter Integer nChi=2 "Total number of chillers in the plant";
  parameter Integer nConWatPum=2 "Total number of condenser water pumps";
  parameter Integer nPlaSta=6
    "Total number of plant stages, including stage zero and the stages with a WSE, if applicable";
  parameter Integer nChiSta=3
    "Total number of chiller stages, including stage zero but not the stages with a WSE, if applicable";
  parameter Boolean have_airCoo=false
    "True: the plant has air cooled chiller";
  parameter Boolean have_WSE=true
    "True: have waterside economizer"
    annotation (Dialog(enable=not have_airCoo));
  parameter Boolean have_ponChi=false
    "True: have pony chiller";
  parameter Boolean have_parChi=true
    "True: the plant has parallel chillers";
  parameter Boolean have_heaConWatPum=true
    "True: headered condenser water pumps"
    annotation (Dialog(enable=not have_airCoo));
  parameter Boolean have_fixSpeConWatPum=true
    "True: fixed speed condenser water pump"
    annotation (Dialog(enable=not have_airCoo));
  parameter Boolean need_reduceChillerDemand=false
    "True: need limit chiller demand when chiller staging";
  parameter Real delStaCha(unit="s")=900
    "Hold period for each stage change";
  parameter Real chiDemRedFac=0.75
    "Demand reducing factor of current operating chillers"
    annotation (Dialog(group="Limit chiller demand", enable=need_reduceChillerDemand));
  parameter Real holChiDemTim(
    unit="s",
    displayUnit="s")=300
    "Maximum time to wait for the actual demand less than percentage of current load"
    annotation (Dialog(group="Limit chiller demand", enable=need_reduceChillerDemand));
  parameter Real byPasSetTim(
    unit="s",
    displayUnit="s")=300
    "Time to reset minimum bypass flow"
    annotation (Dialog(group="Reset CHW minimum flow setpoint"));
  parameter Real minFloSet[nChi](
    unit=fill("m3/s", nChi),
    each displayUnit="m3/s")={0.0089,0.0089}
      "Minimum chilled water flow through each chiller"
    annotation (Dialog(group="Reset CHW minimum flow setpoint"));
  parameter Real maxFloSet[nChi](
    unit=fill("m3/s", nChi),
    each displayUnit="m3/s")={0.025,0.025}
    "Maximum chilled water flow through each chiller"
    annotation (Dialog(group="Reset CHW minimum flow setpoint"));
  parameter Real aftByPasSetTim(
    unit="s",
    displayUnit="s")=60
    "Time to allow loop to stabilize after resetting minimum chilled water flow setpoint"
    annotation (Dialog(group="Reset bypass"));
  parameter Real staVec[nPlaSta]={0,0.5,1,1.5,2,2.5}
    "Plant stage vector, element value like x.5 means chiller stage x plus WSE"
    annotation (Dialog(group="Enable condenser water pump"));
  parameter Real desConWatPumSpe[nPlaSta]={0,0.5,0.75,0.6,0.75,0.9}
    "Design condenser water pump speed setpoints, according to current chiller stage and WSE status"
    annotation (Dialog(group="Enable condenser water pump", enable=(not have_airCoo) and (not have_fixSpeConWatPum)));
  parameter Integer desConWatPumNum[nPlaSta]={0,1,1,2,2,2}
    "Design number of condenser water pumps that should be enabled, according to current chiller stage and WSE status"
    annotation (Dialog(group="Enable condenser water pump", enable=not have_airCoo));
  parameter Integer desChiNum[nChiSta]={0,1,2}
    "Design number of chiller that should be enabled, according to current chiller stage"
    annotation (Dialog(group="Enable condenser water pump", enable=have_fixSpeConWatPum));
  parameter Real thrTimEnb(
    unit="s",
    displayUnit="s")=10
    "Threshold time to enable head pressure control after condenser water pump being reset"
    annotation (Dialog(group="Enable head pressure control"));
  parameter Real waiTim(
    unit="s",
    displayUnit="s")=30
    "Waiting time after enabling next head pressure control"
    annotation (Dialog(group="Enable head pressure control"));
  parameter Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator chiIsoValTyp=
    Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chiller CHW isolation valve type"
    annotation (Dialog(group="Enable CHW isolation valve"));
  parameter Boolean have_twoPosEndSwiChiVal=false
    "True for chiller CHW isolation valves with end switch status feedback"
    annotation (Dialog(group="Enable CHW isolation valve",
                       enable=chiIsoValTyp==Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition));
  parameter Real chaChiWatIsoTim(
    start=120,
    unit="s",
    displayUnit="s")=300
    "Time to slowly change isolation valve, should be determined in the field"
    annotation (Dialog(group="Enable CHW isolation valve"));
  parameter Real proOnTim(
    unit="s",
    displayUnit="s")=300
    "Threshold time to check after newly enabled chiller being operated"
    annotation (Dialog(group="Enable next chiller",enable=have_ponChi));
  parameter Real relFloThr=0.95
    "Relative flow rate to check if the flow has achieved setpoint"
    annotation (Dialog(tab="Advanced", group="Reset bypass"));

  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uStaSet
    "Chiller stage setpoint index"
    annotation (Placement(transformation(extent={{-280,180},{-240,220}}),
      iconTransformation(extent={{-140,170},{-100,210}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiSet[nChi]
    "Vector of chillers status setpoint"
    annotation (Placement(transformation(extent={{-280,150},{-240,190}}),
      iconTransformation(extent={{-140,140},{-100,180}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uEndPro
    "Rising edge: the staging up or down process is done"
    annotation (Placement(transformation(extent={{-280,120},{-240,160}}),
      iconTransformation(extent={{-140,120},{-100,160}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uChiLoa(
    final quantity="HeatFlowRate",
    final unit="W") if need_reduceChillerDemand
    "Current chiller load"
    annotation (Placement(transformation(extent={{-280,90},{-240,130}}),
        iconTransformation(extent={{-140,100},{-100,140}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChi[nChi]
    "Chiller status: true=ON"
    annotation (Placement(transformation(extent={{-280,60},{-240,100}}),
      iconTransformation(extent={{-140,80},{-100,120}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VChiWat_flow(
    final min=0,
    final unit="m3/s",
    final quantity="VolumeFlowRate") "Measured chilled water flow rate"
    annotation (Placement(transformation(extent={{-280,30},{-240,70}}),
      iconTransformation(extent={{-140,56},{-100,96}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiConIsoVal[nChi]
    if have_heaConWatPum and not have_airCoo
    "Chiller condenser water isolation valve status"
    annotation (Placement(transformation(extent={{-280,-10},{-240,30}}),
      iconTransformation(extent={{-140,30},{-100,70}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uChiSta if not have_airCoo
    "Current chiller stage, it would be the same as chiller stage setpoint when it is not in staging process"
    annotation (Placement(transformation(extent={{-280,-30},{-240,10}}),
        iconTransformation(extent={{-140,10},{-100,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uEnaPla
    "True: the plant is just enabled"
    annotation (Placement(transformation(extent={{-280,-60},{-240,-20}}),
        iconTransformation(extent={{-140,-10},{-100,30}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uConWatReq[nChi]
    if not have_airCoo
    "Condenser water request status for each chiller"
    annotation (Placement(transformation(extent={{-280,-110},{-240,-70}}),
      iconTransformation(extent={{-140,-40},{-100,0}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uWSE
    if have_WSE and not have_airCoo
    "Water side economizer status: true = ON, false = OFF"
    annotation (Placement(transformation(extent={{-280,-140},{-240,-100}}),
      iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiHeaCon[nChi]
    if not have_airCoo
    "Chillers head pressure control status"
    annotation (Placement(transformation(extent={{-280,-180},{-240,-140}}),
      iconTransformation(extent={{-140,-120},{-100,-80}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1ChiWatIsoValOpe[nChi] if
    have_twoPosEndSwiChiVal and chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition
    "Chiller chilled water isolation valve open end switch. True: the valve is fully open"
    annotation (Placement(transformation(extent={{-280,-210},{-240,-170}}),
        iconTransformation(extent={{-140,-140},{-100,-100}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1ChiWatIsoValClo[nChi] if
    have_twoPosEndSwiChiVal and chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition
    "Chiller chilled water isolation valve close end switch. True: the valve is fully closed"
    annotation (Placement(transformation(extent={{-280,-240},{-240,-200}}),
        iconTransformation(extent={{-140,-160},{-100,-120}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiWatReq[nChi]
    "Chilled water request status for each chiller"
    annotation (Placement(transformation(extent={{-280,-290},{-240,-250}}),
      iconTransformation(extent={{-140,-190},{-100,-150}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uPla
    "Plant enabling status"
    annotation (Placement(transformation(extent={{-280,-320},{-240,-280}}),
      iconTransformation(extent={{-140,-210},{-100,-170}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yStaPro
    "Indicate if it is in stage-up process: true=in stage-up process"
    annotation (Placement(transformation(extent={{240,190},{280,230}}),
      iconTransformation(extent={{100,170},{140,210}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiDem(
    final quantity="HeatFlowRate",
    final unit="W") if need_reduceChillerDemand
    "Chiller demand setpoint"
    annotation (Placement(transformation(extent={{240,160},{280,200}}),
        iconTransformation(extent={{100,130},{140,170}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiWatMinFloSet(
    final min=0,
    final unit="m3/s",
    final quantity="VolumeFlowRate")
    "Chilled water minimum flow setpoint"
    annotation (Placement(transformation(extent={{240,20},{280,60}}),
      iconTransformation(extent={{100,90},{140,130}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yTowStaUp
    if not have_airCoo
    "Tower stage up status: true=stage up cooling tower"
    annotation (Placement(transformation(extent={{240,-20},{280,20}}),
      iconTransformation(extent={{100,50},{140,90}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yLeaPum if not
    have_airCoo
    "Lead condenser water pump status"
    annotation (Placement(transformation(extent={{240,-50},{280,-10}}),
      iconTransformation(extent={{100,10},{140,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yDesConWatPumSpe(
    final min=0,
    final max=1,
    final unit="1") if not have_fixSpeConWatPum and (not have_airCoo)
    "Condenser water pump design speed at current stage"
    annotation (Placement(transformation(extent={{240,-80},{280,-40}}),
      iconTransformation(extent={{100,-30},{140,10}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerOutput yConWatPumNum
    if not have_airCoo
    "Number of operating condenser water pumps"
    annotation (Placement(transformation(extent={{240,-110},{280,-70}}),
      iconTransformation(extent={{100,-70},{140,-30}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yChiHeaCon[nChi]
    if not have_airCoo
    "Chiller head pressure control enabling status"
    annotation (Placement(transformation(extent={{240,-140},{280,-100}}),
      iconTransformation(extent={{100,-110},{140,-70}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput y1ChiWatIsoVal[nChi]
    "Chiller chilled water isolation valve commanded on"
    annotation (Placement(transformation(extent={{240,-180},{280,-140}}),
      iconTransformation(extent={{100,-140},{140,-100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiWatIsoVal[nChi](
    final unit=fill("1", nChi),
    final min=fill(0, nChi),
    final max=fill(1, nChi)) if chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chilled water isolation valve position setpoint"
    annotation (Placement(transformation(extent={{240,-220},{280,-180}}),
      iconTransformation(extent={{100,-160},{140,-120}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yChi[nChi]
    "Chiller enabling status"
    annotation (Placement(transformation(extent={{240,-260},{280,-220}}),
      iconTransformation(extent={{100,-190},{140,-150}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yEndStaTri
    "Staging end trigger"
    annotation (Placement(transformation(extent={{240,-310},{280,-270}}),
      iconTransformation(extent={{100,-210},{140,-170}})));

protected
  Buildings.Controls.OBC.CDL.Integers.Change cha
    "Check if stage setpoint increases"
    annotation (Placement(transformation(extent={{-200,130},{-180,150}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.NextChiller
    nexChi(final nChi=nChi) "Identify next enabling chiller"
    annotation (Placement(transformation(extent={{-80,180},{-60,200}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.ReduceDemand
    chiDemRed(
    final nChi=nChi,
    final chiDemRedFac=chiDemRedFac,
    final holChiDemTim=holChiDemTim) if need_reduceChillerDemand
    "Limit chiller demand"
    annotation (Placement(transformation(extent={{-80,110},{-60,130}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.FlowSetpoint
    minChiWatFlo(
    final nChi=nChi,
    final have_parChi=have_parChi,
    final byPasSetTim=byPasSetTim,
    final minFloSet=minFloSet,
    final maxFloSet=maxFloSet) "Minimum chilled water flow setpoint"
    annotation (Placement(transformation(extent={{20,30},{40,50}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.ResetMinBypass
    minBypSet(
    final byPasSetTim=byPasSetTim,
    final aftByPasSetTim=aftByPasSetTim,
    final relFloThr=relFloThr)
    "Check if minimum bypass has been reset"
    annotation (Placement(transformation(extent={{60,70},{80,90}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.EnableCWPump
    enaNexCWP if not have_airCoo
    "Identify correct stage number for enabling next condenser water pump"
    annotation (Placement(transformation(extent={{0,-20},{20,0}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.CondenserWater.Controller
    conWatPumCon(
    final have_heaPum=have_heaConWatPum,
    final have_WSE=have_WSE,
    final fixSpe=have_fixSpeConWatPum,
    final nChi=nChi,
    final nConWatPum=nConWatPum,
    final nPlaSta=nPlaSta,
    final nChiSta=nChiSta,
    final staVec=staVec,
    final desConWatPumSpe=desConWatPumSpe,
    final desConWatPumNum=desConWatPumNum,
    final desChiNum=desChiNum) if not have_airCoo
    "Enabling next condenser water pump or change pump speed"
    annotation (Placement(transformation(extent={{60,-70},{80,-50}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.HeadControl
    enaHeaCon(
    final nChi=nChi,
    final thrTimEnb=thrTimEnb,
    final waiTim=waiTim,
    final heaStaCha=true) if not have_airCoo
    "Enabling head pressure control for next enabling chiller"
    annotation (Placement(transformation(extent={{60,-150},{80,-130}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.CHWIsoVal
    enaChiIsoVal(
    final valTyp=chiIsoValTyp,
    final have_twoPosEndSwi=have_twoPosEndSwiChiVal,
    final nChi=nChi,
    final chaChiWatIsoTim=chaChiWatIsoTim)
    "Enable chilled water isolation valve for next enabling chiller"
    annotation (Placement(transformation(extent={{60,-210},{80,-190}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.UpEnd
    endUp(
    final nChi=nChi,
    final have_airCoo=have_airCoo,
    final have_parChi=have_parChi,
    final delStaCha=delStaCha,
    final chiIsoValTyp=chiIsoValTyp,
    final have_twoPosEndSwiChiVal=have_twoPosEndSwiChiVal,
    final chaChiWatIsoTim=chaChiWatIsoTim,
    final maxFloSet=maxFloSet,
    final proOnTim=proOnTim,
    final minFloSet=minFloSet,
    final byPasSetTim=byPasSetTim,
    final aftByPasSetTim=aftByPasSetTim)
    "End stage-up process"
    annotation (Placement(transformation(extent={{20,-280},{40,-240}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con(final k=false)
    "False constant"
    annotation (Placement(transformation(extent={{-200,20},{-180,40}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr mulOr(nin=nChi) if not have_airCoo
    "Multiple or"
    annotation (Placement(transformation(extent={{-140,-64},{-120,-44}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr mulOr1(final nin=nChi)
    if not have_airCoo
    "Multiple or"
    annotation (Placement(transformation(extent={{-80,-100},{-60,-80}})));
  Buildings.Controls.OBC.CDL.Logical.Switch logSwi2[nChi]
    "Logical switch"
    annotation (Placement(transformation(extent={{200,-170},{220,-150}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booRep(
    final nout=nChi)
    "Replicate boolean input"
    annotation (Placement(transformation(extent={{140,-230},{160,-210}})));
  Buildings.Controls.OBC.CDL.Logical.Switch logSwi[nChi] if not have_airCoo
    "Logical switch"
    annotation (Placement(transformation(extent={{200,-130},{220,-110}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swi1 "Logical switch"
    annotation (Placement(transformation(extent={{200,30},{220,50}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat
    "Logical latch, maintain ON signal until condition changes"
    annotation (Placement(transformation(extent={{-140,140},{-120,160}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con1(final k=0)
    if need_reduceChillerDemand
    "Constant zero"
    annotation (Placement(transformation(extent={{-200,80},{-180,100}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat1 if need_reduceChillerDemand
    "Maintain ON signal when chiller demand has been limited"
    annotation (Placement(transformation(extent={{-20,90},{0,110}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat2
    "Maintain ON signal when minimum chilled water flow has been reset"
    annotation (Placement(transformation(extent={{160,60},{180,80}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat4 if not have_airCoo
    "Maintain ON signal when chiller head pressure control has been enabled"
    annotation (Placement(transformation(extent={{120,-160},{140,-140}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat5
    "Maintain ON signal when chilled water isolation valve has been open"
    annotation (Placement(transformation(extent={{100,-230},{120,-210}})));
  Buildings.Controls.OBC.CDL.Logical.Or or2 if not need_reduceChillerDemand
    "Dummy or"
    annotation (Placement(transformation(extent={{-20,160},{0,180}})));
  Buildings.Controls.OBC.CDL.Logical.And and1 "Logical and"
    annotation (Placement(transformation(extent={{-100,290},{-80,310}})));
  Buildings.Controls.OBC.CDL.Logical.Switch logSwi1 "Logical switch"
    annotation (Placement(transformation(extent={{-40,240},{-20,260}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEqu
    "Check if the stage setpoint is zero"
    annotation (Placement(transformation(extent={{-140,270},{-120,290}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conInt(
    final k=0) "Constant zero"
    annotation (Placement(transformation(extent={{-220,290},{-200,310}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con2(final k=true)
    "Constant true"
    annotation (Placement(transformation(extent={{-200,230},{-180,250}})));
  Buildings.Controls.OBC.CDL.Logical.TrueDelay truDel(
    final delayTime=1,
    final delayOnInit=true) "Check if it has passed initial time"
    annotation (Placement(transformation(extent={{-140,230},{-120,250}})));
  Buildings.Controls.OBC.CDL.Logical.And and3
    "Logical and"
    annotation (Placement(transformation(extent={{100,110},{120,130}})));
  Buildings.Controls.OBC.CDL.Logical.And and4
    "Logical and"
    annotation (Placement(transformation(extent={{160,150},{180,170}})));
  Buildings.Controls.OBC.CDL.Logical.And and2 if have_airCoo
    "Trigger isolation valve opening during air-cooled stage-up"
    annotation (Placement(transformation(extent={{20,-180},{40,-160}})));
  Buildings.Controls.OBC.CDL.Logical.Not disPla "Disabled plant"
    annotation (Placement(transformation(extent={{-200,-300},{-180,-280}})));
  Buildings.Controls.OBC.CDL.Logical.Or staEnd "Staging end"
    annotation (Placement(transformation(extent={{80,-300},{100,-280}})));
  Buildings.Controls.OBC.CDL.Reals.Switch chiWatIsoVal[nChi] if chiIsoValTyp
     == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chilled water isolation valve position setpoint"
    annotation (Placement(transformation(extent={{200,-210},{220,-190}})));
  Buildings.Controls.OBC.CDL.Logical.Or or3
    "In staging up process or just enabling plant"
    annotation (Placement(transformation(extent={{20,110},{40,130}})));
  Buildings.Controls.OBC.CDL.Logical.Or or4 if have_airCoo
    "To be disabled when it is air chilled"
    annotation (Placement(transformation(extent={{-140,-190},{-120,-170}})));
  Buildings.Controls.OBC.CDL.Logical.Or or5 "Ending process"
    annotation (Placement(transformation(extent={{-200,160},{-180,180}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr mulOr2(final nin=nChi)
    if not have_airCoo
    "Check if any chiller is commanded on"
    annotation (Placement(transformation(extent={{-140,-124},{-120,-104}})));
  Buildings.Controls.OBC.CDL.Logical.Or or6 if not have_airCoo
    "Any chiller commanded or proven on"
    annotation (Placement(transformation(extent={{-40,-64},{-20,-44}})));
  Buildings.Controls.OBC.CDL.Logical.Or or7 if not have_airCoo
    "Enable lead condenser water pump at step 4 or when chiller is active"
    annotation (Placement(transformation(extent={{20,-64},{40,-44}})));

equation
  connect(lat.y,chiDemRed.uDemLim)
    annotation (Line(points={{-118,150},{-100,150},{-100,129},{-82,129}},
      color={255,0,255}));
  connect(chiDemRed.uChiLoa, uChiLoa)
    annotation (Line(points={{-82,125},{-230,125},{-230,110},{-260,110}},
      color={0,0,127}));
  connect(lat.y, minBypSet.uStaPro) annotation (Line(points={{-118,150},{-100,
          150},{-100,84},{58,84}}, color={255,0,255}));
  connect(minBypSet.VChiWat_flow, VChiWat_flow)
    annotation (Line(points={{58,80},{-156,80},{-156,50},{-260,50}},
      color={0,0,127}));
  connect(lat.y, minChiWatFlo.uStaUp)
    annotation (Line(points={{-118,150},{-100,150},{-100,49},{18,49}},
      color={255,0,255}));
  connect(con.y, minChiWatFlo.uStaDow)
    annotation (Line(points={{-178,30},{-96,30},{-96,31},{18,31}},
      color={255,0,255}));
  connect(lat.y, enaNexCWP.uStaUp)
    annotation (Line(points={{-118,150},{-100,150},{-100,-8},{-2,-8}},
      color={255,0,255}));
  connect(conWatPumCon.uWSE, uWSE)
    annotation (Line(points={{58,-69},{20,-69},{20,-120},{-260,-120}},
      color={255,0,255}));
  connect(enaNexCWP.yChiSta, conWatPumCon.uChiSta)
    annotation (Line(points={{22,-10},{36,-10},{36,-66},{58,-66}},
      color={255,127,0}));
  connect(lat.y, enaHeaCon.uStaPro) annotation (Line(points={{-118,150},{-100,
          150},{-100,-140},{58,-140}}, color={255,0,255}));
  connect(nexChi.yNexEnaChi, enaHeaCon.nexChaChi)
    annotation (Line(points={{-58,194},{-36,194},{-36,-144},{58,-144}},
      color={255,127,0}));
  connect(nexChi.yNexEnaChi, enaChiIsoVal.nexChaChi)
    annotation (Line(points={{-58,194},{-36,194},{-36,-192},{58,-192}},
      color={255,127,0}));
  connect(lat.y, enaChiIsoVal.uStaPro) annotation (Line(points={{-118,150},{-100,
          150},{-100,-208},{58,-208}}, color={255,0,255}));
  connect(nexChi.yNexEnaChi, endUp.nexEnaChi)
    annotation (Line(points={{-58,194},{-36,194},{-36,-243},{18,-243}},
      color={255,127,0}));
  connect(lat.y, endUp.uStaUp)
    annotation (Line(points={{-118,150},{-100,150},{-100,-247},{18,-247}},
      color={255,0,255}));
  connect(endUp.uChiWatReq, uChiWatReq)
    annotation (Line(points={{18,-261},{-220,-261},{-220,-270},{-260,-270}},
      color={255,0,255}));
  connect(uConWatReq, endUp.uConWatReq)
    annotation (Line(points={{-260,-90},{-164,-90},{-164,-269},{18,-269}},
      color={255,0,255}));
  connect(uConWatReq, mulOr1.u)
    annotation (Line(points={{-260,-90},{-82,-90}},
      color={255,0,255}));
  connect(chiDemRed.yChiDem, yChiDem)
    annotation (Line(points={{-58,124},{12,124},{12,180},{260,180}},
      color={0,0,127}));
  connect(conWatPumCon.yLeaPum, yLeaPum)
    annotation (Line(points={{82,-54},{120,-54},{120,-30},{260,-30}}, color={255,0,255}));
  connect(endUp.yChi, yChi)
    annotation (Line(points={{42,-251},{220,-251},{220,-240},{260,-240}},
      color={255,0,255}));
  connect(logSwi2.y, y1ChiWatIsoVal)
    annotation (Line(points={{222,-160},{260,-160}}, color={0,0,127}));
  connect(endUp.yChiHeaCon, logSwi.u1)
    annotation (Line(points={{42,-261.4},{172,-261.4},{172,-112},{198,-112}},
      color={255,0,255}));
  connect(enaHeaCon.yChiHeaCon, logSwi.u3)
    annotation (Line(points={{82,-146},{100,-146},{100,-128},{198,-128}},
      color={255,0,255}));
  connect(logSwi.y, yChiHeaCon)
    annotation (Line(points={{222,-120},{260,-120}}, color={255,0,255}));
  connect(endUp.yChiWatMinSet, swi1.u1)
    annotation (Line(points={{42,-265},{178,-265},{178,48},{198,48}},
      color={0,0,127}));
  connect(swi1.y, yChiWatMinFloSet)
    annotation (Line(points={{222,40},{260,40}}, color={0,0,127}));
  connect(nexChi.yDisSmaChi, endUp.nexDisChi)
    annotation (Line(points={{-58,190.8},{-40,190.8},{-40,-258},{18,-258}},
      color={255,127,0}));
  connect(nexChi.yOnOff, minChiWatFlo.uOnOff)
    annotation (Line(points={{-58,187},{-44,187},{-44,33},{18,33}},
      color={255,0,255}));
  connect(nexChi.yOnOff, endUp.uOnOff)
    annotation (Line(points={{-58,187},{-44,187},{-44,-255},{18,-255}},
      color={255,0,255}));
  connect(con.y, enaNexCWP.uStaDow)
    annotation (Line(points={{-178,30},{-96,30},{-96,-10},{-2,-10}},
      color={255,0,255}));
  connect(lat.y, yStaPro)
    annotation (Line(points={{-118,150},{-100,150},{-100,210},{260,210}},
      color={255,0,255}));
  connect(con.y, chiDemRed.uStaDow)
    annotation (Line(points={{-178,30},{-96,30},{-96,118},{-82,118}},
      color={255,0,255}));
  connect(con1.y, chiDemRed.yOpeParLoaRatMin)
    annotation (Line(points={{-178,90},{-170,90},{-170,121},{-82,121}},
      color={0,0,127}));
  connect(nexChi.yNexEnaChi, minChiWatFlo.nexEnaChi)
    annotation (Line(points={{-58,194},{-36,194},{-36,41},{18,41}},
      color={255,127,0}));
  connect(nexChi.yDisSmaChi, minChiWatFlo.nexDisChi)
    annotation (Line(points={{-58,190.8},{-40,190.8},{-40,39},{18,39}},
      color={255,127,0}));
  connect(con.y, minChiWatFlo.uSubCha)
    annotation (Line(points={{-178,30},{-96,30},{-96,36},{18,36}},
      color={255,0,255}));
  connect(nexChi.yOnOff, chiDemRed.uOnOff)
    annotation (Line(points={{-58,187},{-44,187},{-44,140},{-92,140},{-92,115},{
          -82,115}}, color={255,0,255}));
  connect(minChiWatFlo.yChiWatMinFloSet, minBypSet.VMinChiWat_setpoint)
    annotation (Line(points={{42,40},{50,40},{50,76},{58,76}},
      color={0,0,127}));
  connect(minChiWatFlo.yChiWatMinFloSet, swi1.u3)
    annotation (Line(points={{42,40},{50,40},{50,32},{198,32}},
      color={0,0,127}));
  connect(conWatPumCon.yDesConWatPumSpe, yDesConWatPumSpe)
    annotation (Line(points={{82,-60},{120,-60},{120,-60},{260,-60}},
      color={0,0,127}));
  connect(conWatPumCon.uChiConIsoVal, uChiConIsoVal)
    annotation (Line(points={{58,-51},{48,-51},{48,10},{-260,10}},
      color={255,0,255}));
  connect(mulOr.y, conWatPumCon.uLeaChiSta)
    annotation (Line(points={{-118,-54},{44,-54},{44,-57},{58,-57}},
      color={255,0,255}));
  connect(endUp.yChi, mulOr2.u)
    annotation (Line(points={{42,-251},{46,-251},{46,-230},{-152,-230},{-152,-114},{-142,-114}},
      color={255,0,255}));
  connect(mulOr.y, or6.u1)
    annotation (Line(points={{-118,-54},{-42,-54}},
      color={255,0,255}));
  connect(mulOr2.y, or6.u2)
    annotation (Line(points={{-118,-114},{-50,-114},{-50,-62},{-42,-62}},
      color={255,0,255}));
  connect(lat2.y, or7.u1)
    annotation (Line(points={{182,70},{190,70},{190,14},{12,14},{12,-54},{18,-54}},
      color={255,0,255}));
  connect(or6.y, or7.u2)
    annotation (Line(points={{-18,-54},{-8,-54},{-8,-62},{18,-62}},
      color={255,0,255}));
  connect(or7.y, conWatPumCon.uLeaChiEna)
    annotation (Line(points={{42,-54},{58,-54}},
      color={255,0,255}));
  connect(mulOr1.y, conWatPumCon.uLeaConWatReq)
    annotation (Line(points={{-58,-90},{-10,-90},{-10,-60},{58,-60}},
      color={255,0,255}));
  connect(conWatPumCon.yConWatPumNum, yConWatPumNum)
    annotation (Line(points={{82,-66},{220,-66},{220,-90},{260,-90}},
      color={255,127,0}));
  connect(minChiWatFlo.yChiWatMinFloSet, endUp.VMinChiWat_setpoint)
    annotation (Line(points={{42,40},{50,40},{50,20},{-92,20},{-92,-277},{18,-277}},
      color={0,0,127}));
  connect(lat2.y, yTowStaUp) annotation (Line(points={{182,70},{190,70},{190,0},
          {260,0}},  color={255,0,255}));
  connect(lat2.y, enaNexCWP.uUpsDevSta) annotation (Line(points={{182,70},{190,70},
          {190,14},{-20,14},{-20,-2},{-2,-2}},      color={255,0,255}));
  connect(enaHeaCon.yEnaHeaCon, lat4.u) annotation (Line(points={{82,-134},{110,
          -134},{110,-150},{118,-150}}, color={255,0,255}));
  connect(lat4.y, enaChiIsoVal.uUpsDevSta) annotation (Line(points={{142,-150},
          {160,-150},{160,-180},{50,-180},{50,-205},{58,-205}},color={255,0,255}));
  connect(lat5.y, booRep.u)
    annotation (Line(points={{122,-220},{138,-220}}, color={255,0,255}));
  connect(booRep.y, logSwi.u2) annotation (Line(points={{162,-220},{166,-220},{
          166,-120},{198,-120}}, color={255,0,255}));
  connect(booRep.y, logSwi2.u2) annotation (Line(points={{162,-220},{166,-220},{
          166,-160},{198,-160}}, color={255,0,255}));
  connect(lat5.y, endUp.uEnaChiWatIsoVal) annotation (Line(points={{122,-220},{130,
          -220},{130,-234},{0,-234},{0,-250},{18,-250}},     color={255,0,255}));
  connect(uStaSet, nexChi.uStaSet) annotation (Line(points={{-260,200},{-104,200},
          {-104,197},{-82,197}}, color={255,127,0}));
  connect(nexChi.uChiSet, uChiSet)
    annotation (Line(points={{-82,190},{-230,190},{-230,170},{-260,170}},
      color={255,0,255}));
  connect(uStaSet, cha.u) annotation (Line(points={{-260,200},{-210,200},{-210,140},
          {-202,140}},      color={255,127,0}));
  connect(uStaSet, enaNexCWP.uStaSet) annotation (Line(points={{-260,200},{-104,
          200},{-104,-19},{-2,-19}}, color={255,127,0}));
  connect(uChiSta, enaNexCWP.uChiSta) annotation (Line(points={{-260,-10},{-140,
          -10},{-140,-16},{-2,-16}}, color={255,127,0}));
  connect(enaHeaCon.uChiHeaCon, uChiHeaCon) annotation (Line(points={{58,-148},{
          -48,-148},{-48,-160},{-260,-160}}, color={255,0,255}));
  connect(uChiHeaCon, endUp.uChiHeaCon) annotation (Line(points={{-260,-160},{-48,
          -160},{-48,-272},{18,-272}},     color={255,0,255}));
  connect(lat.y, or2.u1)
    annotation (Line(points={{-118,150},{-100,150},{-100,170},{-22,170}},
      color={255,0,255}));
  connect(con.y, or2.u2) annotation (Line(points={{-178,30},{-96,30},{-96,162},{
          -22,162}}, color={255,0,255}));
  connect(intEqu.y, and1.u2) annotation (Line(points={{-118,280},{-110,280},{-110,
          292},{-102,292}}, color={255,0,255}));
  connect(conInt.y, intEqu.u1) annotation (Line(points={{-198,300},{-180,300},{-180,
          280},{-142,280}}, color={255,127,0}));
  connect(uStaSet, intEqu.u2) annotation (Line(points={{-260,200},{-220,200},{-220,
          272},{-142,272}}, color={255,127,0}));
  connect(and1.y, logSwi1.u3) annotation (Line(points={{-78,300},{-60,300},{-60,
          242},{-42,242}}, color={255,0,255}));
  connect(uEnaPla, conWatPumCon.uEnaPla) annotation (Line(points={{-260,-40},{40,
          -40},{40,-63},{58,-63}}, color={255,0,255}));
  connect(con2.y, truDel.u)
    annotation (Line(points={{-178,240},{-142,240}}, color={255,0,255}));
  connect(truDel.y, logSwi1.u2) annotation (Line(points={{-118,240},{-80,240},{-80,
          250},{-42,250}}, color={255,0,255}));
  connect(minChiWatFlo.yChaSet, minBypSet.uSetChaPro) annotation (Line(points={
          {42,32},{46,32},{46,72},{58,72}}, color={255,0,255}));
  connect(minBypSet.yMinBypRes, and3.u2) annotation (Line(points={{82,80},{90,
          80},{90,112},{98,112}}, color={255,0,255}));
  connect(lat.y, and3.u1) annotation (Line(points={{-118,150},{80,150},{80,120},
          {98,120}}, color={255,0,255}));
  connect(lat.y, and4.u1) annotation (Line(points={{-118,150},{80,150},{80,160},
          {158,160}}, color={255,0,255}));
  connect(chiDemRed.yChiDemRed, and4.u2) annotation (Line(points={{-58,116},{
          -52,116},{-52,152},{158,152}}, color={255,0,255}));
  connect(and4.y, lat1.u) annotation (Line(points={{182,160},{190,160},{190,140},
          {-28,140},{-28,100},{-22,100}}, color={255,0,255}));
  connect(or2.y, and4.u2) annotation (Line(points={{2,170},{6,170},{6,152},{158,
          152}}, color={255,0,255}));
  connect(cha.up, and1.u1) annotation (Line(points={{-178,146},{-170,146},{-170,
          300},{-102,300}}, color={255,0,255}));
  connect(cha.up, logSwi1.u1) annotation (Line(points={{-178,146},{-170,146},{-170,
          258},{-42,258}},      color={255,0,255}));
  connect(logSwi1.y, lat.u) annotation (Line(points={{-18,250},{0,250},{0,216},
          {-150,216},{-150,150},{-142,150}}, color={255,0,255}));
  connect(uChi, chiDemRed.uChi) annotation (Line(points={{-260,80},{-206,80},{-206,
          111},{-82,111}},      color={255,0,255}));
  connect(uChi, minChiWatFlo.uChi) annotation (Line(points={{-260,80},{-206,80},
          {-206,44},{18,44}}, color={255,0,255}));
  connect(uChi, mulOr.u) annotation (Line(points={{-260,80},{-206,80},{-206,-54},
          {-142,-54}}, color={255,0,255}));
  connect(uChi, endUp.uChi) annotation (Line(points={{-260,80},{-206,80},{-206,-253},
          {18,-253}},       color={255,0,255}));
  connect(lat.y, and2.u1) annotation (Line(points={{-118,150},{-100,150},{-100,-170},
          {18,-170}}, color={255,0,255}));
  connect(and2.y, enaChiIsoVal.uUpsDevSta) annotation (Line(points={{42,-170},{50,
          -170},{50,-205},{58,-205}}, color={255,0,255}));
  connect(lat2.y, enaHeaCon.uUpsDevSta) annotation (Line(points={{182,70},{190,70},
          {190,14},{-20,14},{-20,-136},{58,-136}}, color={255,0,255}));
  connect(uPla, disPla.u)
    annotation (Line(points={{-260,-300},{-230,-300},{-230,-290},{-202,-290}},
          color={255,0,255}));
  connect(disPla.y, staEnd.u1)
    annotation (Line(points={{-178,-290},{78,-290}}, color={255,0,255}));
  connect(endUp.endStaTri, staEnd.u2) annotation (Line(points={{42,-269},{60,-269},
          {60,-298},{78,-298}}, color={255,0,255}));
  connect(staEnd.y, yEndStaTri) annotation (Line(points={{102,-290},{260,-290}},
          color={255,0,255}));
  connect(staEnd.y, lat5.clr) annotation (Line(points={{102,-290},{180,-290},{180,
          -310},{-160,-310},{-160,-226},{98,-226}},     color={255,0,255}));
  connect(staEnd.y, lat4.clr) annotation (Line(points={{102,-290},{180,-290},{180,
          -310},{-160,-310},{-160,-156},{118,-156}},     color={255,0,255}));
  connect(staEnd.y, lat2.clr) annotation (Line(points={{102,-290},{180,-290},{180,
          -310},{-160,-310},{-160,64},{158,64}},     color={255,0,255}));
  connect(staEnd.y, lat1.clr) annotation (Line(points={{102,-290},{180,-290},{180,
          -310},{-160,-310},{-160,94},{-22,94}},     color={255,0,255}));
  connect(staEnd.y, lat.clr) annotation (Line(points={{102,-290},{180,-290},{180,
          -310},{-160,-310},{-160,144},{-142,144}},     color={255,0,255}));
  connect(endUp.y1ChiWatIsoVal, logSwi2.u1) annotation (Line(points={{42,-255},{
          184,-255},{184,-152},{198,-152}}, color={255,0,255}));
  connect(enaChiIsoVal.y1ChiWatIsoVal, logSwi2.u3) annotation (Line(points={{82,-206},
          {120,-206},{120,-168},{198,-168}},       color={255,0,255}));
  connect(enaChiIsoVal.yChaChiWatIsoVal, lat5.u) annotation (Line(points={{82,-194},
          {90,-194},{90,-220},{98,-220}}, color={255,0,255}));
  connect(lat5.y, swi1.u2) annotation (Line(points={{122,-220},{130,-220},{130,
          40},{198,40}}, color={255,0,255}));
  connect(u1ChiWatIsoValClo, endUp.u1ChiWatIsoValClo) annotation (Line(points={{
          -260,-220},{-172,-220},{-172,-266},{18,-266}}, color={255,0,255}));
  connect(u1ChiWatIsoValOpe, endUp.u1ChiWatIsoValOpe) annotation (Line(points={{
          -260,-190},{-168,-190},{-168,-264},{18,-264}}, color={255,0,255}));
  connect(u1ChiWatIsoValClo, enaChiIsoVal.u1ChiWatIsoValClo) annotation (Line(
        points={{-260,-220},{-172,-220},{-172,-201},{58,-201}}, color={255,0,255}));
  connect(u1ChiWatIsoValOpe, enaChiIsoVal.u1ChiWatIsoValOpe) annotation (Line(
        points={{-260,-190},{-168,-190},{-168,-198},{58,-198}}, color={255,0,255}));
  connect(uChi, enaChiIsoVal.uChi) annotation (Line(points={{-260,80},{-206,80},
          {-206,-195},{58,-195}}, color={255,0,255}));
  connect(chiWatIsoVal.y, yChiWatIsoVal)
    annotation (Line(points={{222,-200},{260,-200}}, color={0,0,127}));
  connect(booRep.y, chiWatIsoVal.u2) annotation (Line(points={{162,-220},{166,-220},
          {166,-200},{198,-200}}, color={255,0,255}));
  connect(enaChiIsoVal.yChiWatIsoVal, chiWatIsoVal.u3) annotation (Line(points={
          {82,-200},{160,-200},{160,-208},{198,-208}}, color={0,0,127}));
  connect(endUp.yChiWatIsoVal, chiWatIsoVal.u1) annotation (Line(points={{42,-257},
          {192,-257},{192,-192},{198,-192}}, color={0,0,127}));
  connect(or2.y, or3.u2) annotation (Line(points={{2,170},{6,170},{6,112},{18,
          112}}, color={255,0,255}));
  connect(lat1.y, or3.u2) annotation (Line(points={{2,100},{6,100},{6,112},{18,
          112}}, color={255,0,255}));
  connect(uEnaPla, or3.u1) annotation (Line(points={{-260,-40},{-48,-40},{-48,120},
          {18,120}}, color={255,0,255}));
  connect(or3.y, minBypSet.uUpsDevSta) annotation (Line(points={{42,120},{50,
          120},{50,88},{58,88}}, color={255,0,255}));
  connect(or3.y, minChiWatFlo.uUpsDevSta) annotation (Line(points={{42,120},{50,
          120},{50,88},{10,88},{10,47},{18,47}}, color={255,0,255}));
  connect(uEnaPla, enaNexCWP.uEnaPla) annotation (Line(points={{-260,-40},{-48,-40},
          {-48,-13},{-2,-13}}, color={255,0,255}));
  connect(uEnaPla, enaHeaCon.uEnaPla) annotation (Line(points={{-260,-40},{-48,-40},
          {-48,-132},{58,-132}}, color={255,0,255}));
  connect(lat2.y, or4.u1) annotation (Line(points={{182,70},{190,70},{190,14},{-156,
          14},{-156,-180},{-142,-180}}, color={255,0,255}));
  connect(uEnaPla, or4.u2) annotation (Line(points={{-260,-40},{-168,-40},{-168,
          -188},{-142,-188}}, color={255,0,255}));
  connect(or4.y, and2.u2) annotation (Line(points={{-118,-180},{0,-180},{0,-178},
          {18,-178}}, color={255,0,255}));
  connect(uEndPro, or5.u1) annotation (Line(points={{-260,140},{-220,140},{-220,
          170},{-202,170}}, color={255,0,255}));
  connect(staEnd.y, or5.u2) annotation (Line(points={{102,-290},{180,-290},{180,
          -310},{-214,-310},{-214,162},{-202,162}}, color={255,0,255}));
  connect(or5.y, nexChi.endPro) annotation (Line(points={{-178,170},{-160,170},{
          -160,183},{-82,183}}, color={255,0,255}));
  connect(and3.y, lat2.u) annotation (Line(points={{122,120},{140,120},{140,70},
          {158,70}}, color={255,0,255}));
annotation (
  defaultComponentName="upProCon",
  Diagram(coordinateSystem(preserveAspectRatio=false,
          extent={{-240,-320},{240,320}}), graphics={
          Rectangle(
          extent={{-238,318},{158,202}},
          fillColor={210,210,210},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
          Text(
          extent={{-40,302},{138,260}},
          textColor={0,0,127},
          horizontalAlignment=TextAlignment.Right,
          textString="The Change block in default has initial input of zero.
This is to avoid the initial edge.")}),
    Icon(coordinateSystem(extent={{-100,-200},{100,200}}), graphics={
        Rectangle(
        extent={{-100,-200},{100,200}},
        lineColor={0,0,127},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid,
        borderPattern=BorderPattern.Raised),
        Text(
          extent={{-120,240},{120,200}},
          textColor={0,0,255},
          textString="%name"),
        Rectangle(
          extent={{-10,120},{10,-140}},
          lineColor={200,200,200},
          fillColor={207,207,207},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{0,160},{-40,120},{0,120},{40,120},{0,160}},
          lineColor={200,200,200},
          fillColor={207,207,207},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,198},{-58,186}},
          textColor={255,127,0},
          textString="uStaSet"),
        Text(
          extent={{-100,106},{-70,94}},
          textColor={255,0,255},
          textString="uChi"),
        Text(
          extent={{-96,58},{-32,44}},
          textColor={255,0,255},
          textString="uChiConIsoVal"),
        Text(
          extent={{-96,-12},{-38,-26}},
          textColor={255,0,255},
          textString="uConWatReq"),
        Text(
          extent={{-100,-34},{-64,-46}},
          textColor={255,0,255},
          textString="uWSE",
          visible=have_WSE),
        Text(
          extent={{-98,-164},{-48,-176}},
          textColor={255,0,255},
          textString="uChiWatReq"),
        Text(
          extent={{-96,128},{-60,116}},
          textColor={0,0,127},
          textString="uChiLoa",
          visible=need_reduceChillerDemand),
        Text(
          extent={{-96,84},{-40,70}},
          textColor={0,0,127},
          textString="VChiWat_flow"),
        Text(
          extent={{60,198},{100,186}},
          textColor={255,0,255},
          textString="yStaPro"),
        Text(
          extent={{52,78},{98,66}},
          textColor={255,0,255},
          textString="yTowStaUp"),
        Text(
          extent={{58,38},{96,26}},
          textColor={255,0,255},
          textString="yLeaPum"),
        Text(
          extent={{48,-82},{96,-96}},
          textColor={255,0,255},
          textString="yChiHeaCon"),
        Text(
          extent={{76,-162},{100,-174}},
          textColor={255,0,255},
          textString="yChi"),
        Text(
          extent={{60,158},{96,146}},
          textColor={0,0,127},
          textString="yChiDem",
          visible=need_reduceChillerDemand),
        Text(
          extent={{28,118},{98,104}},
          textColor={0,0,127},
          textString="yChiWatMinFloSet"),
        Text(
          extent={{18,-4},{98,-14}},
          textColor={0,0,127},
          textString="yDesConWatPumSpe",
          visible=not have_fixSpeConWatPum),
        Text(
          extent={{36,-110},{96,-126}},
          textColor={255,0,255},
          textString="y1ChiWatIsoVal"),
        Text(
          extent={{34,-42},{96,-56}},
          textColor={255,127,0},
          textString="yConWatPumNum"),
        Text(
          extent={{-100,168},{-60,156}},
          textColor={255,0,255},
          textString="uChiSet"),
        Text(
          extent={{-98,36},{-56,24}},
          textColor={255,127,0},
          textString="uChiSta"),
        Text(
          extent={{-98,-94},{-48,-106}},
          textColor={255,0,255},
          textString="uChiHeaCon"),
        Text(
          extent={{-98,16},{-52,0}},
          textColor={255,0,255},
          textString="uEnaPla"),
        Text(
          extent={{50,-182},{98,-196}},
          textColor={255,0,255},
          textString="yEndStaTri"),
        Text(
          extent={{-98,-182},{-68,-198}},
          textColor={255,0,255},
          textString="uPla"),
        Text(
          extent={{-98,-114},{-48,-126}},
          textColor={255,0,255},
          textString="u1ChiWatIsoValOpe",
          visible=have_twoPosEndSwiChiVal and chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition),
        Text(
          extent={{-98,-134},{-48,-146}},
          textColor={255,0,255},
          visible=have_twoPosEndSwiChiVal and chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition,
          textString="u1ChiWatIsoValClo"),
        Text(
          extent={{42,-132},{96,-146}},
          textColor={0,0,127},
          textString="yChiWatIsoVal",
          visible=chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating),
        Text(
          extent={{-100,146},{-60,134}},
          textColor={255,0,255},
          textString="uEndPro")}),
Documentation(info="<html>
<p>
Block that controls devices when there is a stage-up command. This sequence is for
water-cooled primary-only parallel chiller plants with headered chilled water pumps
and headered condenser water pumps, or air-cooled primary-only parallel chiller
plants with headered chilled water pumps.
This development is based on ASHRAE Guideline 36-2021,
section 5.20.4.16, which specifies the step-by-step control of
devices during the chiller staging up process.
</p>
<ol>
<li>
Identify the chiller(s) that should be enabled (and disabled, if <code>have_ponChi=true</code>).
This is implemented in block <code>nexChi</code>. See
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.NextChiller\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.NextChiller</a>
for more descriptions.
</li>
<li>
Command operating chillers to reduce demand to 75% (<code>chiDemRedFac</code>) of
their current load (<code>uChiLoa</code>). Wait until actual demand &lt; 80% of
current load up to a maximum of 5 minutes (<code>holChiDemTim</code>) before proceeding.
This is implemented in block <code>chiDemRed</code>. See
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.ReduceDemand\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.ReduceDemand</a>
for more descriptions.
</li>
<li>
Reset the minimum chilled water flow setpoint,
<ul>
<li>
For any stage change during which a smaller chiller is disabled and a larger chiller
is enabled, slowly change (<code>byPasSetTim</code>) the minimum chilled water flow
setpoint to the one that includes both chillers are enabled. After the new setpoint is
achieved, wait 1 minute (<code>aftByPasSetTim</code>) to allow loop to stabilize.
</li>
<li>
For any other stage change, reset (<code>byPasSetTim</code>) the minimum chilled
water flow setpoint to the one that includes the new chiller. After the new setpoint is
achieved, wait 1 minute (<code>aftByPasSetTim</code>) to allow loop to stabilize.
</li>
</ul>
The minimum flow setpoint is reset in block <code>minChiWatFlo</code>
(<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.FlowSetpoint\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.FlowSetpoint</a>).
Block <code>minBypSet</code> checks if the new setpoint is achieved
(<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.ResetMinBypass\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.ResetMinBypass</a>).
</li>
<li>
Start the next condenser water pump and (or) change the condenser water pump speed
to that required of the new stage. Wait 10 seconds (<code>thrTimEnb</code>).
Block <code>enaNexCWP</code> identifies chiller stage for the condenser water pump
control
(<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.EnableCWPump\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.EnableCWPump</a>)
and block <code>conWatPumCon</code> checks if the condenser water pumps have been reset
(<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.CondenserWater.Controller\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.CondenserWater.Controller</a>).
</li>
<li>
Enabled head pressure control for the being enabled chiller. Wait 30 seconds (<code>waiTim</code>).
This is implemented in block <code>enaHeaCon</code>. See
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.HeadControl\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.HeadControl</a>
for more descriptions.
</li>
<li>
Slowly (<code>chaChiWatIsoTim</code>) open the chilled water isolation valve of the chiller
being enabled. The valve timing should be determined in the field.
This is implemented in block <code>enaChiIsoVal</code>. See
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.CHWIsoVal\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.CHWIsoVal</a>
for more descriptions.
</li>
<li>
End the staging up process:
<ul>
<li>
If the stage change does not require one chiller to be enabled and another chiller to be disabled,
start the next stage chiller after the isolation valve is fully open.
</li>
<li>
If the stage change does require one chiller to be enabled and another chiller to be disabled,
starting the next stage chiller after the isolation valve is fully open, then shut off
the smaller chiller, close the chiller's chilled water isolation valve, disable
the head pressure control loop, and change the minimum chilled water flow setpoint
to the one for the new stage.
</li>
<li>
Release the demand limit, which marks the end of the staging process.
</li>
</ul>
These are implemented in the block <code>endUp</code>. See
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.UpEnd\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.UpEnd</a>
for more descriptions.
</li>
</ol>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Propagated <code>nConWatPum</code> to <code>conWatPumCon</code> and <code>chiIsoValTyp</code> to <code>enaChiIsoVal</code> and <code>endUp</code>.
Connected latched signal <code>lat5.y</code> to <code>swi1.u2</code>, gated air-cooled isolation valve trigger with <code>lat.y</code>, and enabled <code>conWatPumCon.uLeaChiEna</code> during stage-up step 4.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
September 23, 2019, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end Up;
