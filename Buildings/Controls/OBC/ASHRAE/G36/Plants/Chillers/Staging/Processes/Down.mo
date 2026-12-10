within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes;
block Down
  "Sequence for controlling devices when there is a stage-down command"

  parameter Integer nChi = 2 "Total number of chillers in the plant";
  parameter Integer nConWatPum=2 "Total number of condenser water pumps";
  parameter Integer nPlaSta = 3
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
  parameter Boolean have_fixSpeConWatPum=false
    "True: fixed speed condenser water pump"
    annotation (Dialog(enable=not have_airCoo));
  parameter Boolean need_reduceChillerDemand=false
    "True: need limit chiller demand when chiller staging";
  parameter Real chiDemRedFac=0.75
    "Demand reducing factor of current operating chillers"
    annotation (Dialog(group="Disable last chiller", enable=have_ponChi and need_reduceChillerDemand));
  parameter Real holChiDemTim(
    unit="s",
    displayUnit="s")=300
    "Maximum time to wait for the actual demand less than percentage of current load"
    annotation (Dialog(group="Disable last chiller", enable=have_ponChi and need_reduceChillerDemand));
  parameter Real waiTim(
    unit="s",
    displayUnit="s")=30
    "Waiting time after enabling next head pressure control"
    annotation (Dialog(group="Disable last chiller", enable=have_ponChi));
  parameter Real proOnTim(
    unit="s",
    displayUnit="s")=300
    "Enabled chiller operation time to indicate if it is proven on"
    annotation (Dialog(group="Disable last chiller", enable=have_ponChi));
  parameter Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator chiIsoValTyp=
    Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chiller CHW isolation valve type"
    annotation (Dialog(group="Disable CHW isolation valve"));
  parameter Boolean have_twoPosEndSwiChiVal=false
    "True for chiller CHW isolation valves with end switch status feedback"
    annotation (Dialog(group="Disable CHW isolation valve",
                       enable=chiIsoValTyp==Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition));
  parameter Real chaChiWatIsoTim(unit="s", displayUnit="s")
    "Time to slowly change isolation valve, should be determined in the field"
    annotation (Dialog(group="Disable CHW isolation valve"));
  parameter Real staVec[nPlaSta]
    "Plant stage vector, element value like x.5 means chiller stage x plus WSE"
    annotation (Dialog(group="Disable condenser water pump"));
  parameter Real desConWatPumSpe[nPlaSta]
    "Design condenser water pump speed setpoints, according to current chiller stage and WSE status"
    annotation (Dialog(group="Disable condenser water pump", enable=(not have_airCoo) and (not have_fixSpeConWatPum)));
  parameter Integer desConWatPumNum[nPlaSta]
    "Design number of condenser water pumps that should be enabled, according to current chiller stage and WSE status"
    annotation (Dialog(group="Disable condenser water pump", enable=not have_airCoo));
  parameter Integer desChiNum[nChiSta]={0,1,2}
    "Design number of chiller that should be enabled, according to current chiller stage"
    annotation (Dialog(group="Disable condenser water pump", enable=have_fixSpeConWatPum));
  parameter Real byPasSetTim(unit="s", displayUnit="s")
    "Time to reset minimum by-pass flow"
    annotation (Dialog(group="Reset CHW minimum flow setpoint"));
  parameter Real minFloSet[nChi](unit=fill("m3/s", nChi))
    "Minimum chilled water flow through each chiller"
    annotation (Dialog(group="Reset CHW minimum flow setpoint"));
  parameter Real maxFloSet[nChi](unit=fill("m3/s", nChi))
    "Maximum chilled water flow through each chiller"
    annotation (Dialog(group="Reset CHW minimum flow setpoint"));
  parameter Real aftByPasSetTim(
    unit="s",
    displayUnit="s")=60
    "Time to allow loop to stabilize after resetting minimum chilled water flow setpoint"
    annotation (Dialog(group="Reset bypass"));
  parameter Real relFloThr=0.95
    "Relative flow rate to check if the flow has achieved setpoint"
    annotation (Dialog(tab="Advanced", group="Reset bypass"));

  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uStaSet
    "Chiller stage setpoint index"
    annotation (Placement(transformation(extent={{-320,360},{-280,400}}),
      iconTransformation(extent={{-140,170},{-100,210}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiSet[nChi]
    "Vector of chillers status setpoint"
    annotation (Placement(transformation(extent={{-320,320},{-280,360}}),
      iconTransformation(extent={{-140,150},{-100,190}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uEndPro
    "Rising edge: the staging up or down process is done"
    annotation (Placement(transformation(extent={{-320,290},{-280,330}}),
      iconTransformation(extent={{-140,130},{-100,170}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput yOpeParLoaRatMin(
    final min=0,
    final max=1,
    final unit="1") if need_reduceChillerDemand
    "Current stage minimum cycling operative partial load ratio"
    annotation (Placement(transformation(extent={{-320,260},{-280,300}}),
      iconTransformation(extent={{-140,110},{-100,150}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uChiLoa(
    final quantity="HeatFlowRate",
    final unit="W") if need_reduceChillerDemand
    "Current chiller load"
    annotation (Placement(transformation(extent={{-320,230},{-280,270}}),
        iconTransformation(extent={{-140,90},{-100,130}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChi[nChi]
    "Chiller status: true=ON"
    annotation (Placement(transformation(extent={{-320,200},{-280,240}}),
      iconTransformation(extent={{-140,70},{-100,110}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput VChiWat_flow(
    final min=0,
    final unit="m3/s",
    final quantity="VolumeFlowRate")
    "Measured chilled water flow rate"
    annotation (Placement(transformation(extent={{-320,170},{-280,210}}),
      iconTransformation(extent={{-140,50},{-100,90}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uChiSta
    "Current chiller stage, it would be the same as chiller stage setpoint when it is not in staging process"
    annotation (Placement(transformation(extent={{-320,140},{-280,180}}),
      iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiHeaCon[nChi]
    if not have_airCoo
    "Chillers head pressure control status"
    annotation (Placement(transformation(extent={{-320,110},{-280,150}}),
      iconTransformation(extent={{-140,-10},{-100,30}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1ChiWatIsoValOpe[nChi] if
    have_twoPosEndSwiChiVal and chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition
    "Chiller chilled water isolation valve open end switch. True: the valve is fully open"
    annotation (Placement(transformation(extent={{-320,60},{-280,100}}),
        iconTransformation(extent={{-140,-40},{-100,0}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1ChiWatIsoValClo[nChi] if
    have_twoPosEndSwiChiVal and chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition
    "Chiller chilled water isolation valve close end switch. True: the valve is fully closed"
    annotation (Placement(transformation(extent={{-320,20},{-280,60}}),
        iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiWatReq[nChi]
    "Chilled water request status for each chiller"
    annotation (Placement(transformation(extent={{-320,-30},{-280,10}}),
      iconTransformation(extent={{-140,-90},{-100,-50}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uConWatReq[nChi]
    if not have_airCoo
    "Condenser water request status for each chiller"
    annotation (Placement(transformation(extent={{-320,-140},{-280,-100}}),
      iconTransformation(extent={{-140,-110},{-100,-70}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiConIsoVal[nChi]
    if have_heaConWatPum and not have_airCoo
    "Chiller condenser water isolation valve status"
    annotation (Placement(transformation(extent={{-320,-200},{-280,-160}}),
      iconTransformation(extent={{-140,-140},{-100,-100}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uWSE
    if have_WSE and not have_airCoo
    "Water side economizer status: true = ON, false = OFF"
    annotation (Placement(transformation(extent={{-320,-260},{-280,-220}}),
      iconTransformation(extent={{-140,-170},{-100,-130}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uPla
    "Plant enabling status"
    annotation (Placement(transformation(extent={{-320,-390},{-280,-350}}),
      iconTransformation(extent={{-140,-210},{-100,-170}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yStaPro
    "Indicate stage-down status: true=in stage-down process"
    annotation (Placement(transformation(extent={{280,340},{320,380}}),
      iconTransformation(extent={{100,170},{140,210}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiDem(
    final quantity="HeatFlowRate",
    final unit="W") if need_reduceChillerDemand "Chiller demand setpoint"
    annotation (Placement(transformation(extent={{280,280},{320,320}}),
        iconTransformation(extent={{100,130},{140,170}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yChi[nChi]
    "Chiller enabling status"
    annotation (Placement(transformation(extent={{280,240},{320,280}}),
      iconTransformation(extent={{100,100},{140,140}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yReaDemLim
    if need_reduceChillerDemand
    "Release demand limit"
    annotation (Placement(transformation(extent={{280,200},{320,240}}),
      iconTransformation(extent={{100,60},{140,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiWatIsoVal[nChi](
    final unit=fill("1", nChi),
    final min=fill(0, nChi),
    final max=fill(1, nChi)) if chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chilled water isolation valve position setpoint"
    annotation (Placement(transformation(extent={{280,110},{320,150}}),
      iconTransformation(extent={{100,30},{140,70}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput y1ChiWatIsoVal[nChi]
    "Chiller chilled water isolation valve commanded on"
    annotation (Placement(transformation(extent={{280,20},{320,60}}),
      iconTransformation(extent={{100,10},{140,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yTowStaDow
    if not have_airCoo
    "Tower stage down status: true=stage down cooling tower"
    annotation (Placement(transformation(extent={{280,-80},{320,-40}}),
      iconTransformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yChiHeaCon[nChi]
    if not have_airCoo
    "Chiller head pressure control enabling status"
    annotation (Placement(transformation(extent={{280,-120},{320,-80}}),
      iconTransformation(extent={{100,-50},{140,-10}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yLeaPum if not
    have_airCoo
    "Lead condenser water pump status"
    annotation (Placement(transformation(extent={{280,-170},{320,-130}}),
      iconTransformation(extent={{100,-90},{140,-50}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yDesConWatPumSpe(
    final min=0,
    final max=1,
    final unit="1") if not have_fixSpeConWatPum and not have_airCoo
    "Condenser water pump design speed at current stage"
    annotation (Placement(transformation(extent={{280,-200},{320,-160}}),
      iconTransformation(extent={{100,-130},{140,-90}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerOutput yConWatPumNum
    if not have_airCoo
    "Number of operating condenser water pumps"
    annotation (Placement(transformation(extent={{280,-240},{320,-200}}),
      iconTransformation(extent={{100,-150},{140,-110}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput yChiWatMinFloSet(
    final min=0,
    final unit="m3/s",
    final quantity="VolumeFlowRate")
    "Chilled water minimum flow setpoint"
    annotation (Placement(transformation(extent={{280,-350},{320,-310}}),
      iconTransformation(extent={{100,-180},{140,-140}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yEndStaTri
    "Staging end trigger"
    annotation (Placement(transformation(extent={{280,-390},{320,-350}}),
        iconTransformation(extent={{100,-210},{140,-170}})));

protected
  Buildings.Controls.OBC.CDL.Integers.Change cha
    "Check if stage setpoint decreases"
    annotation (Placement(transformation(extent={{-240,350},{-220,370}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.NextChiller
    nexChi(final nChi=nChi) "Identify next enabling chiller"
    annotation (Placement(transformation(extent={{-40,330},{-20,350}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.DownStart
    dowSta(
    final nChi=nChi,
    final have_airCoo=have_airCoo,
    final have_parChi=have_parChi,
    final need_reduceChillerDemand=need_reduceChillerDemand,
    final chiDemRedFac=chiDemRedFac,
    final holChiDemTim=holChiDemTim,
    final minFloSet=minFloSet,
    final maxFloSet=maxFloSet,
    final aftByPasSetTim=aftByPasSetTim,
    final chiIsoValTyp=chiIsoValTyp,
    final have_twoPosEndSwiChiVal=have_twoPosEndSwiChiVal,
    final relFloThr=relFloThr,
    final byPasSetTim=byPasSetTim,
    final waiTim=waiTim,
    final chaChiWatIsoTim=chaChiWatIsoTim,
    final proOnTim=proOnTim) "Start stage-down process"
    annotation (Placement(transformation(extent={{40,200},{60,240}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.CHWIsoVal
    disChiIsoVal(
    final valTyp=chiIsoValTyp,
    final have_twoPosEndSwi=have_twoPosEndSwiChiVal,
    final nChi=nChi,
    final chaChiWatIsoTim=chaChiWatIsoTim,
    is_inUpEnd=true)
    "Disable isolation valve of the chiller being disabled"
    annotation (Placement(transformation(extent={{180,60},{200,80}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.HeadControl
    disHeaCon(
    final nChi=nChi,
    final thrTimEnb=0,
    final waiTim=0,
    final heaStaCha=false) if not have_airCoo
    "Disable head pressure control of the chiller being disabled"
    annotation (Placement(transformation(extent={{200,-110},{220,-90}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.EnableCWPump
    disNexCWP if not have_airCoo
    "Identify correct stage number for disabling next condenser water pump"
    annotation (Placement(transformation(extent={{80,-170},{100,-150}})));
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
    annotation (Placement(transformation(extent={{140,-192},{160,-172}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.FlowSetpoint
    minChiWatFlo(
    final nChi=nChi,
    final have_parChi=have_parChi,
    final maxFloSet=maxFloSet,
    final byPasSetTim=byPasSetTim,
    final minFloSet=minFloSet) "Minimum chilled water flow setpoint"
    annotation (Placement(transformation(extent={{80,-332},{100,-312}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con(
    final k=false)
    "False constant"
    annotation (Placement(transformation(extent={{-160,190},{-140,210}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal booToRea1[nChi]
    "Convert boolean input to real output"
    annotation (Placement(transformation(extent={{-240,-20},{-220,0}})));
  Buildings.Controls.OBC.CDL.Routing.RealExtractor curDisChi(
    final nin=nChi)
    "Current disabling chiller"
    annotation (Placement(transformation(extent={{-100,-20},{-80,0}})));
  Buildings.Controls.OBC.CDL.Reals.LessThreshold lesEquThr(
    final t=0.5) "Check if the disabled chiller has not chilled water request"
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  Buildings.Controls.OBC.CDL.Logical.And and4 "Logical and"
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  Buildings.Controls.OBC.CDL.Logical.Switch logSwi2 "Logical switch"
    annotation (Placement(transformation(extent={{60,10},{80,30}})));
  Buildings.Controls.OBC.CDL.Logical.And and1 "Logical and"
    annotation (Placement(transformation(extent={{140,10},{160,30}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booRep4(
    final nout=nChi)
    "Replicate boolean input"
    annotation (Placement(transformation(extent={{40,100},{60,120}})));
  Buildings.Controls.OBC.CDL.Logical.Switch logSwi1[nChi]
    "Chilled water isolation valve position"
    annotation (Placement(transformation(extent={{140,90},{160,110}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal booToRea2[nChi]
    if not have_airCoo
    "Convert boolean input to real output"
    annotation (Placement(transformation(extent={{-240,-130},{-220,-110}})));
  Buildings.Controls.OBC.CDL.Routing.RealExtractor curDisChi1(
    final nin=nChi) if not have_airCoo
    "Current disabling chiller"
    annotation (Placement(transformation(extent={{-100,-130},{-80,-110}})));
  Buildings.Controls.OBC.CDL.Reals.LessThreshold lesEquThr1(
    final t=0.5) if not have_airCoo
    "Check if the disabled chiller is not requiring condenser water"
    annotation (Placement(transformation(extent={{-60,-130},{-40,-110}})));
  Buildings.Controls.OBC.CDL.Logical.And and5 if not have_airCoo
    "Logical and"
    annotation (Placement(transformation(extent={{60,-130},{80,-110}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booRep1(
    final nout=nChi) if not have_airCoo
    "Replicate boolean input"
    annotation (Placement(transformation(extent={{60,-80},{80,-60}})));
  Buildings.Controls.OBC.CDL.Logical.Switch logSwi [nChi] if not have_airCoo
    "Chillers head pressure control status"
    annotation (Placement(transformation(extent={{140,-80},{160,-60}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr  mulOr(
    final nin=nChi) if not have_airCoo
    "Multiple or"
    annotation (Placement(transformation(extent={{-100,-210},{-80,-190}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr mulOr1(final nin=nChi)
    if not have_airCoo
    "Multiple or"
    annotation (Placement(transformation(extent={{-40,-230},{-20,-210}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat
    "Logical latch, maintain ON signal until condition changes"
    annotation (Placement(transformation(extent={{-180,350},{-160,370}})));
  Buildings.Controls.OBC.CDL.Logical.Edge edg1
    "Rising edge, output true at the moment when input turns from false to true"
    annotation (Placement(transformation(extent={{200,-360},{220,-340}})));
  Buildings.Controls.OBC.CDL.Logical.Pre pre
    "Break algebraic loop"
    annotation (Placement(transformation(extent={{160,-360},{180,-340}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat2
    "Maintain ON signal when chiller demand has been limited"
    annotation (Placement(transformation(extent={{120,170},{140,190}})));
  Buildings.Controls.OBC.CDL.Reals.Switch chiWatMinSet
    "Chilled water minimum flow set"
    annotation (Placement(transformation(extent={{200,-310},{220,-290}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat3
    "Maintain ON signal when chilled water isolation valve has been disabled"
    annotation (Placement(transformation(extent={{200,-40},{220,-20}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat4 if not have_airCoo
    "Maintain ON signal when chiller head pressure control has been disabled"
    annotation (Placement(transformation(extent={{200,-140},{220,-120}})));
  Buildings.Controls.OBC.CDL.Logical.And and3 if not have_airCoo
    "Logical and"
    annotation (Placement(transformation(extent={{120,-130},{140,-110}})));
  Buildings.Controls.OBC.CDL.Logical.And and6 "Logical and"
    annotation (Placement(transformation(extent={{60,-20},{80,0}})));
  Buildings.Controls.OBC.CDL.Logical.And and7 if not have_airCoo
    "Logical and"
    annotation (Placement(transformation(extent={{-26,-130},{-6,-110}})));
  Buildings.Controls.OBC.CDL.Logical.Not notInPro
    "True: it is not in the setpoint changing process"
    annotation (Placement(transformation(extent={{120,-360},{140,-340}})));
  Buildings.Controls.OBC.CDL.Logical.Or or1 if have_airCoo
    "To be disabled when it is air chilled"
    annotation (Placement(transformation(extent={{-60,-360},{-40,-340}})));
  Buildings.Controls.OBC.CDL.Logical.Not disPla "Disabled plant"
    annotation (Placement(transformation(extent={{-260,-380},{-240,-360}})));
  Buildings.Controls.OBC.CDL.Logical.Or staEnd "Staging end"
    annotation (Placement(transformation(extent={{240,-380},{260,-360}})));
  Buildings.Controls.OBC.CDL.Reals.Switch isoValPos[nChi] if chiIsoValTyp ==
    Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chilled water isolation valve position"
    annotation (Placement(transformation(extent={{240,120},{260,140}})));
  Buildings.Controls.OBC.CDL.Reals.Switch isoValPos1[nChi] if chiIsoValTyp ==
    Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chilled water isolation valve position"
    annotation (Placement(transformation(extent={{200,170},{220,190}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booRep2(
    final nout=nChi) if chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Replicate boolean input"
    annotation (Placement(transformation(extent={{160,170},{180,190}})));
  Buildings.Controls.OBC.CDL.Logical.Or or2 "Process ends"
    annotation (Placement(transformation(extent={{-100,300},{-80,320}})));
  Buildings.Controls.OBC.CDL.Logical.Or chiIsoReq[nChi]
    "Keep isolation valve commanded open while chiller requests chilled water"
    annotation (Placement(transformation(extent={{162,90},{176,104}})));

equation
  connect(nexChi.yEnaSmaChi,dowSta. nexEnaChi)
    annotation (Line(points={{-18,331},{30,331},{30,217},{38,217}},
      color={255,127,0}));
  connect(nexChi.yLasDisChi,dowSta. nexDisChi)
    annotation (Line(points={{-18,334},{20,334},{20,204},{38,204}},
      color={255,127,0}));
  connect(uChiWatReq, booToRea1.u)
    annotation (Line(points={{-300,-10},{-242,-10}}, color={255,0,255}));
  connect(booToRea1.y, curDisChi.u)
    annotation (Line(points={{-218,-10},{-102,-10}},color={0,0,127}));
  connect(curDisChi.y, lesEquThr.u)
    annotation (Line(points={{-78,-10},{-62,-10}}, color={0,0,127}));
  connect(nexChi.yOnOff, logSwi2.u2)
    annotation (Line(points={{-18,337},{0,337},{0,20},{58,20}},
      color={255,0,255}));
  connect(and4.y, logSwi2.u1)
    annotation (Line(points={{-18,40},{40,40},{40,28},{58,28}},
      color={255,0,255}));
  connect(nexChi.yLasDisChi, curDisChi.index)
    annotation (Line(points={{-18,334},{20,334},{20,120},{-140,120},{-140,-30},
          {-90,-30},{-90,-22}}, color={255,127,0}));
  connect(logSwi2.y, and1.u1)
    annotation (Line(points={{82,20},{138,20}}, color={255,0,255}));
  connect(nexChi.yLasDisChi, disChiIsoVal.nexChaChi)
    annotation (Line(points={{-18,334},{20,334},{20,78},{178,78}},
      color={255,127,0}));
  connect(and1.y,disChiIsoVal.uUpsDevSta)
    annotation (Line(points={{162,20},{170,20},{170,65},{178,65}},
      color={255,0,255}));
  connect(nexChi.yOnOff, booRep4.u)
    annotation (Line(points={{-18,337},{0,337},{0,110},{38,110}}, color={255,0,255}));
  connect(booRep4.y, logSwi1.u2) annotation (Line(points={{62,110},{70,110},{70,
          100},{138,100}}, color={255,0,255}));
  connect(uConWatReq, booToRea2.u)
    annotation (Line(points={{-300,-120},{-242,-120}}, color={255,0,255}));
  connect(booToRea2.y, curDisChi1.u)
    annotation (Line(points={{-218,-120},{-102,-120}}, color={0,0,127}));
  connect(curDisChi1.y, lesEquThr1.u)
    annotation (Line(points={{-78,-120},{-62,-120}}, color={0,0,127}));
  connect(logSwi2.y, and5.u1)
    annotation (Line(points={{82,20},{90,20},{90,-28},{50,-28},{50,-120},{58,-120}},
      color={255,0,255}));
  connect(uChi,dowSta. uChi)
    annotation (Line(points={{-300,220},{-200,220},{-200,228.2},{38,228.2}},
      color={255,0,255}));
  connect(nexChi.yLasDisChi, curDisChi1.index)
    annotation (Line(points={{-18,334},{20,334},{20,120},{-140,120},{-140,-140},
          {-90,-140},{-90,-132}}, color={255,127,0}));
  connect(nexChi.yOnOff, booRep1.u)
    annotation (Line(points={{-18,337},{0,337},{0,-70},{58,-70}},
      color={255,0,255}));
  connect(booRep1.y, logSwi.u2)
    annotation (Line(points={{82,-70},{138,-70}}, color={255,0,255}));
  connect(dowSta.yChiHeaCon, logSwi.u1)
    annotation (Line(points={{62,222},{100,222},{100,-62},{138,-62}},
      color={255,0,255}));
  connect(nexChi.yLasDisChi, disHeaCon.nexChaChi)
    annotation (Line(points={{-18,334},{20,334},{20,-104},{198,-104}},
      color={255,127,0}));
  connect(logSwi.y, disHeaCon.uChiHeaCon)
    annotation (Line(points={{162,-70},{180,-70},{180,-108},{198,-108}},
      color={255,0,255}));
  connect(con.y,disNexCWP. uStaUp)
    annotation (Line(points={{-138,200},{-120,200},{-120,-158},{78,-158}},
      color={255,0,255}));
  connect(disNexCWP.yChiSta, conWatPumCon.uChiSta)
    annotation (Line(points={{102,-160},{130,-160},{130,-188},{138,-188}},
      color={255,127,0}));
  connect(mulOr1.y, conWatPumCon.uLeaConWatReq)
    annotation (Line(points={{-18,-220},{46,-220},{46,-182},{138,-182}},
      color={255,0,255}));
  connect(uChi, mulOr.u)
    annotation (Line(points={{-300,220},{-200,220},{-200,-200},{-102,-200}},
      color={255,0,255}));
  connect(uConWatReq, mulOr1.u)
    annotation (Line(points={{-300,-120},{-250,-120},{-250,-220},{-42,-220}},
      color={255,0,255}));
  connect(conWatPumCon.uWSE, uWSE)
    annotation (Line(points={{138,-191},{52,-191},{52,-240},{-300,-240}},
      color={255,0,255}));
  connect(con.y, minChiWatFlo.uStaUp)
    annotation (Line(points={{-138,200},{-120,200},{-120,-313},{78,-313}},
      color={255,0,255}));
  connect(nexChi.yOnOff, minChiWatFlo.uOnOff)
    annotation (Line(points={{-18,337},{0,337},{0,-329},{78,-329}},
      color={255,0,255}));
  connect(dowSta.yChiDem, yChiDem)
    annotation (Line(points={{62,229},{139.5,229},{139.5,300},{300,300}},
      color={0,0,127}));
  connect(dowSta.yChi, yChi)
    annotation (Line(points={{62,212},{90,212},{90,260},{300,260}},
      color={255,0,255}));
  connect(VChiWat_flow, dowSta.VChiWat_flow)
    annotation (Line(points={{-300,190},{-170,190},{-170,226.2},{38,226.2}},
      color={0,0,127}));
  connect(uChiLoa,dowSta. uChiLoa)
    annotation (Line(points={{-300,250},{-170,250},{-170,230.2},{38,230.2}},
      color={0,0,127}));
  connect(lat.y,dowSta. uStaDow)
    annotation (Line(points={{-158,360},{-140,360},{-140,328},{-260,328},{-260,237},
          {38,237}},  color={255,0,255}));
  connect(lat.y, disChiIsoVal.uStaPro) annotation (Line(points={{-158,360},{
          -140,360},{-140,328},{-260,328},{-260,62},{178,62}}, color={255,0,255}));
  connect(lat.y, and4.u2)
    annotation (Line(points={{-158,360},{-140,360},{-140,328},{-260,328},{-260,32},
          {-42,32}}, color={255,0,255}));
  connect(lat.y, logSwi2.u3)
    annotation (Line(points={{-158,360},{-140,360},{-140,328},{-260,328},{-260,12},
          {58,12}}, color={255,0,255}));
  connect(lat.y, disHeaCon.uStaPro) annotation (Line(points={{-158,360},{-140,
          360},{-140,328},{-260,328},{-260,-100},{198,-100}}, color={255,0,255}));
  connect(lat.y, minChiWatFlo.uStaDow)
    annotation (Line(points={{-158,360},{-140,360},{-140,328},{-260,328},{-260,-331},
          {78,-331}}, color={255,0,255}));
  connect(lat.y,disNexCWP. uStaDow)
    annotation (Line(points={{-158,360},{-140,360},{-140,328},{-260,328},{-260,
          -160},{78,-160}}, color={255,0,255}));
  connect(lat.y, yStaPro)
    annotation (Line(points={{-158,360},{300,360}},color={255,0,255}));
  connect(dowSta.yOpeParLoaRatMin, yOpeParLoaRatMin)
    annotation (Line(points={{38,232.2},{-10,232.2},{-10,280},{-300,280}},
      color={0,0,127}));
  connect(conWatPumCon.uChiConIsoVal, uChiConIsoVal)
    annotation (Line(points={{138,-173},{-140,-173},{-140,-180},{-300,-180}},
      color={255,0,255}));
  connect(mulOr.y, conWatPumCon.uLeaChiEna)
    annotation (Line(points={{-78,-200},{40,-200},{40,-176},{138,-176}},
      color={255,0,255}));
  connect(mulOr.y, conWatPumCon.uLeaChiSta)
    annotation (Line(points={{-78,-200},{40,-200},{40,-179},{138,-179}},
      color={255,0,255}));
  connect(conWatPumCon.yDesConWatPumSpe, yDesConWatPumSpe)
    annotation (Line(points={{162,-182},{240,-182},{240,-180},{300,-180}},
      color={0,0,127}));
  connect(uChi, minChiWatFlo.uChi)
    annotation (Line(points={{-300,220},{-200,220},{-200,-318},{78,-318}},
      color={255,0,255}));
  connect(nexChi.yLasDisChi, minChiWatFlo.nexDisChi)
    annotation (Line(points={{-18,334},{20,334},{20,-323},{78,-323}},
      color={255,127,0}));
  connect(nexChi.yEnaSmaChi, minChiWatFlo.nexEnaChi)
    annotation (Line(points={{-18,331},{30,331},{30,-321},{78,-321}},
      color={255,127,0}));
  connect(con.y, minChiWatFlo.uSubCha)
    annotation (Line(points={{-138,200},{-120,200},{-120,-326},{78,-326}},
      color={255,0,255}));
  connect(conWatPumCon.yConWatPumNum, yConWatPumNum)
    annotation (Line(points={{162,-188},{220,-188},{220,-220},{300,-220}},
      color={255,127,0}));
  connect(conWatPumCon.yLeaPum, yLeaPum)
    annotation (Line(points={{162,-176},{220,-176},{220,-150},{300,-150}},
      color={255,0,255}));
  connect(disHeaCon.yChiHeaCon, yChiHeaCon)
    annotation (Line(points={{222,-106},{260,-106},{260,-100},{300,-100}},
      color={255,0,255}));
  connect(pre.y, edg1.u)
    annotation (Line(points={{182,-350},{198,-350}}, color={255,0,255}));
  connect(dowSta.yReaDemLim, yReaDemLim)
    annotation (Line(points={{62,209},{160,209},{160,220},{300,220}},
      color={255,0,255}));
  connect(dowSta.yReaDemLim, lat2.u)
    annotation (Line(points={{62,209},{90,209},{90,180},{118,180}},
      color={255,0,255}));
  connect(lat2.y, and4.u1)
    annotation (Line(points={{142,180},{150,180},{150,140},{-80,140},{-80,40},{-42,
          40}},  color={255,0,255}));
  connect(dowSta.yChiWatMinFloSet, chiWatMinSet.u3)
    annotation (Line(points={{62,226},{110,226},{110,-308},{198,-308}},
      color={0,0,127}));
  connect(minChiWatFlo.yChiWatMinFloSet, chiWatMinSet.u1)
    annotation (Line(points={{102,-322},{140,-322},{140,-292},{198,-292}},
      color={0,0,127}));
  connect(chiWatMinSet.y, yChiWatMinFloSet)
    annotation (Line(points={{222,-300},{260,-300},{260,-330},{300,-330}},
         color={0,0,127}));
  connect(nexChi.yOnOff, dowSta.uOnOff)
    annotation (Line(points={{-18,337},{0,337},{0,220},{38,220}},
      color={255,0,255}));
  connect(disHeaCon.yEnaHeaCon, lat4.u)
    annotation (Line(points={{222,-94},{240,-94},{240,-114},{180,-114},{180,
          -130},{198,-130}},  color={255,0,255}));
  connect(lat4.y, yTowStaDow)
    annotation (Line(points={{222,-130},{250,-130},{250,-60},{300,-60}},
      color={255,0,255}));
  connect(lat4.y, disNexCWP.uUpsDevSta)
    annotation (Line(points={{222,-130},{250,-130},{250,-142},{60,-142},{60,-152},
          {78,-152}}, color={255,0,255}));
  connect(uStaSet, nexChi.uStaSet)
    annotation (Line(points={{-300,380},{-60,380},{-60,347},{-42,347}},
      color={255,127,0}));
  connect(nexChi.uChiSet, uChiSet)
    annotation (Line(points={{-42,340},{-300,340}}, color={255,0,255}));
  connect(uStaSet, cha.u)
    annotation (Line(points={{-300,380},{-260,380},{-260,360},{-242,360}},
      color={255,127,0}));
  connect(cha.down, lat.u)
    annotation (Line(points={{-218,354},{-200,354},{-200,360},{-182,360}},
      color={255,0,255}));
  connect(uStaSet, disNexCWP.uStaSet)
    annotation (Line(points={{-300,380},{-130,380},{-130,-169},{78,-169}},
      color={255,127,0}));
  connect(uChiSta, disNexCWP.uChiSta)
    annotation (Line(points={{-300,160},{-150,160},{-150,-166},{78,-166}},
      color={255,127,0}));
  connect(dowSta.uChiHeaCon, uChiHeaCon) annotation (Line(points={{38,215},{-110,
          215},{-110,130},{-300,130}},      color={255,0,255}));
  connect(uChiHeaCon, logSwi.u3) annotation (Line(points={{-300,130},{-110,130},
          {-110,-86},{120,-86},{120,-78},{138,-78}}, color={255,0,255}));
  connect(con.y, disHeaCon.uEnaPla) annotation (Line(points={{-138,200},{-120,
          200},{-120,-92},{198,-92}}, color={255,0,255}));
  connect(con.y, conWatPumCon.uEnaPla) annotation (Line(points={{-138,200},{-120,
          200},{-120,-185},{138,-185}},      color={255,0,255}));
  connect(and5.y, and3.u1)
    annotation (Line(points={{82,-120},{118,-120}}, color={255,0,255}));
  connect(and3.y, disHeaCon.uUpsDevSta) annotation (Line(points={{142,-120},{
          160,-120},{160,-96},{198,-96}}, color={255,0,255}));
  connect(lat3.y, and3.u2) annotation (Line(points={{222,-30},{240,-30},{240,-50},
          {90,-50},{90,-128},{118,-128}},        color={255,0,255}));
  connect(lesEquThr.y, and6.u1)
    annotation (Line(points={{-38,-10},{58,-10}}, color={255,0,255}));
  connect(and6.y, and1.u2) annotation (Line(points={{82,-10},{120,-10},{120,12},
          {138,12}}, color={255,0,255}));
  connect(nexChi.yDow, and6.u2) annotation (Line(points={{-18,347},{10,347},{10,
          -18},{58,-18}}, color={255,0,255}));
  connect(and7.y, and5.u2) annotation (Line(points={{-4,-120},{40,-120},{40,-128},
          {58,-128}},       color={255,0,255}));
  connect(lesEquThr1.y, and7.u1)
    annotation (Line(points={{-38,-120},{-28,-120}}, color={255,0,255}));
  connect(nexChi.yDow, and7.u2) annotation (Line(points={{-18,347},{10,347},{10,
          -18},{-32,-18},{-32,-128},{-28,-128}}, color={255,0,255}));
  connect(minChiWatFlo.yChaSet, notInPro.u) annotation (Line(points={{102,-330},
          {110,-330},{110,-350},{118,-350}}, color={255,0,255}));
  connect(notInPro.y, pre.u)
    annotation (Line(points={{142,-350},{158,-350}}, color={255,0,255}));
  connect(con.y, or1.u2) annotation (Line(points={{-138,200},{-120,200},{-120,-358},
          {-62,-358}}, color={255,0,255}));
  connect(lat3.y, or1.u1) annotation (Line(points={{222,-30},{240,-30},{240,-50},
          {-72,-50},{-72,-350},{-62,-350}}, color={255,0,255}));
  connect(or1.y, minChiWatFlo.uUpsDevSta) annotation (Line(points={{-38,-350},{60,
          -350},{60,-315},{78,-315}}, color={255,0,255}));
  connect(or1.y, chiWatMinSet.u2) annotation (Line(points={{-38,-350},{60,-350},
          {60,-300},{198,-300}}, color={255,0,255}));
  connect(lat4.y, chiWatMinSet.u2) annotation (Line(points={{222,-130},{250,-130},
          {250,-142},{60,-142},{60,-300},{198,-300}}, color={255,0,255}));
  connect(lat4.y, minChiWatFlo.uUpsDevSta) annotation (Line(points={{222,-130},{
          250,-130},{250,-142},{60,-142},{60,-315},{78,-315}}, color={255,0,255}));
  connect(staEnd.y, yEndStaTri)
    annotation (Line(points={{262,-370},{300,-370}}, color={255,0,255}));
  connect(edg1.y, staEnd.u2) annotation (Line(points={{222,-350},{230,-350},{230,
          -378},{238,-378}}, color={255,0,255}));
  connect(uPla, disPla.u)
    annotation (Line(points={{-300,-370},{-262,-370}}, color={255,0,255}));
  connect(disPla.y, staEnd.u1)
    annotation (Line(points={{-238,-370},{238,-370}}, color={255,0,255}));
  connect(staEnd.y, lat.clr) annotation (Line(points={{262,-370},{270,-370},{270,
          -390},{-190,-390},{-190,354},{-182,354}}, color={255,0,255}));
  connect(staEnd.y, lat2.clr) annotation (Line(points={{262,-370},{270,-370},{270,
          -390},{-190,-390},{-190,174},{118,174}}, color={255,0,255}));
  connect(staEnd.y, lat3.clr) annotation (Line(points={{262,-370},{270,-370},{270,
          -390},{-190,-390},{-190,-36},{198,-36}}, color={255,0,255}));
  connect(staEnd.y, lat4.clr) annotation (Line(points={{262,-370},{270,-370},{270,
          -390},{-190,-390},{-190,-136},{198,-136}}, color={255,0,255}));
  connect(staEnd.y, dowSta.clr) annotation (Line(points={{262,-370},{270,-370},{
          270,-390},{-190,-390},{-190,222},{38,222}}, color={255,0,255}));
  connect(disChiIsoVal.y1ChiWatIsoVal, y1ChiWatIsoVal) annotation (Line(points={{202,64},
          {260,64},{260,40},{300,40}},          color={255,0,255}));
  connect(disChiIsoVal.yChaChiWatIsoVal, lat3.u) annotation (Line(points={{202,76},
          {240,76},{240,0},{180,0},{180,-30},{198,-30}}, color={255,0,255}));
  connect(uChi, logSwi1.u3) annotation (Line(points={{-300,220},{-200,220},{-200,
          92},{138,92}}, color={255,0,255}));
  connect(dowSta.y1ChiWatIsoVal, logSwi1.u1) annotation (Line(points={{62,218},{
          80,218},{80,108},{138,108}},   color={255,0,255}));
  connect(u1ChiWatIsoValClo, disChiIsoVal.u1ChiWatIsoValClo) annotation (Line(
        points={{-300,40},{-100,40},{-100,69},{178,69}}, color={255,0,255}));
  connect(u1ChiWatIsoValOpe, disChiIsoVal.u1ChiWatIsoValOpe) annotation (Line(
        points={{-300,80},{-100,80},{-100,72},{178,72}}, color={255,0,255}));
  connect(u1ChiWatIsoValClo, dowSta.u1ChiWatIsoValClo) annotation (Line(
        points={{-300,40},{-100,40},{-100,208},{38,208}}, color={255,0,255}));
  connect(u1ChiWatIsoValOpe, dowSta.u1ChiWatIsoValOpe) annotation (Line(
        points={{-300,80},{-100,80},{-100,211},{38,211}}, color={255,0,255}));
  connect(logSwi1.y, chiIsoReq.u1) annotation (Line(points={{162,100},{162,98}},
        color={255,0,255}));
  connect(uChiWatReq, chiIsoReq.u2) annotation (Line(points={{-300,-10},{-200,-10},
          {-200,86},{160,86},{160,94},{162,94}}, color={255,0,255}));
  connect(chiIsoReq.y, disChiIsoVal.uChi) annotation (Line(points={{177,97},{178,
          97},{178,75}}, color={255,0,255}));
  connect(isoValPos.y, yChiWatIsoVal)
    annotation (Line(points={{262,130},{300,130}}, color={0,0,127}));
  connect(disChiIsoVal.yChiWatIsoVal, isoValPos.u3) annotation (Line(points={{202,70},
          {220,70},{220,122},{238,122}},     color={0,0,127}));
  connect(booRep4.y, isoValPos.u2) annotation (Line(points={{62,110},{70,110},{70,
          130},{238,130}}, color={255,0,255}));
  connect(lat2.y, booRep2.u)
    annotation (Line(points={{142,180},{158,180}}, color={255,0,255}));
  connect(booRep2.y, isoValPos1.u2)
    annotation (Line(points={{182,180},{198,180}}, color={255,0,255}));
  connect(dowSta.yChiWatIsoVal, isoValPos1.u3) annotation (Line(points={{62,216},
          {74,216},{74,160},{186,160},{186,172},{198,172}}, color={0,0,127}));
  connect(isoValPos1.y, isoValPos.u1) annotation (Line(points={{222,180},{230,180},
          {230,138},{238,138}}, color={0,0,127}));
  connect(disChiIsoVal.yChiWatIsoVal, isoValPos1.u1) annotation (Line(points={{202,70},
          {220,70},{220,122},{192,122},{192,188},{198,188}},     color={0,0,127}));
  connect(con.y, disNexCWP.uEnaPla) annotation (Line(points={{-138,200},{-120,
          200},{-120,-163},{78,-163}}, color={255,0,255}));
  connect(uEndPro, or2.u1)
    annotation (Line(points={{-300,310},{-102,310}}, color={255,0,255}));
  connect(or2.y, nexChi.endPro) annotation (Line(points={{-78,310},{-60,310},{-60,
          333},{-42,333}}, color={255,0,255}));
  connect(staEnd.y, or2.u2) annotation (Line(points={{262,-370},{270,-370},{270,
          -390},{-190,-390},{-190,302},{-102,302}}, color={255,0,255}));
annotation (
  defaultComponentName="dowProCon",
  Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-280,-400},{280,400}})),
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
          extent={{-10,140},{10,-120}},
          lineColor={200,200,200},
          fillColor={207,207,207},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{0,-120},{-42,-120},{0,-160},{40,-120},{0,-120}},
          lineColor={200,200,200},
          fillColor={207,207,207},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,198},{-58,186}},
          textColor={255,127,0},
          textString="uStaSet"),
        Text(
          extent={{-96,138},{-26,124}},
          textColor={0,0,127},
          textString="yOpeParLoaRatMin",
          visible=need_reduceChillerDemand),
        Text(
          extent={{-96,116},{-60,104}},
          textColor={0,0,127},
          textString="uChiLoa",
          visible=need_reduceChillerDemand),
        Text(
          extent={{-100,96},{-70,84}},
          textColor={255,0,255},
          textString="uChi"),
        Text(
          extent={{-98,76},{-44,62}},
          textColor={0,0,127},
          textString="VChiWat_flow"),
        Text(
          extent={{-100,-64},{-50,-76}},
          textColor={255,0,255},
          textString="uChiWatReq"),
        Text(
          extent={{-98,-82},{-48,-96}},
          textColor={255,0,255},
          textString="uConWatReq"),
        Text(
          extent={{-98,-112},{-44,-128}},
          textColor={255,0,255},
          textString="uChiConIsoVal"),
        Text(
          extent={{-104,-144},{-68,-156}},
          textColor={255,0,255},
          textString="uWSE",
          visible=have_WSE),
        Text(
          extent={{60,198},{100,186}},
          textColor={255,0,255},
          textString="yStaPro"),
        Text(
          extent={{60,158},{96,146}},
          textColor={0,0,127},
          textString="yChiDem",
          visible=need_reduceChillerDemand),
        Text(
          extent={{72,126},{96,114}},
          textColor={255,0,255},
          textString="yChi"),
        Text(
          extent={{36,40},{96,24}},
          textColor={255,0,255},
          textString="y1ChiWatIsoVal"),
        Text(
          extent={{42,8},{96,-4}},
          textColor={255,0,255},
          textString="yTowStaDow"),
        Text(
          extent={{48,-22},{96,-36}},
          textColor={255,0,255},
          textString="yChiHeaCon"),
        Text(
          extent={{58,-62},{96,-74}},
          textColor={255,0,255},
          textString="yLeaPum"),
        Text(
          extent={{20,-104},{100,-114}},
          textColor={0,0,127},
          textString="yDesConWatPumSpe",
          visible=not have_fixSpeConWatPum),
        Text(
          extent={{34,-122},{96,-136}},
          textColor={255,127,0},
          textString="yConWatPumNum"),
        Text(
          extent={{28,-150},{98,-164}},
          textColor={0,0,127},
          textString="yChiWatMinFloSet"),
        Text(
          extent={{40,88},{96,74}},
          textColor={255,0,255},
          textString="yReaDemLim",
          visible=need_reduceChillerDemand),
        Text(
          extent={{-100,178},{-60,166}},
          textColor={255,0,255},
          textString="uChiSet"),
        Text(
          extent={{-100,46},{-58,34}},
          textColor={255,127,0},
          textString="uChiSta"),
        Text(
          extent={{-98,16},{-44,4}},
          textColor={255,0,255},
          textString="uChiHeaCon"),
        Text(
          extent={{50,-180},{98,-194}},
          textColor={255,0,255},
          textString="yEndStaTri"),
        Text(
          extent={{-100,-182},{-70,-194}},
          textColor={255,0,255},
          textString="uPla"),
        Text(
          extent={{-98,-14},{-48,-26}},
          textColor={255,0,255},
          textString="u1ChiWatIsoValOpe",
          visible=have_twoPosEndSwiChiVal and chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition),
        Text(
          extent={{-98,-34},{-48,-46}},
          textColor={255,0,255},
          visible=have_twoPosEndSwiChiVal and chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition,
          textString="u1ChiWatIsoValClo"),
        Text(
          extent={{40,58},{96,44}},
          textColor={0,0,127},
          textString="yChiWatIsoVal",
          visible=chiIsoValTyp == Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating),
        Text(
          extent={{-98,158},{-58,146}},
          textColor={255,0,255},
          textString="uEndPro")}),
Documentation(info="<html>
<p>
Block that controls devices when there is a stage-down command. This sequence is for
water-cooled primary-only parallel chiller plants with headered chilled water pumps
and headered condenser water pumps, or air-cooled primary-only parallel chiller
plants with headered chilled water pumps.
This development is based on ASHRAE Guideline 36-2021,
section 5.20.4.17, which specifies the step-by-step control of
devices during the chiller staging down process.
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
Start the staging down process,
<ul>
<li>
For any stage change during which a smaller chiller is enabled and a larger chiller
is disabled:
<ol type=\"i\">
<li>
Command operating chillers to reduce demand to 75% (<code>chiDemRedFac</code>) of
their current load (<code>uChiLoa</code>) or a percentage equal to current stage
minimum cycling operative partial load ratio <code>yOpeParLoaRatMin</code>, whichever is greater.
Wait until actual demand &lt; 80% of current load up to a maximum of 5 minutes
(<code>holChiDemTim</code>) before proceeding.
</li>
<li>
Slowly change the minimum flow bypass setpoint to the one that includes both
chillers are enabled. After the new setpoint is achieved, wait 1 minute
(<code>aftByPasSetTim</code>) to allow loop being stabilized.
</li>
<li>
Enable head pressure control for the chiller being enabled. Wait 30 seconds (<code>waiTim</code>).
</li>
<li>
Slowly (<code>chaChiWatIsoTim</code>) open the chilled water isolation valve of the smaller
chiller being enabled. The valve timing should be determined in the field.
</li>
<li>
Start the smaller chiller after its chilled water isolation valve is fully open.
</li>
<li>
Wait 5 minutes (<code>proOnTim</code>) for the newly enabled chiller to prove that
it is operating correctly, then shut off the larger chiller and release the
demand limit.
</li>
</ol>
</li>
<li>
If staging down from any other stage, shut off the last stage chiller.
</li>
</ul>
These are implemented in block <code>dowSta</code>. See
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.DownStart\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.DownStart</a>
for more descriptions.
</li>
<li>
When the controller of the chiller being shut off indicates no request for chilled
water flow (<code>uChiWatReq=false</code>), slowly (<code>chaChiWatIsoTim</code>)
close the chiller's chilled water isolation valve to avoid a sudden change in flow
through other operating chillers.
This is implemented in block <code>disChiIsoVal</code>. See
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.CHWIsoVal\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.CHWIsoVal</a>
for more descriptions.
</li>

<li>
When the controller of the chiller being shut off indicates no request for condenser
water flow (<code>uConWatReq=false</code>), disable the chiller's head pressure control
loop.
This is implemented in block <code>disHeaCon</code>. See
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.HeadControl\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.HeadControl</a>
for more descriptions.
</li>

<li>
When the condenser water head pressure control valve is fully closed, shut off
the last lag condenser water pump or change the pump speed to that required of
the new stage.
Block <code>disNexCWP</code> identifies chiller stage for the condenser water pump
control
(<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.EnableCWPump\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.EnableCWPump</a>)
and block <code>conWatPumCon</code> checks if the condenser water pumps have been reset
(<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.CondenserWater.Controller\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.CondenserWater.Controller</a>).
</li>

<li>
Change the chilled water minimum flow setpoint to that appropriate for the new
stage.
The minimum flow setpoint is reset in block <code>minChiWatFlo</code>
(<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.FlowSetpoint\">
Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.FlowSetpoint</a>).
</li>
</ol>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Propagated <code>chiIsoValTyp</code> to <code>dowSta</code> and <code>disChiIsoVal</code>, connected <code>u1ChiWatIsoValOpe</code> and <code>u1ChiWatIsoValClo</code> to <code>dowSta</code>, and held the disabled chiller isolation valve open while <code>uChiWatReq</code> is true.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
September 23, 2019, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end Down;
