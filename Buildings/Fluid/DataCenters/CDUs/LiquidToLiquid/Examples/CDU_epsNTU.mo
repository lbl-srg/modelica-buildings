within Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples;
model CDU_epsNTU "Example model of a CDU with varying load on the IT side"
  extends Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.BaseClasses.PartialCDU_epsNTU;

  package MediumChi = Buildings.Media.Water "Medium for chilled water loop";
  package MediumRac = Buildings.Media.Antifreeze.PropyleneGlycolWater(
    T_default=273.15 + 42,
    property_T=273.15 + 42,
    X_a=Buildings.Media.Antifreeze.Functions.PropyleneGlycolWater.volumeToMassFraction(
        phi=0.25,
        T=273.15 + 42))
    "Medium for rack";
  parameter Modelica.Units.SI.Power PRac = 48*132000
    "Total rack design power";
  parameter Modelica.Units.SI.Temperature TRac_a = 273.15+42
    "Supply coolant temperature to rack at design conditions";
  parameter Modelica.Units.SI.Temperature TRac_b = 273.15+47
    "Return coolant temperature from rack at design conditions";
  parameter Modelica.Units.SI.Temperature TChi_a = 273.15+36
    "Supply chilled water temperature to CDU at design conditions";
  parameter Modelica.Units.SI.Temperature TChi_b = 273.15+41
    "Return chilled water temperature from CDU at design conditions";

  parameter Modelica.Units.SI.MassFlowRate mRac_flow_nominal =
    PRac/(TRac_b-TRac_a)/MediumRac.cp_const
    "Rack mass flow rate at design conditions";
  parameter Modelica.Units.SI.MassFlowRate mChi_flow_nominal =
    PRac/(TChi_b-TChi_a)/MediumChi.cp_const
    "Chilled water mass flow rate at design conditions";
  parameter Modelica.Units.SI.PressureDifference dpRac_nominal(
    displayUnit="Pa") = 60000
    "Rack design pressure drop";
  parameter Modelica.Units.SI.PressureDifference dpHexChi_nominal(
    displayUnit="Pa")=80000
    "Heat exchanger design pressure drop on chiller side";

  parameter Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.Generic_epsNTU datCDU(
    Q_flow_nominal=-PRac,
    TRacOut_nominal=TRac_a,
    mPla_flow_nominal=mChi_flow_nominal,
    mRac_flow_nominal=mRac_flow_nominal,
    dpHexPla_nominal=dpHexChi_nominal,
    medPla=Buildings.Fluid.DataCenters.CDUs.Types.Media.Water,
    phiGlyPla=0,
    medRac=Buildings.Fluid.DataCenters.CDUs.Types.Media.PropyleneGlycol,
    phiGlyRac=0.25,
    TApp_nominal=6,
    dpPumpExt_nominal(displayUnit="Pa") = dpRac_nominal,
    pumpExtHead(
      V_flow=mRac_flow_nominal/datCDU.rhoRac_default*{0.000, 0.250, 0.500, 0.750, 1.000},
      dp=(dpRac_nominal + datCDU.dpHexRac_nominal + datCDU.dpFilRac_nominal)*{1.35, 1.32, 1.25, 1.15, 1.00}
        - {r^datCDU.nRac*datCDU.dpHexRac_nominal + r^datCDU.nFilRac*datCDU.dpFilRac_nominal
           for r in {0.000, 0.250, 0.500, 0.750, 1.000}}))
    "Data performance record for CDU"
    annotation (Placement(transformation(extent={{80,60},{100,80}})));
  parameter
    Buildings.Fluid.DataCenters.Racks.Liquid.Data.OCP_1kW_OAM_PG25
    datRac(
    PIT_nominal=PRac,
    m_flow_nominal=mRac_flow_nominal,
    dp_nominal=dpRac_nominal) "Rack performance data"
    annotation (Placement(transformation(extent={{80,-100},{100,-80}})));

  Buildings.Controls.OBC.CDL.Reals.Sources.Pulse uti(
    amplitude=0.4,
    width=0.5,
    period=3600,
    shift=900,
    offset=0.6)
    "Utilization of hardware"
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  Buildings.Fluid.DataCenters.Racks.Liquid.ColdPlateR_P
    rac(
    redeclare package Medium = MediumRac,
    allowFlowReversal=false,
    dat=datRac,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
    "Rack with cold plate heat exchangers, modeled for simplicity as one large rack"
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  Buildings.Fluid.Sources.Boundary_pT bou(
    redeclare package Medium = MediumChi,
    p(displayUnit="Pa") = 300000,
    T=TChi_b,
      nPorts=1) "Pressure boundary condition"
    annotation (Placement(transformation(extent={{110,110},{90,130}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort senTCDU_a(
    redeclare package Medium = MediumChi,
    allowFlowReversal=false,
    m_flow_nominal=mChi_flow_nominal,
    tau=0) "Chilled water supply temperature"
    annotation (Placement(transformation(extent={{-50,110},{-30,130}})));

  Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.CDU_epsNTU cdu(
    redeclare package MediumPla = MediumChi,
    redeclare package MediumRac = MediumRac,
    allowFlowReversalRac=false,
    final dat=datCDU,
    allowFlowReversalPla=false,
    yPum_start=1) "CDU, modeled for simplicity as one large CDU"
    annotation (Placement(transformation(extent={{-10,16},{10,36}})));
  Fluid.Sources.Boundary_pT sou(redeclare package Medium = MediumChi,
    p=300000 + 2*dpHexChi_nominal,
    T=TChi_a,
    nPorts=1)
    "Pressure boundary condition" annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-90,120})));
  Fluid.Sensors.TemperatureTwoPort senTCDU_b(
    redeclare package Medium = MediumChi,
    allowFlowReversal=false,
    m_flow_nominal=mChi_flow_nominal,
    tau=0) "Outlet temperature"
    annotation (Placement(transformation(extent={{30,110},{50,130}})));
  Fluid.Sensors.TemperatureTwoPort senTRac_a(
    redeclare package Medium = MediumRac,
    allowFlowReversal=false,
    m_flow_nominal=mRac_flow_nominal,
    tau=0) "Rack inlet temperature"
    annotation (Placement(transformation(extent={{-70,10},{-90,30}})));
  Fluid.Sensors.TemperatureTwoPort senTRac_b(
    redeclare package Medium = MediumRac,
    allowFlowReversal=false,
    m_flow_nominal=mRac_flow_nominal,
    tau=0) "Rack outlet temperature"
    annotation (Placement(transformation(extent={{80,10},{60,30}})));
  Controls.OBC.CDL.Reals.Sources.Constant dpSet(k=dpRac_nominal) "Set point for head"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  Controls.OBC.CDL.Reals.Sources.Constant TSetRacIn(k=TRac_a)
    "Set point for rack inlet temperature"
    annotation (Placement(transformation(extent={{-60,72},{-40,92}})));


  Modelica.Blocks.Math.Gain PITAir(
    k(final unit="W",
      min=0) = datRac.PIT_nominal,
    u(final unit="1"),
    y(final unit="W"))
    "Power consumption by the liquid-cooled IT equipment"
    annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
equation
  connect(dpSet.y, cdu.dpSet)
    annotation(Line(points={{-78,50},{-26,50},{-26,24},{-12,24}}, color={0,0,127}));
  connect(TSetRacIn.y, cdu.TSet)
    annotation(Line(points={{-78,80},{-24,80},{-24,28},{-12,28}}, color={0,0,127}));

  annotation(
    experiment(
      StopTime=7200,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/DataCenters/CDUs/LiquidToLiquid/Examples/CDU_epsNTU.mos"
      "Simulate and plot"),
    Diagram(
      coordinateSystem(extent={{-120,-120},{120,140}})),
    Icon(
      coordinateSystem(extent={{-100,-100},{100,100}})),
    Documentation(
      info="<html>
<p>
This example models a liquid-to-liquid coolant distribution unit (CDU) that
serves liquid-cooled racks using the built-in CDU controllers.
</p>
<p>
The model extends
<a href=\"modelica://Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.BaseClasses.PartialCDU_epsNTU\">
Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.BaseClasses.PartialCDU_epsNTU</a>,
which defines the IT load, propylene glycol rack loop, chilled water boundary
conditions, and CDU instance <code>cdu</code>.
Internal PI controllers in <code>cdu</code> regulate the chilled water valve to
track the rack supply temperature set point <code>TSetRacIn</code> and regulate
the pump speed to track the differential pressure set point <code>dpSet</code>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
November 24, 2026, by Michael Wetter:<br/>
Refactored to extend
<a href=\"modelica://Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.BaseClasses.PartialCDU_epsNTU\">
Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.BaseClasses.PartialCDU_epsNTU</a>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4905\">Buildings, #4905</a>.
</li>
<li>
November 13, 2026, by Michael Wetter:<br/>
Aligned <code>dpSet</code> with <code>dpRac_nominal</code>, updated <code>MediumRac</code>
reference temperatures, and used <code>datCDU.rhoRac_default</code> and a realistic
pump head curve in <code>datCDU</code>.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4926\">Buildings, #4926</a>.
</li>
<li>
December 23, 2025, by Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));
end CDU_epsNTU;
