within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.Validation;
model DryCoilAirToAirCalculation "DryCoilAirToAirCalculation"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.Temperature TPri_nominal=273.15 + 35
    "Nominal primary inlet air drybulb temperature";
  parameter Modelica.Units.SI.Temperature TSec_nominal=273.15 + 25
    "Nominal secondary inlet air drybulb temperature";
  parameter Modelica.Units.SI.VolumeFlowRate V_flow_nominal=4
    "Nominal air volume flowrate";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.DryCoilAirToAirCalculation
    dryCoiAirToAirCal1(
    configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed,
    use_Q_flow_nominal=true,
    VPri_flow_nominal=4,
    VSec_flow_nominal=4,
    Q_flow_nominal=10000,
    T_a1_nominal=308.15,
    T_a2_nominal=298.15)
    "Instance parameterized with nominal heat flow rate and inlet temperatures"
    annotation (Placement(transformation(extent={{40,0},{60,20}})));
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.DryCoilAirToAirCalculation
    dryCoiAirToAirCal2(
    configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed,
    use_Q_flow_nominal=false,
    VPri_flow_nominal=4,
    VSec_flow_nominal=4,
    eps_nominal=0.4)
    "Instance parameterized with nominal effectiveness"
    annotation (Placement(transformation(extent={{40,-40},{60,-20}})));
protected
  Modelica.Blocks.Sources.Constant TPriCon(k=TPri_nominal)
    "Constant primary inlet drybulb temperature signal"
    annotation (Placement(transformation(origin={-70,70}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant TSecCon(k=TSec_nominal)
    "Constant secondary inlet drybulb temperature signal"
    annotation (Placement(transformation(origin={-70,10}, extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.Constant V_flowCon(k=V_flow_nominal)
    "Constant volume flowrate signal"
    annotation (Placement(transformation(origin={-70,-50}, extent={{-10,-10},{10,10}})));
equation
  connect(TPriCon.y, dryCoiAirToAirCal1.TDryBulPriIn) annotation (Line(points={
          {-59,70},{-40,70},{-40,16},{38,16}}, color={0,0,127}));
  connect(TSecCon.y, dryCoiAirToAirCal1.TDryBulSecIn) annotation (Line(points={
          {-59,10},{-20,10},{-20,11.6667},{38.3333,11.6667}}, color={0,0,127}));
  connect(V_flowCon.y, dryCoiAirToAirCal1.VPri_flow) annotation (Line(points={{
          -59,-50},{0,-50},{0,8},{38,8}}, color={0,0,127}));
  connect(V_flowCon.y, dryCoiAirToAirCal1.VSec_flow) annotation (Line(points={{
          -59,-50},{0,-50},{0,4},{38,4}}, color={0,0,127}));
  connect(TPriCon.y,dryCoiAirToAirCal2. TDryBulPriIn) annotation (Line(points={{-59,70},
          {-40,70},{-40,-24},{38,-24}},                         color={0,0,127}));
  connect(TSecCon.y,dryCoiAirToAirCal2. TDryBulSecIn) annotation (Line(points={{-59,10},
          {-20,10},{-20,-28},{38,-28}},                         color={0,0,127}));
  connect(V_flowCon.y,dryCoiAirToAirCal2. VPri_flow) annotation (Line(points={{-59,-50},
          {0,-50},{0,-32},{38,-32}},                    color={0,0,127}));
  connect(V_flowCon.y,dryCoiAirToAirCal2. VSec_flow) annotation (Line(points={{-59,-50},
          {0,-50},{0,-36},{38,-36}},                              color={0,0,127}));
  annotation (experiment(
      StopTime=3600,
      Interval=60,
      __Dymola_Algorithm="Dassl"));
end DryCoilAirToAirCalculation;
