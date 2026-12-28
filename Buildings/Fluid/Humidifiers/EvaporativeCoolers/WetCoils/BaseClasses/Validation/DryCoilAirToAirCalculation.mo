within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.Validation;
model DryCoilAirToAirCalculation "Validation of the DryCoilAirToAirCalculation block"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.Temperature TPri_nominal=273.15 + 35
    "Nominal primary inlet air drybulb temperature";
  parameter Modelica.Units.SI.Temperature TSec_nominal=273.15 + 25
    "Nominal secondary inlet air drybulb temperature";
  parameter Modelica.Units.SI.VolumeFlowRate V_flow_nominal=4
    "Nominal air volume flowrate";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation
    dryCoiAirToAirCal1(
    configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed,
    use_Q_flow_nominal=true,
    VPri_flow_nominal=4,
    VSec_flow_nominal=4,
    Q_flow_nominal=10000,
    T_a1_nominal=308.15,
    T_a2_nominal=298.15)
    "Instance parameterized with nominal heat flow rate and inlet temperatures"
    annotation (Placement(transformation(extent={{40,40},{60,60}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation
    dryCoiAirToAirCal2(
    configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed,
    use_Q_flow_nominal=false,
    VPri_flow_nominal=4,
    VSec_flow_nominal=4,
    eps_nominal=0.4)
    "Instance parameterized with nominal effectiveness"
    annotation (Placement(transformation(extent={{40,0},{60,20}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation
    dryCoiAirToAirCal3(
    configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed,
    use_Q_flow_nominal=true,
    VPri_flow_nominal=4,
    VSec_flow_nominal=4,
    Q_flow_nominal=10000,
    T_a1_nominal=308.15,
    T_a2_nominal=298.15)
    "Instance with the primary volume flow rate ramped to zero"
    annotation (Placement(transformation(extent={{40,-40},{60,-20}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation
    dryCoiAirToAirCal4(
    configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed,
    use_Q_flow_nominal=false,
    VPri_flow_nominal=4,
    VSec_flow_nominal=4,
    eps_nominal=0.4)
    "Instance with the secondary volume flow rate ramped to zero"
    annotation (Placement(transformation(extent={{40,-80},{60,-60}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation
    dryCoiAirToAirCal5(
    configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed,
    use_Q_flow_nominal=true,
    VPri_flow_nominal=4,
    VSec_flow_nominal=4,
    Q_flow_nominal=10000,
    T_a1_nominal=308.15,
    T_a2_nominal=298.15)
    "Instance with both volume flow rates ramped to zero"
    annotation (Placement(transformation(extent={{40,-120},{60,-100}})));
protected
  Modelica.Blocks.Sources.Constant TPriCon(k=TPri_nominal)
    "Constant primary inlet drybulb temperature signal"
    annotation (Placement(transformation(origin={-70,90}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant TSecCon(k=TSec_nominal)
    "Constant secondary inlet drybulb temperature signal"
    annotation (Placement(transformation(origin={-70,50}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant V_flowCon(k=V_flow_nominal)
    "Constant volume flowrate signal"
    annotation (Placement(transformation(origin={-70,-10}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.TimeTable VPriRamp(
    table=[0, V_flow_nominal; 600, V_flow_nominal; 1200, 0; 2400, 0; 3000,
        V_flow_nominal; 3600, V_flow_nominal])
    "Primary volume flow rate ramped to zero and back"
    annotation (Placement(transformation(origin={-70,-50}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.TimeTable VSecRamp(
    table=[0, V_flow_nominal; 600, V_flow_nominal; 1200, 0; 2400, 0; 3000,
        V_flow_nominal; 3600, V_flow_nominal])
    "Secondary volume flow rate ramped to zero and back"
    annotation (Placement(transformation(origin={-70,-90},  extent={{-10,-10},{10,10}})));
equation
  connect(TPriCon.y, dryCoiAirToAirCal1.TDryBulPriIn) annotation (Line(points={{-59,90},
          {-40,90},{-40,56},{38,56}},          color={0,0,127}));
  connect(TSecCon.y, dryCoiAirToAirCal1.TDryBulSecIn) annotation (Line(points={{-59,50},
          {-20,50},{-20,52},{38,52}},                         color={0,0,127}));
  connect(V_flowCon.y, dryCoiAirToAirCal1.VPri_flow) annotation (Line(points={{-59,-10},
          {0,-10},{0,48},{38,48}},        color={0,0,127}));
  connect(V_flowCon.y, dryCoiAirToAirCal1.VSec_flow) annotation (Line(points={{-59,-10},
          {0,-10},{0,44},{38,44}},        color={0,0,127}));
  connect(TPriCon.y,dryCoiAirToAirCal2. TDryBulPriIn) annotation (Line(points={{-59,90},
          {-40,90},{-40,16},{38,16}},                           color={0,0,127}));
  connect(TSecCon.y,dryCoiAirToAirCal2. TDryBulSecIn) annotation (Line(points={{-59,50},
          {-20,50},{-20,12},{38,12}},                           color={0,0,127}));
  connect(V_flowCon.y,dryCoiAirToAirCal2. VPri_flow) annotation (Line(points={{-59,-10},
          {0,-10},{0,8},{38,8}},                        color={0,0,127}));
  connect(V_flowCon.y,dryCoiAirToAirCal2. VSec_flow) annotation (Line(points={{-59,-10},
          {0,-10},{0,4},{38,4}},                                  color={0,0,127}));

  connect(TPriCon.y, dryCoiAirToAirCal3.TDryBulPriIn) annotation (Line(points={{-59,90},
          {-40,90},{-40,-24},{38,-24}},     color={0,0,127}));
  connect(TSecCon.y, dryCoiAirToAirCal3.TDryBulSecIn) annotation (Line(points={{-59,50},
          {-20,50},{-20,-28},{38,-28}},                    color={0,0,127}));
  connect(VPriRamp.y, dryCoiAirToAirCal3.VPri_flow) annotation (Line(points={{-59,-50},
          {0,-50},{0,-32},{38,-32}},      color={0,0,127}));
  connect(V_flowCon.y, dryCoiAirToAirCal3.VSec_flow) annotation (Line(points={{-59,-10},
          {0,-10},{0,-36},{38,-36}},      color={0,0,127}));

  connect(TPriCon.y, dryCoiAirToAirCal4.TDryBulPriIn) annotation (Line(points={{-59,90},
          {-40,90},{-40,-64},{38,-64}},       color={0,0,127}));
  connect(TSecCon.y, dryCoiAirToAirCal4.TDryBulSecIn) annotation (Line(points={{-59,50},
          {-20,50},{-20,-68},{38,-68}},                    color={0,0,127}));
  connect(V_flowCon.y, dryCoiAirToAirCal4.VPri_flow) annotation (Line(points={{-59,-10},
          {0,-10},{0,-72},{38,-72}},        color={0,0,127}));
  connect(VSecRamp.y, dryCoiAirToAirCal4.VSec_flow) annotation (Line(points={{-59,-90},
          {0,-90},{0,-76},{38,-76}},          color={0,0,127}));

  connect(TPriCon.y, dryCoiAirToAirCal5.TDryBulPriIn) annotation (Line(points={{-59,90},
          {-40,90},{-40,-104},{38,-104}},     color={0,0,127}));
  connect(TSecCon.y, dryCoiAirToAirCal5.TDryBulSecIn) annotation (Line(points={{-59,50},
          {-20,50},{-20,-108},{38,-108}},                  color={0,0,127}));
  connect(VPriRamp.y, dryCoiAirToAirCal5.VPri_flow) annotation (Line(points={{-59,-50},
          {0,-50},{0,-112},{38,-112}},      color={0,0,127}));
  connect(VSecRamp.y, dryCoiAirToAirCal5.VSec_flow) annotation (Line(points={{-59,-90},
          {0,-90},{0,-116},{38,-116}},        color={0,0,127}));

  // During the zero-flow hold from 1200 s to 2400 s, the ramped instances must
  // return zero effectiveness, zero heat transfer, and outlet temperatures equal
  // to their respective inlet temperatures.
  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal3.TDryBulPriOut - TPri_nominal) < 0.01),
    "In dryCoiAirToAirCal3: Primary outlet temperature must equal its inlet at zero primary flow.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal3.TDryBulSecOut - TSec_nominal) < 0.01),
    "In dryCoiAirToAirCal3: Secondary outlet temperature must equal its inlet at zero primary flow.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal3.Q_flow) < 1),
    "In dryCoiAirToAirCal3: Heat transfer must be zero at zero primary flow.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    dryCoiAirToAirCal3.eff < 0.01),
    "In dryCoiAirToAirCal3: Effectiveness must be zero at zero primary flow.");

  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal4.TDryBulPriOut - TPri_nominal) < 0.01),
    "In dryCoiAirToAirCal4: Primary outlet temperature must equal its inlet at zero secondary flow.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal4.TDryBulSecOut - TSec_nominal) < 0.01),
    "In dryCoiAirToAirCal4: Secondary outlet temperature must equal its inlet at zero secondary flow.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal4.Q_flow) < 1),
    "In dryCoiAirToAirCal4: Heat transfer must be zero at zero secondary flow.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    dryCoiAirToAirCal4.eff < 0.01),
    "In dryCoiAirToAirCal4: Effectiveness must be zero at zero secondary flow.");

  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal5.TDryBulPriOut - TPri_nominal) < 0.01),
    "In dryCoiAirToAirCal5: Primary outlet temperature must equal its inlet at zero flow in both streams.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal5.TDryBulSecOut - TSec_nominal) < 0.01),
    "In dryCoiAirToAirCal5: Secondary outlet temperature must equal its inlet at zero flow in both streams.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    abs(dryCoiAirToAirCal5.Q_flow) < 1),
    "In dryCoiAirToAirCal5: Heat transfer must be zero at zero flow in both streams.");
  assert(noEvent(not (time > 1250 and time < 2350) or
    dryCoiAirToAirCal5.eff < 0.01),
    "In dryCoiAirToAirCal5: Effectiveness must be zero at zero flow in both streams.");

  annotation (Documentation(info="<html>
<p>
This model validates
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation</a>.
</p>
<p>
The validation considers the following cases:
</p>
<ul>
<li>
Nominal operation, with the nominal performance specified by the heat flow rate and
the inlet temperatures.
</li>
<li>
Nominal operation, with the nominal performance specified by the effectiveness.
</li>
<li>
Primary air volume flow rate ramped to zero and back.
</li>
<li>
Secondary air volume flow rate ramped to zero and back.
</li>
<li>
Both air volume flow rates ramped to zero and back.
</li>
</ul>
<p>
For the last three cases, assertions verify that there is no heat transfer at zero
flow, and that the outlet temperatures are equal to the inlet temperatures.
</p>
</html>", revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang:<br/>
Added instances that ramp the primary, the secondary, or both volume flow rates to
zero, with corresponding assertions, to validate the negligible-flow handling.
</li>
<li>
December 22, 2026 by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"),
    experiment(
      StopTime=3600,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/WetCoils/BaseClasses/Validation/DryCoilAirToAirCalculation.mos"
        "Simulate and plot"),
    Diagram(coordinateSystem(extent={{-100,-140},{100,140}})),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}})));
end DryCoilAirToAirCalculation;
