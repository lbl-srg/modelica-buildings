within Buildings.Templates.Plants.Controls.PolyvalentHeatPumps;
block ModeAlternation
  "SHC and single mode alternation"
  parameter Integer nPhp(final min=1)
    "Number of polyvalent HP"
    annotation(Evaluate=true);
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uIdxSor[nPhp]
    "Indices of units sorted by increasing runtime"
    annotation(Placement(transformation(extent={{-200,-160},{-160,-120}}),
      iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput nHea
    "Number of units to be staged in heating mode"
    annotation(Placement(transformation(extent={{-200,120},{-160,160}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput nCoo
    "Number of units to be staged in cooling mode"
    annotation(Placement(transformation(extent={{-200,80},{-160,120}}),
      iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput nShc
    "Number of units to be staged in SHC mode"
    annotation(Placement(transformation(extent={{-200,40},{-160,80}}),
      iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1Hea[nPhp]
    "Enable command of each unit in heating mode, indexed by unit"
    annotation(Placement(transformation(extent={{-200,0},{-160,40}}),
      iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1Coo[nPhp]
    "Enable command of each unit in cooling mode, indexed by unit"
    annotation(Placement(transformation(extent={{-200,-80},{-160,-40}}),
      iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1Shc[nPhp]
    "Enable command of each unit in SHC mode, indexed by unit"
    annotation(Placement(transformation(extent={{-200,-120},{-160,-80}}),
      iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerOutput yIdxSorHea[nPhp](
    start=1:nPhp)
    "Staging order for the heating enable logic"
    annotation(Placement(transformation(extent={{160,120},{200,160}}),
      iconTransformation(extent={{100,60},{140,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerOutput yIdxSorCoo[nPhp](
    start=1:nPhp)
    "Staging order for the cooling enable logic"
    annotation(Placement(transformation(extent={{160,80},{200,120}}),
      iconTransformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerOutput yIdxSorShc[nPhp](
    start=1:nPhp)
    "Staging order for the SHC enable logic"
    annotation(Placement(transformation(extent={{160,0},{200,40}}),
      iconTransformation(extent={{100,-100},{140,-60}})));
  Buildings.Controls.OBC.CDL.Integers.Change chaHea
    "Detect a change in the number of units staged in heating mode"
    annotation(Placement(transformation(extent={{-140,130},{-120,150}})));
  Buildings.Controls.OBC.CDL.Integers.Change chaCoo
    "Detect a change in the number of units staged in cooling mode"
    annotation(Placement(transformation(extent={{-140,90},{-120,110}})));
  Buildings.Controls.OBC.CDL.Integers.Change chaShc
    "Detect a change in the number of units staged in SHC mode"
    annotation(Placement(transformation(extent={{-140,50},{-120,70}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator repHea(
    final nout=nPhp)
    "Replicate heating count increase to all units"
    annotation(Placement(transformation(extent={{-100,130},{-80,150}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator repCoo(
    final nout=nPhp)
    "Replicate cooling count increase to all units"
    annotation(Placement(transformation(extent={{-100,90},{-80,110}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator repShc(
    final nout=nPhp)
    "Replicate SHC count decrease to all units"
    annotation(Placement(transformation(extent={{-100,50},{-80,70}})));
  Buildings.Controls.OBC.CDL.Logical.And andHea[nPhp]
    "True at a switch from SHC to heating-only mode"
    annotation(Placement(transformation(extent={{-40,130},{-20,150}})));
  Buildings.Controls.OBC.CDL.Logical.And andCoo[nPhp]
    "True at a switch from SHC to cooling-only mode"
    annotation(Placement(transformation(extent={{-40,90},{-20,110}})));
  Buildings.Controls.OBC.CDL.Logical.Or orSin[nPhp]
    "Units enabled in heating or cooling mode"
    annotation(Placement(transformation(extent={{-140,10},{-120,30}})));
  Buildings.Controls.OBC.CDL.Logical.Pre preHea[nPhp]
    "Enable command of each unit in heating mode prior to stage transition"
    annotation(Placement(transformation(extent={{-140,-30},{-120,-10}})));
  Buildings.Controls.OBC.CDL.Logical.Pre preCoo[nPhp]
    "Enable command of each unit in cooling mode prior to stage transition"
    annotation(Placement(transformation(extent={{-140,-70},{-120,-50}})));
  Buildings.Controls.OBC.CDL.Logical.Pre preShc[nPhp]
    "Enable command of each unit in SHC mode prior to stage transition"
    annotation(Placement(transformation(extent={{-140,-110},{-120,-90}})));
  Buildings.Templates.Plants.Controls.StagingRotation.BaseClasses.RemoveFromStagingOrder remHeaRes(
    final nUni=nPhp)
    "Heating order at SHC-to-heating switch: remove units previously enabled in cooling mode"
    annotation(Placement(transformation(extent={{-92,-70},{-72,-50}})));
  Buildings.Templates.Plants.Controls.StagingRotation.BaseClasses.RemoveFromStagingOrder remHeaSwi(
    final nUni=nPhp)
    "Restrictive heating order: also remove units previously enabled in SHC mode"
    annotation(Placement(transformation(extent={{-40,-90},{-20,-70}})));
  Buildings.Templates.Plants.Controls.StagingRotation.BaseClasses.RemoveFromStagingOrder remCooRes(
    final nUni=nPhp)
    "Cooling order at SHC-to-cooling switch: remove units previously enabled in heating mode"
    annotation(Placement(transformation(extent={{-92,-30},{-72,-10}})));
  Buildings.Templates.Plants.Controls.StagingRotation.BaseClasses.RemoveFromStagingOrder remCooSwi(
    final nUni=nPhp)
    "Restrictive cooling order: also remove units previously enabled in SHC mode"
    annotation(Placement(transformation(extent={{-40,-50},{-20,-30}})));
  Buildings.Templates.Plants.Controls.StagingRotation.BaseClasses.RemoveFromStagingOrder remShc(
    final nUni=nPhp)
    "SHC order: prioritize units previously in SHC and remove units enabled in heating or cooling mode"
    annotation(Placement(transformation(extent={{-40,10},{-20,30}})));
  Buildings.Controls.OBC.CDL.Integers.Switch swiHea[nPhp]
    "Apply SHC-to-heating switch order when nHea increases and nShc decreases, restrictive order otherwise"
    annotation(Placement(transformation(extent={{100,130},{120,150}})));
  Buildings.Controls.OBC.CDL.Integers.Switch swiCoo[nPhp]
    "Apply SHC-to-cooling switch order when nCoo increases and nShc decreases, restrictive order otherwise"
    annotation(Placement(transformation(extent={{30,90},{50,110}})));
protected
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant posRea[nPhp](
    final k={i for i in 1:nPhp})
    "Position indices within runtime staging order"
    annotation(Placement(transformation(extent={{-150,-150},{-130,-130}})));
  Buildings.Controls.OBC.CDL.Routing.IntegerVectorReplicator repIdx(
    final nin=nPhp,
    final nout=nPhp)
    "Replicate sorted unit indices"
    annotation(Placement(transformation(extent={{-124,-150},{-104,-130}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanVectorReplicator repPriHea(
    final nin=nPhp,
    final nout=nPhp)
    "Replicate previous heating flags"
    annotation(Placement(transformation(extent={{-98,-150},{-78,-130}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanExtractor extPriHea[nPhp](
    each final nin=nPhp)
    "Extract previous heating flag at each runtime position"
    annotation(Placement(transformation(extent={{-72,-150},{-52,-130}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal penPriHea[nPhp](
    each final realTrue=0,
    each final realFalse=nPhp)
    "Penalty for units not previously in heating-only mode"
    annotation(Placement(transformation(extent={{-46,-150},{-26,-130}})));
  Buildings.Controls.OBC.CDL.Reals.Add scoPriHea[nPhp]
    "Priority score for heating-only mode"
    annotation(Placement(transformation(extent={{-20,-150},{0,-130}})));
  Buildings.Controls.OBC.CDL.Reals.Sort sorPriHea(
    final nin=nPhp,
    final ascending=true)
    "Sort positions with existing heating-only units first"
    annotation(Placement(transformation(extent={{6,-150},{26,-130}})));
  Buildings.Controls.OBC.CDL.Routing.IntegerExtractor extOrdHea[nPhp](
    each final nin=nPhp)
    "Runtime order with existing heating-only units prioritized"
    annotation(Placement(transformation(extent={{32,-150},{52,-130}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanVectorReplicator repPriCoo(
    final nin=nPhp,
    final nout=nPhp)
    "Replicate previous cooling flags"
    annotation(Placement(transformation(extent={{58,-150},{78,-130}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanExtractor extPriCoo[nPhp](
    each final nin=nPhp)
    "Extract previous cooling flag at each runtime position"
    annotation(Placement(transformation(extent={{84,-150},{104,-130}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal penPriCoo[nPhp](
    each final realTrue=0,
    each final realFalse=nPhp)
    "Penalty for units not previously in cooling-only mode"
    annotation(Placement(transformation(extent={{110,-150},{130,-130}})));
  Buildings.Controls.OBC.CDL.Reals.Add scoPriCoo[nPhp]
    "Priority score for cooling-only mode"
    annotation(Placement(transformation(extent={{136,-150},{156,-130}})));
  Buildings.Controls.OBC.CDL.Reals.Sort sorPriCoo(
    final nin=nPhp,
    final ascending=true)
    "Sort positions with existing cooling-only units first"
    annotation(Placement(transformation(extent={{6,-124},{26,-104}})));
  Buildings.Controls.OBC.CDL.Routing.IntegerExtractor extOrdCoo[nPhp](
    each final nin=nPhp)
    "Runtime order with existing cooling-only units prioritized"
    annotation(Placement(transformation(extent={{32,-124},{52,-104}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanVectorReplicator repPriShc(
    final nin=nPhp,
    final nout=nPhp)
    "Replicate previous SHC flags"
    annotation(Placement(transformation(extent={{58,-124},{78,-104}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanExtractor extPriShc[nPhp](
    each final nin=nPhp)
    "Extract previous SHC flag at each runtime position"
    annotation(Placement(transformation(extent={{84,-124},{104,-104}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal penPriShc[nPhp](
    each final realTrue=0,
    each final realFalse=nPhp)
    "Penalty for units not previously in SHC mode"
    annotation(Placement(transformation(extent={{110,-124},{130,-104}})));
  Buildings.Controls.OBC.CDL.Reals.Add scoPriShc[nPhp]
    "Priority score for SHC mode"
    annotation(Placement(transformation(extent={{136,-124},{156,-104}})));
  Buildings.Controls.OBC.CDL.Reals.Sort sorPriShc(
    final nin=nPhp,
    final ascending=true)
    "Sort positions with existing SHC units first"
    annotation(Placement(transformation(extent={{6,-98},{26,-78}})));
  Buildings.Controls.OBC.CDL.Routing.IntegerExtractor extOrdShc[nPhp](
    each final nin=nPhp)
    "Runtime order with existing SHC units prioritized"
    annotation(Placement(transformation(extent={{32,-98},{52,-78}})));
equation
  connect(nHea, chaHea.u)
    annotation(Line(points={{-180,140},{-142,140}},
      color={255,127,0}));
  connect(nCoo, chaCoo.u)
    annotation(Line(points={{-180,100},{-142,100}},
      color={255,127,0}));
  connect(nShc, chaShc.u)
    annotation(Line(points={{-180,60},{-142,60}},
      color={255,127,0}));
  connect(chaHea.up, repHea.u)
    annotation(Line(points={{-118,146},{-102,146},{-102,140}},
      color={255,0,255}));
  connect(chaCoo.up, repCoo.u)
    annotation(Line(points={{-118,106},{-102,106},{-102,100}},
      color={255,0,255}));
  connect(chaShc.down, repShc.u)
    annotation(Line(points={{-118,54},{-102,54},{-102,60}},
      color={255,0,255}));
  connect(repHea.y, andHea.u1)
    annotation(Line(points={{-78,140},{-42,140}},
      color={255,0,255}));
  connect(repShc.y, andHea.u2)
    annotation(Line(points={{-78,60},{-60,60},{-60,132},{-42,132}},
      color={255,0,255}));
  connect(repCoo.y, andCoo.u1)
    annotation(Line(points={{-78,100},{-42,100}},
      color={255,0,255}));
  connect(repShc.y, andCoo.u2)
    annotation(Line(points={{-78,60},{-60,60},{-60,92},{-42,92}},
      color={255,0,255}));
  connect(u1Hea, preHea.u)
    annotation(Line(points={{-180,20},{-154,20},{-154,-20},{-142,-20}},
      color={255,0,255}));
  connect(u1Coo, preCoo.u)
    annotation(Line(points={{-180,-60},{-142,-60}},
      color={255,0,255}));
  connect(u1Shc, preShc.u)
    annotation(Line(points={{-180,-100},{-142,-100}},
      color={255,0,255}));
  connect(u1Hea, orSin.u1)
    annotation(Line(points={{-180,20},{-142,20}},
      color={255,0,255}));
  connect(u1Coo, orSin.u2)
    annotation(Line(points={{-180,-60},{-150,-60},{-150,12},{-142,12}},
      color={255,0,255}));
  connect(uIdxSor, repIdx.u)
    annotation(Line(points={{-180,-140},{-126,-140}},
      color={255,127,0}));
  connect(preHea.y, repPriHea.u)
    annotation(Line(points={{-118,-20},{-106,-20},{-106,-140},{-100,-140}},
      color={255,0,255}));
  connect(repPriHea.y, extPriHea.u)
    annotation(Line(points={{-76,-140},{-74,-140}},
      color={255,0,255}));
  connect(uIdxSor, extPriHea.index)
    annotation(Line(points={{-180,-140},{-62,-140},{-62,-152}},
      color={255,127,0}));
  connect(extPriHea.y, penPriHea.u)
    annotation(Line(points={{-50,-140},{-48,-140}},
      color={255,0,255}));
  connect(posRea.y, scoPriHea.u1)
    annotation(Line(points={{-128,-140},{-22,-140},{-22,-134}},
      color={0,0,127}));
  connect(penPriHea.y, scoPriHea.u2)
    annotation(Line(points={{-24,-140},{-22,-140},{-22,-146}},
      color={0,0,127}));
  connect(scoPriHea.y, sorPriHea.u)
    annotation(Line(points={{2,-140},{4,-140}},
      color={0,0,127}));
  connect(repIdx.y, extOrdHea.u)
    annotation(Line(points={{-102,-140},{30,-140}},
      color={255,127,0}));
  connect(sorPriHea.yIdx, extOrdHea.index)
    annotation(Line(points={{28,-146},{42,-146},{42,-152}},
      color={255,127,0}));
  connect(preCoo.y, repPriCoo.u)
    annotation(Line(points={{-118,-60},{56,-60},{56,-140}},
      color={255,0,255}));
  connect(repPriCoo.y, extPriCoo.u)
    annotation(Line(points={{80,-140},{82,-140}},
      color={255,0,255}));
  connect(uIdxSor, extPriCoo.index)
    annotation(Line(points={{-180,-140},{94,-140},{94,-152}},
      color={255,127,0}));
  connect(extPriCoo.y, penPriCoo.u)
    annotation(Line(points={{106,-140},{108,-140}},
      color={255,0,255}));
  connect(posRea.y, scoPriCoo.u1)
    annotation(Line(points={{-128,-140},{134,-140},{134,-134}},
      color={0,0,127}));
  connect(penPriCoo.y, scoPriCoo.u2)
    annotation(Line(points={{132,-140},{134,-140},{134,-146}},
      color={0,0,127}));
  connect(scoPriCoo.y, sorPriCoo.u)
    annotation(Line(points={{158,-140},{160,-140},{160,-114},{4,-114}},
      color={0,0,127}));
  connect(repIdx.y, extOrdCoo.u)
    annotation(Line(points={{-102,-140},{30,-140},{30,-114}},
      color={255,127,0}));
  connect(sorPriCoo.yIdx, extOrdCoo.index)
    annotation(Line(points={{28,-120},{42,-120},{42,-126}},
      color={255,127,0}));
  connect(preShc.y, repPriShc.u)
    annotation(Line(points={{-118,-100},{56,-100},{56,-114}},
      color={255,0,255}));
  connect(repPriShc.y, extPriShc.u)
    annotation(Line(points={{80,-114},{82,-114}},
      color={255,0,255}));
  connect(uIdxSor, extPriShc.index)
    annotation(Line(points={{-180,-140},{94,-140},{94,-126}},
      color={255,127,0}));
  connect(extPriShc.y, penPriShc.u)
    annotation(Line(points={{106,-114},{108,-114}},
      color={255,0,255}));
  connect(posRea.y, scoPriShc.u1)
    annotation(Line(points={{-128,-140},{134,-140},{134,-108}},
      color={0,0,127}));
  connect(penPriShc.y, scoPriShc.u2)
    annotation(Line(points={{132,-114},{134,-114},{134,-120}},
      color={0,0,127}));
  connect(scoPriShc.y, sorPriShc.u)
    annotation(Line(points={{158,-114},{160,-114},{160,-88},{4,-88}},
      color={0,0,127}));
  connect(repIdx.y, extOrdShc.u)
    annotation(Line(points={{-102,-140},{30,-140},{30,-88}},
      color={255,127,0}));
  connect(sorPriShc.yIdx, extOrdShc.index)
    annotation(Line(points={{28,-94},{42,-94},{42,-100}},
      color={255,127,0}));
  connect(extOrdHea.y, remHeaRes.uIdxSor)
    annotation(Line(points={{54,-140},{-100,-140},{-100,-54},{-94,-54}},
      color={255,127,0}));
  connect(preCoo.y, remHeaRes.u1)
    annotation(Line(points={{-118,-60},{-110,-60},{-110,-66},{-94,-66}},
      color={255,0,255}));
  connect(remHeaRes.yIdxSor, remHeaSwi.uIdxSor)
    annotation(Line(points={{-70,-60},{-50,-60},{-50,-74},{-42,-74}},
      color={255,127,0}));
  connect(preShc.y, remHeaSwi.u1)
    annotation(Line(points={{-118,-100},{-50,-100},{-50,-86},{-42,-86}},
      color={255,0,255}));
  connect(extOrdCoo.y, remCooRes.uIdxSor)
    annotation(Line(points={{54,-114},{-100,-114},{-100,-14},{-94,-14}},
      color={255,127,0}));
  connect(preHea.y, remCooRes.u1)
    annotation(Line(points={{-118,-20},{-110,-20},{-110,-26},{-94,-26}},
      color={255,0,255}));
  connect(remCooRes.yIdxSor, remCooSwi.uIdxSor)
    annotation(Line(points={{-70,-20},{-50,-20},{-50,-34},{-42,-34}},
      color={255,127,0}));
  connect(preShc.y, remCooSwi.u1)
    annotation(Line(points={{-118,-100},{-60,-100},{-60,-46},{-42,-46}},
      color={255,0,255}));
  connect(extOrdShc.y, remShc.uIdxSor)
    annotation(Line(points={{54,-88},{-100,-88},{-100,26},{-42,26}},
      color={255,127,0}));
  connect(orSin.y, remShc.u1)
    annotation(Line(points={{-118,20},{-60,20},{-60,14},{-42,14}},
      color={255,0,255}));
  connect(remHeaRes.yIdxSor, swiHea.u1)
    annotation(Line(points={{-70,-60},{80,-60},{80,148},{98,148}},
      color={255,127,0}));
  connect(andHea.y, swiHea.u2)
    annotation(Line(points={{-18,140},{98,140}},
      color={255,0,255}));
  connect(remHeaSwi.yIdxSor, swiHea.u3)
    annotation(Line(points={{-18,-80},{60,-80},{60,132},{98,132}},
      color={255,127,0}));
  connect(remCooRes.yIdxSor, swiCoo.u1)
    annotation(Line(points={{-70,-20},{0,-20},{0,108},{28,108}},
      color={255,127,0}));
  connect(andCoo.y, swiCoo.u2)
    annotation(Line(points={{-18,100},{28,100}},
      color={255,0,255}));
  connect(remCooSwi.yIdxSor, swiCoo.u3)
    annotation(Line(points={{-18,-40},{20,-40},{20,92},{28,92}},
      color={255,127,0}));
  connect(swiHea.y, yIdxSorHea)
    annotation(Line(points={{122,140},{180,140}},
      color={255,127,0}));
  connect(swiCoo.y, yIdxSorCoo)
    annotation(Line(points={{52,100},{180,100}},
      color={255,127,0}));
  connect(remShc.yIdxSor, yIdxSorShc)
    annotation(Line(points={{-18,20},{180,20}},
      color={255,127,0}));
annotation(defaultComponentName="selModPhp",
  Icon(coordinateSystem(preserveAspectRatio=false),
    graphics={Rectangle(extent={{-100,100},{100,-100}},
      lineColor={0,0,0},
      fillColor={255,255,255},
      fillPattern=FillPattern.Solid),
    Text(extent={{-150,150},{150,110}},
      textString="%name",
      textColor={0,0,255})}),
  Diagram(coordinateSystem(preserveAspectRatio=false,
    extent={{-160,-160},{160,160}})),
  Documentation(
    info="<html>
<h5>Heating-only</h5>
<p>
  Within each candidate group, units previously enabled in heating-only mode
  are prioritized ahead of other units while preserving runtime order. When a
  stage transition increases the number of staged units in heating-only mode
  and decreases the number of staged units in SHC mode, the units previously
  enabled in cooling-only mode are removed from the staging order for the
  heating enable logic. Existing heating-only units are therefore retained and
  a unit switches from SHC mode to heating-only mode.
</p>
<p>
  At any other time, including switches from heating-only mode to SHC mode, the
  units previously enabled in cooling-only or SHC mode are removed from the
  staging order for the heating enable logic. The heating enable logic can thus
  only disable a unit previously enabled in heating-only mode, or enable a unit
  previously disabled.
</p>
<h5>Cooling-only</h5>
<p>
  Within each candidate group, units previously enabled in cooling-only mode
  are prioritized ahead of other units while preserving runtime order. When a
  stage transition increases the number of staged units in cooling-only mode
  and decreases the number of staged units in SHC mode, the units previously
  enabled in heating-only mode are removed from the staging order for the
  cooling enable logic. Existing cooling-only units are therefore retained and
  a unit switches from SHC mode to cooling-only mode.
</p>
<p>
  At any other time, including switches from cooling-only mode to SHC mode, the
  units previously enabled in heating-only or SHC mode are removed from the
  staging order for the cooling enable logic. The cooling enable logic can thus
  only disable a unit previously enabled in cooling-only mode, or enable a unit
  previously disabled.
</p>
<h5>SHC</h5>
<p>
  At any time, units previously enabled in SHC mode are prioritized ahead of
  other units while preserving runtime order, and the units currently enabled
  in heating-only or cooling-only mode are removed from the staging order for
  the SHC enable logic. Running SHC units are therefore retained during
  single-mode stage-downs, and the SHC enable logic cannot disable a unit that
  has been enabled in heating-only or cooling-only mode.
</p>
<h4>Details</h4>
<h5>Staging logic requirement</h5>
<p>
  The alternation logic in this block assumes that stage transitions are
  elementary in terms of staged unit counts: either the number of staged units
  changes by one in exactly one operating mode &ndash; a unit is staged on or
  off &ndash; or the number of staged units decreases by one in one operating
  mode and increases by one in another operating mode &ndash; a mode switch at
  plant level, which the enable logics may realize with two distinct units.
  The staging logic shall preclude any other transition. Under this
  assumption, a simultaneous change in the number of staged units in a single
  mode and in SHC mode identifies without ambiguity a mode switch between that
  mode and SHC mode.
</p>
<h5>Resolution order</h5>
<p>
  The heating and cooling enable logics resolve against the unit assignment
  <i>prior to the stage transition</i>, whereas the SHC enable logic resolves
  against the resulting heating and cooling enable commands. This establishes
  the resolution order between the three logics: at a transition where a unit
  switches between a single mode and SHC mode, the unit claimed by the heating
  or cooling enable logic is removed from the staging order for the SHC enable
  logic at the same time instant.
</p>
<p>
  Note that a unit switching from SHC mode to a single mode, or conversely, is
  not subject to the minimum off-time required by
  <a href=\"modelica://Buildings.Templates.Plants.Controls.HeatPumps.Subsequences.EquipmentAvailability\">
    Buildings.Templates.Plants.Controls.HeatPumps.Subsequences.EquipmentAvailability</a>
  for the alternation between heating-only and cooling-only mode.
</p>
</html>",
    revisions="<html>
<ul>
  <li>
    December 9, 2026, by Michael Wetter:<br/>
    Prioritized units already operating in each mode and restricted <code>andHea</code> and <code>andCoo</code> to SHC-to-single-mode transitions so running SHC and single-mode units are not hot-swapped.<br/>
    This is for
    <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
  </li>
  <li>
    July 10, 2026, by Antoine Gautier:<br />
    First implementation.<br />
    This is for
    <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4512\">#4512</a>.
  </li>
</ul>
</html>"));
end ModeAlternation;
