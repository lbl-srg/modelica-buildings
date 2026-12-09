within Buildings.Fluid.CHPs.BaseClasses;
model EnergyConversion "Energy conversion control volume"
  extends Modelica.Blocks.Icons.Block;

  replaceable parameter Buildings.Fluid.CHPs.Data.Generic per
    "Performance data"
    annotation (Placement(transformation(extent={{106,100},{126,120}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput PEle(
    final unit="W") "Power demand"
    annotation (Placement(transformation(extent={{-180,100},{-140,140}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Fluid.CHPs.BaseClasses.Interfaces.ModeTypeInput opeMod
    "Operation mode"
    annotation (Placement(transformation(extent={{-180,40},{-140,80}}),
      iconTransformation(extent={{-120,40},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput mWat_flow(
    final unit="kg/s",
    final quantity="MassFlowRate") "Water mass flow rate"
    annotation (Placement(transformation(extent={{-180,0},{-140,40}}),
      iconTransformation(extent={{-140,0},{-100,40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TWatIn(
    final unit="K",
    displayUnit="degC")
    "Water inlet temperature"
    annotation (Placement(transformation(extent={{-180,-40},{-140,0}}),
      iconTransformation(extent={{-140,-30},{-100,10}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TRoo(
    final unit="K",
    displayUnit="degC") "Room temperature"
    annotation (Placement(transformation(extent={{-180,-80},{-140,-40}}),
      iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TEng(
    final unit="K",
    displayUnit="degC") if not per.warmUpByTimeDelay
    "Engine temperature"
    annotation (Placement(transformation(extent={{-180,-110},{-140,-70}}),
      iconTransformation(extent={{-140,-90},{-100,-50}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PEleNet(
    final unit="W") "Net power output"
    annotation (Placement(transformation(extent={{140,60},{180,100}}),
      iconTransformation(extent={{100,60},{140,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mFue_flow(
    final unit="kg/s",
    final quantity="MassFlowRate") "Fuel mass flow rate"
    annotation (Placement(transformation(extent={{140,0},{180,40}}),
      iconTransformation(extent={{100,10},{140,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mAir_flow(
    final unit="kg/s",
    final quantity="MassFlowRate") "Air mass flow rate"
    annotation (Placement(transformation(extent={{140,-60},{180,-20}}),
      iconTransformation(extent={{100,-50},{140,-10}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput QGen_flow(final unit="W")
    "Heat generation rate"
    annotation (Placement(transformation(extent={{140,-120},
      {180,-80}}), iconTransformation(extent={{100,-100},{140,-60}})));

protected
  Buildings.Fluid.CHPs.BaseClasses.AssertFuelFlow assFue(
    final dmFueMax_flow=per.dmFueMax_flow) if per.use_fuelRateLimit
    "Assert if fuel flow rate is outside boundaries"
    annotation (Placement(transformation(extent={{116,30},{136,50}})));
  Buildings.Fluid.CHPs.BaseClasses.EnergyConversionNormal opeModBas(final per=
        per) "Typical energy conversion mode"
    annotation (Placement(transformation(extent={{-20,-40},{0,-20}})));
  Buildings.Fluid.CHPs.BaseClasses.EnergyConversionWarmUp opeModWarUpEngTem(
      final per=per) if not per.warmUpByTimeDelay "Warm-up by engine temperature"
    annotation (Placement(transformation(extent={{-20,-80},{0,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant zeroP(
    final k=0,
    y(final unit="W"))
    "Zero constant for power"
    annotation (Placement(transformation(extent={{-100,82},{-80,102}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant zero_m_flow(
    final k=0,
    y(final unit="kg/s"))
    "Zero constant for mass flow rate"
    annotation (Placement(transformation(extent={{80,-80},{100,-60}})));
  Buildings.Controls.OBC.CDL.Reals.Switch switch
    "Switch to zero power output if not in (normal or warm-up mode)"
    annotation (Placement(transformation(extent={{-60,90},{-40,110}})));
  Modelica.Blocks.Sources.BooleanExpression booExp(
    final y=opeMod ==CHPs.BaseClasses.Types.Mode.WarmUp or
            opeMod ==CHPs.BaseClasses.Types.Mode.Normal)
    "True if active mode is (warm-up or normal)"
    annotation (Placement(transformation(extent={{-100,12},{-80,32}})));
  Buildings.Controls.OBC.CDL.Reals.Switch switch2
    "Switch between warm-up and normal value"
    annotation (Placement(transformation(extent={{80,82},{100,102}})));
  Buildings.Controls.OBC.CDL.Reals.Switch switch3
    "Switch between warm-up and normal value"
    annotation (Placement(transformation(extent={{80,10},{100,30}})));
  Buildings.Controls.OBC.CDL.Reals.Switch switch4
    "Switch between warm-up and normal value"
    annotation (Placement(transformation(extent={{80,-42},{100,-22}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swiAirAct
    "Zero combustion air flow when engine is inactive"
    annotation (Placement(transformation(extent={{114,-50},{134,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Switch switch5
    "Switch between warm-up and normal value"
    annotation (Placement(transformation(extent={{80,-110},{100,-90}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant PEleTimeDel(final k=0)
               if per.warmUpByTimeDelay
    "Zero power output in case of warm-up by time delay"
    annotation (Placement(transformation(extent={{-20,110},{0,130}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant delWarUp(
    final k=per.warmUpByTimeDelay) "Warm-up by time delay"
    annotation (Placement(transformation(extent={{-100,-130},{-80,-110}})));
  Modelica.Blocks.Sources.BooleanExpression wamUpMod(
    final y=opeMod == CHPs.BaseClasses.Types.Mode.WarmUp)
    "Check whether warm-up mode is active"
    annotation (Placement(transformation(extent={{-100,30},{-80,50}})));
  Buildings.Controls.OBC.CDL.Logical.Not engTemWarUp
    "Warm-up based on engine temperature"
    annotation (Placement(transformation(extent={{-60,-130},{-40,-110}})));
  Buildings.Controls.OBC.CDL.Logical.And and1
    "True if warm-up mode and warm-up based on engine temperature"
    annotation (Placement(transformation(extent={{-20,-122},{0,-102}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant dumTimDelFue(
    final k=0,
    y(unit="kg/s"))
    if per.warmUpByTimeDelay "Set dummy value in case of warm-up by time delay"
    annotation (Placement(transformation(extent={{-20,52},{0,72}})));
  Controls.OBC.CDL.Reals.Sources.Constant dumTimDelAir(
    final k=0,
    y(unit="kg/s"))
    if per.warmUpByTimeDelay "Set dummy value in case of warm-up by time delay"
    annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  Controls.OBC.CDL.Reals.Sources.Constant dumTimDelGen(
    final k=0,
    y(unit="W"))
    if per.warmUpByTimeDelay "Set dummy value in case of warm-up by time delay"
    annotation (Placement(transformation(extent={{-20,-10},{0,10}})));

equation
  connect(opeModBas.mWat_flow, mWat_flow) annotation (Line(points={{-22,-30},{-110,
          -30},{-110,20},{-160,20}},      color={0,0,127}));
  connect(opeModBas.TWatIn, TWatIn) annotation (Line(points={{-22,-36},{-100,-36},
          {-100,-20},{-160,-20}},color={0,0,127}));
  connect(opeModWarUpEngTem.TEng, TEng) annotation (Line(points={{-22,-78},{-110,
          -78},{-110,-90},{-160,-90}},  color={0,0,127}));
  connect(opeModWarUpEngTem.TWatIn, TWatIn) annotation (Line(points={{-22,-67},{
          -100,-67},{-100,-20},{-160,-20}},
                                         color={0,0,127}));
  connect(zeroP.y, switch.u3) annotation (Line(points={{-78,92},{-62,92}},
                     color={0,0,127}));
  connect(PEle, switch.u1) annotation (Line(points={{-160,120},{-70,120},{-70,
          108},{-62,108}},
                     color={0,0,127}));
  connect(booExp.y, switch.u2) annotation (Line(points={{-79,22},{-74,22},{-74,
          100},{-62,100}},
          color={255,0,255}));
  connect(switch.y, opeModBas.PEle) annotation (Line(points={{-38,100},{-30,100},
          {-30,-24},{-22,-24}},
                             color={0,0,127}));
  connect(opeModWarUpEngTem.PEleNet, switch2.u1) annotation (Line(points={{2,-62},
          {20,-62},{20,100},{78,100}},
                                     color={0,0,127}));
  connect(switch2.y, PEleNet) annotation (Line(points={{102,92},{120,92},{120,80},
          {160,80}},
          color={0,0,127}));
  connect(switch3.y, mFue_flow) annotation (Line(points={{102,20},{160,20}},
          color={0,0,127}));
  connect(switch4.y, swiAirAct.u1) annotation (Line(points={{102,-32},{112,-32}},
          color={0,0,127}));
  connect(booExp.y, swiAirAct.u2) annotation (Line(points={{-79,22},{-46,22},{
          -46,8},{106,8},{106,-40},{112,-40}},
          color={255,0,255}));
  connect(swiAirAct.y, mAir_flow) annotation (Line(points={{136,-40},{160,-40}},
          color={0,0,127}));
  connect(switch5.y, QGen_flow)
    annotation (Line(points={{102,-100},{160,-100}}, color={0,0,127}));
  connect(opeModBas.mFue_flow, switch3.u3) annotation (Line(points={{2,-24},{14,
          -24},{14,-18},{60,-18},{60,12},{78,12}},
                                color={0,0,127}));
  connect(opeModWarUpEngTem.mFue_flow, switch3.u1) annotation (Line(points={{2,-67},
          {26,-67},{26,28},{78,28}}, color={0,0,127}));
  connect(opeModBas.mAir_flow, switch4.u3) annotation (Line(points={{2,-30},{60,
          -30},{60,-40},{78,-40}}, color={0,0,127}));
  connect(opeModWarUpEngTem.mAir_flow, switch4.u1) annotation (Line(points={{2,-73},
          {40,-73},{40,-24},{78,-24}},  color={0,0,127}));
  connect(opeModWarUpEngTem.QGen_flow, switch5.u1) annotation (Line(points={{2,-78},
          {32,-78},{32,-92},{78,-92}},      color={0,0,127}));
  connect(opeModBas.QGen_flow, switch5.u3) annotation (Line(points={{2.2,-36},{54,
          -36},{54,-108},{78,-108}},    color={0,0,127}));
  connect(mWat_flow, opeModWarUpEngTem.mWat_flow) annotation (Line(points={{-160,20},
          {-110,20},{-110,-62},{-22,-62}},     color={0,0,127}));
  connect(switch3.y, assFue.mFue_flow) annotation (Line(points={{102,20},{108,20},
          {108,40},{114,40}}, color={0,0,127}));
  connect(PEleTimeDel.y, switch2.u1) annotation (Line(points={{2,120},{60,120},{
          60,100},{78,100}},
                           color={0,0,127}));
  connect(switch.y, switch2.u3) annotation (Line(points={{-38,100},{-30,100},{-30,
          84},{78,84}}, color={0,0,127}));
  connect(TRoo, opeModWarUpEngTem.TRoo) annotation (Line(points={{-160,-60},{-120,
          -60},{-120,-73},{-22,-73}},    color={0,0,127}));
  connect(delWarUp.y, engTemWarUp.u)
    annotation (Line(points={{-78,-120},{-62,-120}}, color={255,0,255}));
  connect(engTemWarUp.y, and1.u2) annotation (Line(points={{-38,-120},{-22,-120}},
                                color={255,0,255}));
  connect(wamUpMod.y, and1.u1) annotation (Line(points={{-79,40},{-60,40},{-60,-100},
          {-30,-100},{-30,-112},{-22,-112}},
                      color={255,0,255}));
  connect(and1.y, switch3.u2) annotation (Line(points={{2,-112},{70,-112},{70,20},
          {78,20}}, color={255,0,255}));
  connect(and1.y, switch4.u2) annotation (Line(points={{2,-112},{70,-112},{70,
          -32},{78,-32}},
                     color={255,0,255}));
  connect(and1.y, switch5.u2) annotation (Line(points={{2,-112},{70,-112},{70,-100},
          {78,-100}}, color={255,0,255}));
  connect(wamUpMod.y, switch2.u2) annotation (Line(points={{-79,40},{-34,40},{
          -34,92},{78,92}},
                        color={255,0,255}));
  connect(dumTimDelFue.y, switch3.u1) annotation (Line(points={{2,62},{26,62},{26,
          28},{78,28}}, color={0,0,127}));

  connect(switch4.u1, dumTimDelAir.y) annotation (Line(points={{78,-24},{40,-24},
          {40,30},{2,30}}, color={0,0,127}));
  connect(switch5.u1, dumTimDelGen.y) annotation (Line(points={{78,-92},{32,-92},
          {32,0},{2,0}}, color={0,0,127}));
  connect(zero_m_flow.y, swiAirAct.u3) annotation (Line(points={{102,-70},{110,
          -70},{110,-48},{112,-48}}, color={0,0,127}));
annotation (
  defaultComponentName="eneCon",
  Diagram(coordinateSystem(extent={{-140,-140},{140,140}})),
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
  Documentation(info="<html>
<p>
The model defines energy conversion that occurs during the normal mode and warm-up mode.
The model
<a href=\"modelica://Buildings.Fluid.CHPs.BaseClasses.EnergyConversionWarmUp\">
Buildings.Fluid.CHPs.BaseClasses.EnergyConversionWarmUp</a>
is used only for the
warm-up mode dependent on the engine temperature (case of Stirling engines).
The model
<a href=\"modelica://Buildings.Fluid.CHPs.BaseClasses.EnergyConversionNormal\">
Buildings.Fluid.CHPs.BaseClasses.EnergyConversionNormal</a>
is used for all other cases,
i.e. the normal mode, and the warm-up mode based on a time delay (case of internal
combustion engines).
</p>
</html>", revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Set combustion air mass flow rate <code>mAir_flow</code> to zero when the engine is not in warm-up or normal mode.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
March 31, 2026, by Michael Wetter:<br/>
Corrected unit propagation error that causes Dymola 2026x to not show certain units.<br/>
See <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2100\">#2100</a>.
</li>
<li>
April 8, 2020, by Antoine Gautier:<br/>
Refactored implementation.
</li>
<li>
June 1, 2019, by Tea Zakula:<br/>
First implementation.
</li>
</ul>
</html>"));
end EnergyConversion;
