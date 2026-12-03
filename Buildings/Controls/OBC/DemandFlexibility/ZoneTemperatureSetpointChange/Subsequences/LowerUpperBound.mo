within Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Subsequences;
block LowerUpperBound
  "Check whether the zone temperature setpoints have reached lower or upper bounds"

  parameter Real dTSheThr(
    min=0,
    unit="K",
    displayUnit="K")
    "Threshold of temperature difference to trigger setpoint change during the load-shed mode (positive value)"
    annotation (Dialog(group="Temperature setpoint parameters"));
  parameter Real dT_small(
    min=0,
    unit="K",
    displayUnit="K")=0.1
    "A small temperature delta, used to reduce the effects of rounding errors when comparing the current zone temperature setpoint to the target setpoints"
    annotation (Dialog(tab="Advanced", group="Temperature setpoint parameters"));
  parameter Integer nZon(min=1)
    "Number of zones in the building";
  parameter Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode airConMod
    "Air conditioning mode";
  parameter Real TPreTarSet[nZon](
    final unit=fill("K", nZon),
    displayUnit=fill("degC", nZon),
    final quantity=fill("ThermodynamicTemperature", nZon))
    "Pre-cool or pre-heat target temperature setpoint";
  parameter Real TSheTarSet[nZon](
    final unit=fill("K", nZon),
    displayUnit=fill("degC", nZon),
    final quantity=fill("ThermodynamicTemperature", nZon))
    "Load-shed target temperature setpoint";
  parameter Real TDefSet[nZon](
    final unit=fill("K", nZon),
    displayUnit=fill("degC", nZon),
    final quantity=fill("ThermodynamicTemperature", nZon))
    "Default temperature setpoint";

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TZonSet[nZon](
    final unit=fill("K",nZon),
    displayUnit=fill("degC",nZon),
    final quantity=fill("ThermodynamicTemperature",nZon))
    "Zone temperature setpoint, can be either a heating setpoint or a cooling setpoint, depending on the air conditioning mode"
    annotation (Placement(transformation(extent={{-300,-60},{-260,-20}}),
      iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput demFleMod
    "Demand flexibility mode; 1 = default, 2 = load-shed, 3 = load-rebound, 4 = pre-cool, 5 = pre-heat"
    annotation (Placement(transformation(extent={{-300,100},{-260,140}}),
      iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput reach_lowUppBou[nZon]
    "True: the zone setpoint lower or upper bound is reached"
    annotation (Placement(transformation(extent={{260,10},{300,50}}),
      iconTransformation(extent={{100,-20},{140,20}})));
protected
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con[nZon](k={TPreTarSet[i] >= TDefSet[i] for i in 1:
        nZon}) if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "Check whether the pre-heat target temperature setpoint is greater than or equal to the default tempearture setpoint"
    annotation (Placement(transformation(extent={{140,160},{160,180}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con1[nZon](k={TSheTarSet[i] <= TDefSet[i] for i in 1:
        nZon}) if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "Check whether the load-shed target temperature setpoint is less than or equal to the default tempearture setpoint"
    annotation (Placement(transformation(extent={{140,120},{160,140}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con2[nZon](k={TPreTarSet[i] <= TDefSet[i] for i in 1:
        nZon}) if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "Check whether the pre-cool target temperature setpoint is less than or equal to the default tempearture setpoint"
    annotation (Placement(transformation(extent={{140,80},{160,100}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant con3[nZon](k={TSheTarSet[i] >= TDefSet[i] for i in 1:
        nZon}) if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "Check whether the load-shed target temperature setpoint is greater than or equal to the default tempearture setpoint"
    annotation (Placement(transformation(extent={{140,40},{160,60}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRepShe(
    final nout=nZon) "Repeat the boolean scalar for being in the load-shed mode"
    annotation (Placement(transformation(extent={{-40,80},{-20,100}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold               greTSetPreHea[nZon](t=TPreTarSet +
        fill(-dT_small, nZon),
    final h=fill(0.5*dT_small,nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "The zone heating temperature setpoint is greater than the pre-heat target temperature setpoint, with a hysteresis equal to half of the small temperature delta value"
    annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  Buildings.Controls.OBC.CDL.Reals.LessThreshold               lesTSetPreCoo[nZon](t=TPreTarSet + fill(
         dT_small, nZon),
    final h=fill(0.5*dT_small,nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "The zone cooling temperature setpoint is less than the pre-cool target temperature setpoint, with a hysteresis equal to half of the small temperature delta value"
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  Buildings.Controls.OBC.CDL.Reals.LessThreshold               lesTSetSheHea[nZon](t=TSheTarSet + fill(
         dT_small, nZon),
    final h=fill(0.5*dT_small,nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "The zone heating temperature setpoint is less than the load-shed heating target temperature setpoint, with a hysteresis equal to half of the small temperature delta value"
    annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold               greTSetSheCoo[nZon](t=TSheTarSet +
        fill(-dT_small, nZon),
    final h=fill(0.5*dT_small,nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "The zone cooling temperature setpoint is greater than the load-shed cooling target temperature setpoint, with a hysteresis equal to half of the small temperature delta value"
    annotation (Placement(transformation(extent={{-60,-120},{-40,-100}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold               greTSetRebHea[nZon](t=TDefSet + fill(
         -dT_small, nZon),
    final h=fill(0.5*dT_small,nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "The zone heating temperature setpoint is greater than the default heating temperature setpoint during the load-rebound mode, with a hysteresis equal to half of the small temperature delta value"
    annotation (Placement(transformation(extent={{-60,-160},{-40,-140}})));
  Buildings.Controls.OBC.CDL.Reals.LessThreshold               lesTSetRebCoo[nZon](t=TDefSet + fill(
        dT_small, nZon),
    final h=fill(0.5*dT_small,nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "The zone cooling temperature setpoint is less than the default cooling temperature setpoint during the load-rebound mode, with a hysteresis equal to half of the small temperature delta value"
    annotation (Placement(transformation(extent={{-60,-200},{-40,-180}})));
  Buildings.Controls.OBC.CDL.Logical.And reaTPreHeaTarSet[nZon]
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "In the pre-heat mode, the zone temperature setpoint has reached the pre-heat target temperature setpoint"
    annotation (Placement(transformation(extent={{80,0},{100,20}})));
  Buildings.Controls.OBC.CDL.Logical.And reaTSheTarSet[nZon]
    "In the load-shed mode, the zone temperature setpoint has reached the load-shed target temperature setpoint"
    annotation (Placement(transformation(extent={{40,-100},{60,-80}})));
  Buildings.Controls.OBC.CDL.Logical.And reaTDefSet[nZon]
    "In the load-rebound mode, the zone temperature setpoint has reached the default temperature setpoint"
    annotation (Placement(transformation(extent={{20,-180},{40,-160}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRepPreHea(final
      nout=nZon) "Repeat the boolean scalar for being in the pre-heat mode"
    annotation (Placement(transformation(extent={{-40,160},{-20,180}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRepReb(
    final nout=nZon) "Repeat the boolean scalar for being in the load-rebound mode"
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  Buildings.Controls.OBC.CDL.Logical.Or orReaLimSheReb[nZon]
    "The zone temperature setpoint has reached a setpoint limit during the load-shed mode and the load-rebound mode"
    annotation (Placement(transformation(extent={{100,-120},{120,-100}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntShe(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.loadShed)
    "Integer constant for the load-shed mode"
    annotation (Placement(transformation(extent={{-220,60},{-200,80}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquShe
    "Check whether it is the load-shed mode"
    annotation (Placement(transformation(extent={{-160,80},{-140,100}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquPreHea
    "Check whether it is the pre-heat mode"
    annotation (Placement(transformation(extent={{-160,160},{-140,180}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntPreHea(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.preHeat)
    "Integer constant for the pre-heat mode"
    annotation (Placement(transformation(extent={{-220,140},{-200,160}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntReb(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.loadRebound)
    "Integer constant for the load-rebound mode"
    annotation (Placement(transformation(extent={{-220,20},{-200,40}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquReb
    "Check whether it is the load-rebound mode"
    annotation (Placement(transformation(extent={{-160,40},{-140,60}})));
  Buildings.Controls.OBC.CDL.Logical.Or orReaLimSheDefPre[nZon]
    "The zone temperature setpoint has reached a setpoint limit during the load-shed mode, the load-rebound mode, or the pre-heat or pre-cool mode."
    annotation (Placement(transformation(extent={{160,-40},{180,-20}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assMesTPreTarHeaSet[nZon](
    message=fill("Error: the pre-heat target temperature setpoint must be greater than or equal to the default temperature setpoint during the heating mode.", nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "Error message for the pre-heat target temperature setpoint during the heating mode"
    annotation (Placement(transformation(extent={{200,160},{220,180}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assMesTSheTarHeaSet[nZon](
    message=fill("Error: the load-shed target temperature setpoint must be less than or equal to the default temperature setpoint during the heating mode.", nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Heating
    "Error message for the load-shed target heating temperature setpoint during the heating mode"
    annotation (Placement(transformation(extent={{200,120},{220,140}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assMesTPreTarCooSet[nZon](
    message=fill("Error: the pre-cool target temperature setpoint must be less than or equal to the default temperature setpoint during the cooling mode.", nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "Error message for the pre-cool target temperature setpoint during the cooling mode"
    annotation (Placement(transformation(extent={{200,80},{220,100}})));
  Buildings.Controls.OBC.CDL.Utilities.Assert assMesTSheTarCooSet[nZon](
    message=fill("Error: the load-shed target temperature setpoint must be greater than or equal to the default temperature setpoint during the cooling mode.", nZon))
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "Error message for the load-shed target cooling temperature setpoint during the cooling mode"
    annotation (Placement(transformation(extent={{200,40},{220,60}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant conIntPreCoo(
    final k=Buildings.Controls.OBC.DemandFlexibility.Types.DemandFlexibilityModes.preCool)
    "Integer constant for the pre-cool mode"
    annotation (Placement(transformation(extent={{-220,100},{-200,120}})));
  Buildings.Controls.OBC.CDL.Integers.Equal intEquPreCoo
    "Check whether it is the pre-cool mode"
    annotation (Placement(transformation(extent={{-160,120},{-140,140}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanScalarReplicator booScaRepPreCoo(
    final nout=nZon)
    "Repeat the boolean scalar for being in the pre-cool mode"
    annotation (Placement(transformation(extent={{-40,120},{-20,140}})));
  Buildings.Controls.OBC.CDL.Logical.And reaTPreCooTarSet[nZon]
    if airConMod == Buildings.Controls.OBC.DemandFlexibility.Types.AirConditioningMode.Cooling
    "In the pre-cool mode, the zone temperature setpoint has reached the pre-cool target temperature setpoint"
    annotation (Placement(transformation(extent={{80,-40},{100,-20}})));
equation
  connect(demFleMod, intEquShe.u1)
    annotation (Line(points={{-280,120},{-240,120},{-240,90},{-162,90}},
      color={255,127,0}));
  connect(conIntShe.y, intEquShe.u2)
    annotation (Line(points={{-198,70},{-180,70},{-180,82},{-162,82}},
      color={255,127,0}));
  connect(intEquShe.y, booScaRepShe.u)
    annotation (Line(points={{-138,90},{-42,90}},  color={255,0,255}));
  connect(conIntPreHea.y, intEquPreHea.u2) annotation (Line(points={{-198,150},{
          -180,150},{-180,162},{-162,162}}, color={255,127,0}));
  connect(conIntReb.y, intEquReb.u2)
    annotation (Line(points={{-198,30},{-180,30},{-180,42},{-162,42}},
      color={255,127,0}));
  connect(demFleMod, intEquPreHea.u1) annotation (Line(points={{-280,120},{-240,
          120},{-240,170},{-162,170}}, color={255,127,0}));
  connect(demFleMod, intEquReb.u1)
    annotation (Line(points={{-280,120},{-240,120},{-240,50},{-162,50}},
      color={255,127,0}));
  connect(greTSetPreHea.y, reaTPreHeaTarSet.u2) annotation (Line(points={{-38,10},
          {-20,10},{-20,2},{78,2}}, color={255,0,255}));
  connect(intEquReb.y, booScaRepReb.u)
    annotation (Line(points={{-138,50},{-42,50}},color={255,0,255}));
  connect(lesTSetSheHea.y, reaTSheTarSet.u2)
    annotation (Line(points={{-38,-70},{-20,-70},{-20,-98},{38,-98}},
      color={255,0,255}));
  connect(greTSetSheCoo.y, reaTSheTarSet.u2)
    annotation (Line(points={{-38,-110},{-20,-110},{-20,-98},{38,-98}},
      color={255,0,255}));
  connect(booScaRepPreHea.y, reaTPreHeaTarSet.u1) annotation (Line(points={{-18,
          170},{60,170},{60,10},{78,10}}, color={255,0,255}));
  connect(booScaRepShe.y, reaTSheTarSet.u1)
    annotation (Line(points={{-18,90},{20,90},{20,-90},{38,-90}},
      color={255,0,255}));
  connect(greTSetRebHea.y, reaTDefSet.u2)
    annotation (Line(points={{-38,-150},{-20,-150},{-20,-178},{18,-178}},
      color={255,0,255}));
  connect(lesTSetRebCoo.y, reaTDefSet.u2)
    annotation (Line(points={{-38,-190},{-20,-190},{-20,-178},{18,-178}},
      color={255,0,255}));
  connect(booScaRepReb.y, reaTDefSet.u1)
    annotation (Line(points={{-18,50},{0,50},{0,-170},{18,-170}},
      color={255,0,255}));
  connect(reaTDefSet.y, orReaLimSheReb.u2)
    annotation (Line(points={{42,-170},{80,-170},{80,-118},{98,-118}},
      color={255,0,255}));
  connect(reaTSheTarSet.y, orReaLimSheReb.u1)
    annotation (Line(points={{62,-90},{80,-90},{80,-110},{98,-110}},
      color={255,0,255}));
  connect(reaTPreHeaTarSet.y, orReaLimSheDefPre.u1) annotation (Line(points={{102,10},
          {140,10},{140,-30},{158,-30}},     color={255,0,255}));
  connect(orReaLimSheReb.y, orReaLimSheDefPre.u2)
    annotation (Line(points={{122,-110},{140,-110},{140,-38},{158,-38}},
      color={255,0,255}));
  connect(orReaLimSheDefPre.y, reach_lowUppBou) annotation (Line(points={{182,-30},
          {220,-30},{220,30},{280,30}},      color={255,0,255}));
  connect(TZonSet, greTSetPreHea.u) annotation (Line(points={{-280,-40},{-200,-40},
          {-200,10},{-62,10}}, color={0,0,127}));
  connect(TZonSet, lesTSetPreCoo.u) annotation (Line(points={{-280,-40},{-200,-40},
          {-200,-30},{-62,-30}}, color={0,0,127}));
  connect(lesTSetSheHea.u, TZonSet) annotation (Line(points={{-62,-70},{-200,-70},
          {-200,-40},{-280,-40}}, color={0,0,127}));
  connect(greTSetSheCoo.u, TZonSet) annotation (Line(points={{-62,-110},{-200,-110},
          {-200,-40},{-280,-40}}, color={0,0,127}));
  connect(greTSetRebHea.u, TZonSet) annotation (Line(points={{-62,-150},{-200,-150},
          {-200,-40},{-280,-40}}, color={0,0,127}));
  connect(lesTSetRebCoo.u, TZonSet) annotation (Line(points={{-62,-190},{-200,-190},
          {-200,-40},{-280,-40}}, color={0,0,127}));
  connect(con.y, assMesTPreTarHeaSet.u)
    annotation (Line(points={{162,170},{198,170}},  color={255,0,255}));
  connect(con1.y, assMesTSheTarHeaSet.u)
    annotation (Line(points={{162,130},{198,130}},  color={255,0,255}));
  connect(con2.y, assMesTPreTarCooSet.u)
    annotation (Line(points={{162,90},{198,90}},    color={255,0,255}));
  connect(con3.y, assMesTSheTarCooSet.u)
    annotation (Line(points={{162,50},{198,50}},    color={255,0,255}));
  connect(conIntPreCoo.y, intEquPreCoo.u2) annotation (Line(points={{-198,110},{
          -180,110},{-180,122},{-162,122}}, color={255,127,0}));
  connect(demFleMod, intEquPreCoo.u1) annotation (Line(points={{-280,120},{-240,
          120},{-240,130},{-162,130}}, color={255,127,0}));
  connect(intEquPreHea.y, booScaRepPreHea.u)
    annotation (Line(points={{-138,170},{-42,170}}, color={255,0,255}));
  connect(intEquPreCoo.y, booScaRepPreCoo.u)
    annotation (Line(points={{-138,130},{-42,130}}, color={255,0,255}));
  connect(lesTSetPreCoo.y, reaTPreCooTarSet.u2) annotation (Line(points={{-38,-30},
          {-20,-30},{-20,-38},{78,-38}}, color={255,0,255}));
  connect(booScaRepPreCoo.y, reaTPreCooTarSet.u1) annotation (Line(points={{-18,
          130},{40,130},{40,-30},{78,-30}}, color={255,0,255}));
  connect(reaTPreCooTarSet.y, orReaLimSheDefPre.u1)
    annotation (Line(points={{102,-30},{158,-30}}, color={255,0,255}));
  annotation (defaultComponentName="lowUppBou",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}},
    grid={2,2}), graphics={Rectangle(
      extent={{-100,-100},{100,100}},
      lineColor={0,0,0},
      fillColor={255,255,255},
      fillPattern=FillPattern.Solid), Text(
      extent={{-100,140},{100,100}},
      textColor={0,0,255},
          textString="%name")}), Diagram(
    coordinateSystem(preserveAspectRatio=false, extent={{-260,-220},{260,200}},
    grid={2,2})),
    Documentation(revisions="<html>
<ul>
<li>
November 25, 2026, by Weiping Huang:<br/>
Updated the documentation to describe the current implementation of the block.
</li>
<li>
July 16, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This block checks, for each zone, whether the zone temperature setpoint
<code>TZonSet</code> has reached a lower bound or an upper bound that is imposed
by the current demand flexibility mode. It can be used for either the heating mode
(<code>airConMod = Heating</code>) or the cooling mode (<code>airConMod = Cooling</code>).
</p>
<p>
The demand flexibility mode input <code>demFleMod</code> can be: <i>1</i> (default
mode), <i>2</i> (load-shed mode), <i>3</i> (load-rebound mode), <i>4</i> (pre-cool
mode), or <i>5</i> (pre-heat mode).
</p>
<p>
The zone temperature setpoint input <code>TZonSet</code> must be a heating setpoint
when <code>airConMod = Heating</code>, and it must be a cooling setpoint when
<code>airConMod = Cooling</code>. <code>TPreTarSet &gt;= TDefSet &gt;= TSheTarSet</code>
must hold if it is in the heating mode (<code>airConMod = Heating</code>), and
<code>TPreTarSet &lt;= TDefSet &lt;= TSheTarSet</code> must hold if it is in the
cooling mode (<code>airConMod = Cooling</code>). If any of these conditions is
violated, this block will generate an error message during the simulation.
</p>
<p>
Parameter <code>dT_small</code> is a small temperature delta that is used to reduce
the effects of rounding errors when comparing <code>TZonSet</code> to the target
setpoints. Each comparison also uses a hysteresis of <code>0.5*dT_small</code> to
avoid chattering of the output.
</p>
<p>
The output <code>reach_lowUppBou</code> for a zone is <code>true</code> if
<code>TZonSet</code> of this zone satisfies any of the following conditions, and
it is <code>false</code> otherwise. In the default mode (<code>demFleMod = 1</code>),
no setpoint limit applies and thus <code>reach_lowUppBou</code> is always
<code>false</code>.
</p>
<ul>
<li>
<code>demFleMod = 2</code>, <code>airConMod = Heating</code>, and
<code>TZonSet &lt; TSheTarSet + dT_small</code>
</li>
<li>
or: <code>demFleMod = 2</code>, <code>airConMod = Cooling</code>, and
<code>TZonSet &gt; TSheTarSet - dT_small</code>
</li>
<li>
or: <code>demFleMod = 3</code>, <code>airConMod = Heating</code>, and
<code>TZonSet &gt; TDefSet - dT_small</code>
</li>
<li>
or: <code>demFleMod = 3</code>, <code>airConMod = Cooling</code>, and
<code>TZonSet &lt; TDefSet + dT_small</code>
</li>
<li>
or: <code>demFleMod = 4</code>, <code>airConMod = Cooling</code>, and
<code>TZonSet &lt; TPreTarSet + dT_small</code>
</li>
<li>
or: <code>demFleMod = 5</code>, <code>airConMod = Heating</code>, and
<code>TZonSet &gt; TPreTarSet - dT_small</code>
</li>
</ul>
<p>
When <code>reach_lowUppBou</code> of a zone is <code>true</code>, the setpoint of
this zone has reached the applicable setpoint limit, and this zone should be
disabled from further setpoint change. Refer to
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller\">
Buildings.Controls.OBC.DemandFlexibility.ZoneTemperatureSetpointChange.Controller</a>
for more detailed description of how this output is used to enable zones for
setpoint change.
</p>
<p>
Note that the parameter <code>dTSheThr</code> is not used in this block. It is
retained in the parameter interface for consistency with the parent controller,
which uses <code>dTSheThr</code> as the temperature difference threshold for
triggering the setpoint change during the load-shed mode.
</p>
</html>"));
end LowerUpperBound;
