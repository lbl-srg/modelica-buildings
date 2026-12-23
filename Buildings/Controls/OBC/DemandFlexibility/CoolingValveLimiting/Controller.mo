within Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting;
block Controller "Controller"

  parameter Integer nAHU(min=1)
    "Number of air handling units";
  parameter Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant zonConVar
    "Zone control variant, from Variant 1 through Variant 4";
  parameter Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Types.PrioritizationCriteria priCri
    "Cooling valve limiting prioritization criteria";
  parameter Real fanSiz[nAHU](each start=0)
    "Fan size; can be in any unit, but a larger value should represent a larger fan"
    annotation (Dialog(enable =priCri == Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Types.PrioritizationCriteria.FanSize));
  parameter Real setChaWaiTim(
    min=0,
    unit="s")
    "Sampling period for the setpoint change";
  parameter Real PBuiRedDifMin(
    final unit="W",
    final start=1,
    final quantity="Power",
    final min=0)
    "Minimum difference between the electricity demand reduction target and the actual reduction"
    annotation (Dialog(enable = zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3
      or zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_4,
      group="Electricity demand parameters"));
  parameter Real PBuiRedTarCon(
    final unit="W",
    final start=0,
    final quantity="Power",
    final min=0)
    "Constant target electricity demand reduction of the building"
    annotation (Dialog(enable = zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3,
      group="Electricity demand parameters"));
  parameter Real PBuiRed_nominal(
    final unit="W",
    final start=1,
    final quantity="Power",
    final min=0)
    "Nominal electricity demand reduction of the building"
    annotation (Dialog(enable = zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3
      or zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_4,
      group="Electricity demand parameters"));
  parameter Real PBuiRedHys(
    final unit="W",
    final start=1,
    final quantity="Power",
    final min=0)=0.05*PBuiRed_nominal
    "Hysteresis for the electricity demand reduction of the building"
    annotation (Dialog(enable = zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3
      or zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_4,
      tab="Advanced", group="Hysteresis"));
  parameter Real delCooValLimShe(
    min=0,
    start=0.1,
    unit="1")
    "Valve position limit change amount for the load-shed mode (positive value)"
    annotation (Dialog(enable=zonConVar <> Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_1,
      group="Valve position limit parameters"));
  parameter Real delCooValLimReb(
    min=0,
    start=0.1,
    unit="1")
    "Valve position limit change amount for the load-rebound mode (positive value)"
    annotation (Dialog(enable=zonConVar <> Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_1,
      group="Valve position limit parameters"));
  parameter Real cooValLimDef[nAHU](
    each final unit="1")
    "Default valve position limit";
  parameter Real cooValLimTarShe[nAHU](
    each final unit="1")
    "Target valve position limit for the load-shed mode";
  parameter Real cooValDel_small(
    final min=0,
    final unit="1")=0.005
    "A small valve position delta, used to reduce the effects of rounding errors when comparing the current valve position limit to the valve position limit bounds"
    annotation (Dialog(tab="Advanced", group="Valve position limit parameters"));

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uQua[nAHU]
    "True if the air handling unit is qualified for cooling valve limiting"
    annotation (Placement(transformation(extent={{-200,120},{-160,160}}),
        iconTransformation(extent={{-140,100},{-100,140}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput PBuiRedTarVar(
    final unit="W",
    final quantity="Power")
    if zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_4
    "Variable target electricity demand reduction of the building"
    annotation (Placement(transformation(extent={{-200,80},{-160,120}}),
        iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput PBuiRed(
    final unit="W",
    final quantity="Power")
    if zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3
      or zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_4
    "Electricity demand reduction of the building (baseline demand minus actual demand)"
    annotation (Placement(transformation(extent={{-200,40},{-160,80}}),
        iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput nSel
    "Number of air handling units to select for prioritization"
    annotation (Placement(transformation(extent={{-200,-40},{-160,0}}),
      iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput cooValPos[nAHU](
    each final unit="1")
    if priCri == Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Types.PrioritizationCriteria.CurrentValvePosition
    "Cooling coil valve position of the air handling unit, used for the prioritization"
    annotation (Placement(transformation(extent={{-200,-80},{-160,-40}}),
        iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput cooValLimCur[nAHU](
    each final unit="1")
    "Current valve position limit"
    annotation (Placement(transformation(extent={{-200,-120},{-160,-80}}),
      iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput demFleMod
    "Demand flexibility mode; 1 = default, 2 = load-shed, 3 = load-rebound"
    annotation (Placement(transformation(extent={{-200,-160},{-160,-120}}),
      iconTransformation(extent={{-140,-140},{-100,-100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput cooValLimCom[nAHU](
    each final unit="1")
    "Commanded valve position limit"
    annotation (Placement(transformation(extent={{160,0},{200,40}}),
        iconTransformation(extent={{100,-20},{140,20}})));
protected
  Buildings.Controls.OBC.DemandFlexibility.Generic.ElectricityDemand eleDem(
    final PBuiRedDifMin=PBuiRedDifMin,
    final PBuiRed_nominal=PBuiRed_nominal,
    final PBuiRedHys=PBuiRedHys) if zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3
     or zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_4
    "Electricity demand check"
    annotation (Placement(transformation(extent={{-100,60},{-80,80}})));
  Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Prioritization pri(
    final nAHU=nAHU,
    final priCri=priCri,
    final fanSiz=fanSiz)
    "Prioritization of the air handling units for cooling valve limiting"
    annotation (Placement(transformation(extent={{40,140},{60,160}})));
  Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.LowerUpperBound lowUppBou(
    final nAHU=nAHU,
    final cooValDel_small=cooValDel_small,
    final cooValLimDef=cooValLimDef,
    final cooValLimTarShe=cooValLimTarShe)
    "Check if the current valve position limit has reached a lower bound or an upper bound"
    annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Adjustment adj[nAHU](
    final delCooValLimShe=fill(delCooValLimShe, nAHU),
    final delCooValLimReb=fill(delCooValLimReb, nAHU),
    final use_mulSteSetCha=fill(zonConVar <> Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_1,nAHU),
    cooValLimDef={cooValLimDef[i] for i in 1:nAHU},
    cooValLimTarShe={cooValLimTarShe[i] for i in 1:nAHU})
    "Valve position limit adjustment"
    annotation (Placement(transformation(extent={{80,-80},{100,-60}})));
  Buildings.Controls.OBC.CDL.Discrete.Sampler samSetCha[nAHU](
    final samplePeriod=fill(setChaWaiTim, nAHU))
    "Sampling block for the setpoint change"
    annotation (Placement(transformation(extent={{120,10},{140,30}})));
  Buildings.Controls.OBC.CDL.Routing.IntegerScalarReplicator repDemFleMod(
    final nout=nAHU)
    "Repeat the demand flexibility mode as a vector"
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator repPBuiShe(
    final nout=nAHU)
    if zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3
      or zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_4
    "Repeat the flag of needing electricity demand shed as a vector"
    annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant conPBuiRedTar(
    final k=PBuiRedTarCon)
    if zonConVar == Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3
    "A constant for the target electricity demand reduction of the building"
    annotation (Placement(transformation(extent={{-140,100},{-120,120}})));
  Buildings.Controls.OBC.CDL.Logical.Not notLowUppBou[nAHU]
    "Check if the current valve position limit has not reached a lower bound or an upper bound"
    annotation (Placement(transformation(extent={{-20,0},{0,20}})));
  Buildings.Controls.OBC.CDL.Logical.Not notQua[nAHU]
    "Disqualification flag for the prioritization"
    annotation (Placement(transformation(extent={{-20,140},{0,160}})));
  Buildings.Controls.OBC.CDL.Logical.And andQuaPBuiShe[nAHU]
    "Air handling unit is qualified, and the building needs electricity demand shed"
    annotation (Placement(transformation(extent={{-20,100},{0,120}})));
  Buildings.Controls.OBC.CDL.Logical.And andQuaPri[nAHU]
    "Air handling unit is qualified and prioritized, and the building needs electricity demand shed"
    annotation (Placement(transformation(extent={{20,100},{40,120}})));
  Buildings.Controls.OBC.CDL.Logical.And andAll[nAHU]
    "All conditions are satisfied for an air handling unit to be enabled for valve position limit change"
    annotation (Placement(transformation(extent={{60,100},{80,120}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant conNotEleDem[nAHU](
    final k=fill(true, nAHU))
    if zonConVar <> Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_3
      and zonConVar <> Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_4
    "When the electricity demand check is disabled, output true in place of the electricity demand check logic"
    annotation (Placement(transformation(extent={{-100,100},{-80,120}})));
equation
  connect(PBuiRedTarVar, eleDem.PBuiRedTar)
    annotation (Line(points={{-180,100},{-146,100},{-146,90},{-110,90},
          {-110,76},{-102,76}},
      color={0,0,127}));
  connect(PBuiRed, eleDem.PBuiRed) annotation (Line(points={{-180,60},{-110,60},
          {-110,64},{-102,64}},color={0,0,127}));
  connect(demFleMod, lowUppBou.demFleMod)
    annotation (Line(points={{-180,-140},{-130,-140},{-130,18},{-62,18}},
      color={255,127,0}));
  connect(cooValLimCur, lowUppBou.cooValLimCur)
    annotation (Line(points={{-180,-100},{-110,-100},{-110,12},{-62,12}},
      color={0,0,127}));
  connect(samSetCha.y, cooValLimCom)
    annotation (Line(points={{142,20},{180,20}}, color={0,0,127}));
  connect(demFleMod, repDemFleMod.u)
    annotation (Line(points={{-180,-140},{-130,-140},{-130,-30},{-62,-30}},
      color={255,127,0}));
  connect(repDemFleMod.y, adj.demFleMod) annotation (Line(points={{-38,-30},{40,
          -30},{40,-62},{78,-62}}, color={255,127,0}));
  connect(cooValLimCur, adj.cooValLimCur)
    annotation (Line(points={{-180,-100},{-110,-100},{-110,-70},{78,-70}},
      color={0,0,127}));
  connect(eleDem.need_PBuiShe, repPBuiShe.u)
    annotation (Line(points={{-78,70},{-62,70}}, color={255,0,255}));
  connect(lowUppBou.reach_lowUppBou, notLowUppBou.u)
    annotation (Line(points={{-38,10},{-22,10}}, color={255,0,255}));
  connect(uQua, andQuaPBuiShe.u1) annotation (Line(points={{-180,140},{-40,140},
          {-40,110},{-22,110}}, color={255,0,255}));
  connect(uQua, notQua.u) annotation (Line(points={{-180,140},{-40,140},{-40,
          150},{-22,150}},
                      color={255,0,255}));
  connect(notQua.y, pri.disFla)
    annotation (Line(points={{2,150},{10,150},{10,156},{38,156}},
      color={255,0,255}));
  connect(cooValPos, pri.cooValPos)
    annotation (Line(points={{-180,-60},{10,-60},{10,140},{20,140},{20,150},
          {38,150}},
      color={0,0,127}));
  connect(nSel, pri.nSel)
    annotation (Line(points={{-180,-20},{-150,-20},{-150,130},{30,130},
          {30,144},{38,144}},
      color={255,127,0}));
  connect(repPBuiShe.y, andQuaPBuiShe.u2) annotation (Line(points={{-38,70},{-30,
          70},{-30,102},{-22,102}}, color={255,0,255}));
  connect(andQuaPBuiShe.y, andQuaPri.u1)
    annotation (Line(points={{2,110},{18,110}}, color={255,0,255}));
  connect(pri.yEna, andQuaPri.u2)
    annotation (Line(points={{62,150},{100,150},{100,90},{14,90},{14,102},
          {18,102}},
      color={255,0,255}));
  connect(andQuaPri.y, andAll.u1)
    annotation (Line(points={{42,110},{58,110}}, color={255,0,255}));
  connect(notLowUppBou.y, andAll.u2)
    annotation (Line(points={{2,10},{50,10},{50,102},{58,102}},
      color={255,0,255}));
  connect(andAll.y, adj.uEna)
    annotation (Line(points={{82,110},{90,110},{90,40},{60,40},{60,-66},
          {78,-66}},
      color={255,0,255}));
  connect(adj.cooValLimCom, samSetCha.u) annotation (Line(points={{102,-70},{110,
          -70},{110,20},{118,20}}, color={0,0,127}));
  connect(conPBuiRedTar.y, eleDem.PBuiRedTar) annotation (Line(points={{-118,110},
          {-110,110},{-110,76},{-102,76}}, color={0,0,127}));
  connect(conNotEleDem.y, andQuaPBuiShe.u2) annotation (Line(points={{-78,110},{
          -60,110},{-60,102},{-22,102}}, color={255,0,255}));
  annotation (defaultComponentName="con",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-160},{100,160}},
    grid={2,2}), graphics={Rectangle(
      extent={{-100,-160},{100,160}},
      lineColor={0,0,0},
      fillColor={255,255,255},
      fillPattern=FillPattern.Solid), Text(
      extent={{-100,200},{100,160}},
      textColor={0,0,255},
          textString="%name")}), Diagram(
    coordinateSystem(preserveAspectRatio=false,
    grid={2,2},
        extent={{-160,-160},{160,160}})),
    Documentation(revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang and Liam Cochrane:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This block performs valve position limit change for all air handling
units in a building. This block first checks whether an air handling
unit is enabled for the valve position limit change, then executes the
valve position limit change operation by outputting new valve position limits.
</p>
<h4>Parameter Definitions</h4>
<p>
The control variant parameter <code>zonConVar</code> in this block can have <i>4</i>
different values based on enumeration, from Variant <i>1</i> through Variant
<i>4</i>. Refer to the documentation of
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant\">
Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant</a>
for more information on these <i>4</i> variants.
</p>
<p>
The demand flexibility mode input <code>demFleMod</code> can be: <i>1</i>
(default mode), <i>2</i> (load-shed mode), or <i>3</i> (load-rebound mode).
</p>
<p>
The input variable <code>cooValLimCur</code> is the current valve position
limit, and the output variable <code>cooValLimCom</code> is the commanded
valve position limit.
</p>
<p>
The prioritization criterion parameter <code>priCri</code> can be
<code>CurrentValvePosition</code> or <code>FanSize</code>. Refer to the documentation of
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Types.PrioritizationCriteria\">
Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Types.PrioritizationCriteria</a>
for more information. The parameter <code>fanSiz</code> is only used when
<code>priCri = PrioritizationCriteria.FanSize</code>, and the input
<code>cooValPos</code> is only present when
<code>priCri = PrioritizationCriteria.CurrentValvePosition</code>.
</p>
<h4>Air Handling Unit Enablement</h4>
<p>
This block checks whether each air handling unit is enabled for the valve
position limit change. There are <i>4</i> conditions to check, as follows:
</p>
<ol>
<li>
The input variable <code>uQua = true</code> for the air handling unit, which
means that the unit is qualified for cooling valve limiting based on certain
qualification rules. An example of these qualification rules is represented by the
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Qualification\">
Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Qualification</a>
block, where users have the option to feed the output of this block externally to
the input variable <code>uQua</code>.
</li>
<li>
The building, where the air handling unit is located, has not reached an electricity
demand reduction goal. Specific logic of this electricity demand check is represented by
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.Generic.ElectricityDemand\">
Buildings.Controls.OBC.DemandFlexibility.Generic.ElectricityDemand</a>.
</li>
<li>
The air handling unit is prioritized for cooling valve limiting by the
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Prioritization\">
Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Prioritization</a>
block. Note that unlike the
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Controller\">
Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Controller</a>,
where all qualified chillers can go through the setpoint change, an air
handling unit needs to be both qualified and prioritized before it can go
through the valve position limit change. Air handling units that are not
qualified, i.e., <code>uQua = false</code>, are excluded from the
prioritization. The number of air handling units to be prioritized is
specified by the input variable <code>nSel</code>.
</li>
<li>
<code>cooValLimCur</code> has not reached a lower bound or an upper bound. Specific
logic of this lower or upper bound check is represented by
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.LowerUpperBound\">
Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.LowerUpperBound</a>.
Note that different air handling units can have different lower bounds or upper bounds.
</li>
</ol>
<p>
All <i>4</i> conditions need to be met for an air handling unit to be enabled
for the valve position limit change. If <code>zonConVar</code> has a value of
Variant <i>1</i> or Variant <i>2</i>, Condition <i>2</i> is not used, thus the
remaining <i>3</i> conditions need to be met for the valve position limit
change enablement.
</p>
<h4>Valve Position Limit Adjustment</h4>
<p>
For all air handling units that are enabled for the valve position limit change,
this block takes the input variable <code>cooValLimCur</code>, executes the
valve position limit change, and outputs the new valve position limit
<code>cooValLimCom</code>. The valve position limit change operation is executed
every <code>setChaWaiTim</code> seconds. Refer to the
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Adjustment\">
Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Adjustment</a>
block for more detailed description.
</p>
<p>
Note that the valve position limit change execution for each air handling unit
is independent, meaning that if different air handling units are enabled for
the valve position limit change at different times, the valve position limits
will be different for different air handling units.
</p>
<p>
Also note that if <code>zonConVar</code> has a value of Variant <i>1</i>, the
multiple-step setpoint change flag parameter <code>use_mulSteSetCha</code> within
the
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Adjustment\">
Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Adjustment</a>
block will be <code>false</code>. Otherwise, <code>use_mulSteSetCha</code> will be
<code>true</code>.
</p>
</html>"));
end Controller;
