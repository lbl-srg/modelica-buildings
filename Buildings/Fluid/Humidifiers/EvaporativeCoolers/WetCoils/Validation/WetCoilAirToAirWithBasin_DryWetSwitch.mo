within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.Validation;
model WetCoilAirToAirWithBasin_DryWetSwitch
  "Validation model for the secondary outlet air of the wet coil in wet and dry mode"
  extends Modelica.Icons.Example;

  final package MediumA = Buildings.Media.Air "Moist air medium";

  parameter Modelica.Units.SI.MassFlowRate m1_flow_nominal=2.45
    "Primary nominal mass flow rate";
  parameter Modelica.Units.SI.MassFlowRate m2_flow_nominal=2.45
    "Secondary nominal mass flow rate";
  parameter Modelica.Units.SI.AbsolutePressure pOut=85000
    "Pressure at the outlets, set below standard pressure to test the pressure dependency";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin wetCoiAirToAirWitBas(
    final dp1_nominal=200,
    final dp2_nominal=200,
    final m1_flow_nominal=m1_flow_nominal,
    final m2_flow_nominal=m2_flow_nominal,
    basHei=0.5,
    basBasAre=2,
    mMakUpWat_flow_nominal=0.5,
    mRecLoo_flow_nominal=1.261,
    dpRecLoo_nominal(displayUnit="Pa") = 40000,
    cycCon=4,
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8
      perRecPum) "Air-to-air wet coil with basin"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Buildings.Fluid.Sources.MassFlowSource_T souPri(
    redeclare final package Medium = MediumA,
    final m_flow=m1_flow_nominal,
    final T=308.15,
    final X={0.012,0.988},
    final nPorts=1)
    "Source for primary air"
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  Buildings.Fluid.Sources.MassFlowSource_T souSec(
    redeclare final package Medium = MediumA,
    final use_m_flow_in=true,
    final use_T_in=true,
    final X={0.008,0.992},
    final nPorts=1)
    "Source for secondary air"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  Buildings.Fluid.Sources.Boundary_pT sin(
    redeclare final package Medium = MediumA,
    final p=pOut,
    final X={0.02,0.98},
    final nPorts=2)
    "Sink for primary and secondary air"
    annotation (Placement(transformation(extent={{130,-10},{110,10}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort senTemPriOut(
    redeclare final package Medium = MediumA,
    final m_flow_nominal=m1_flow_nominal,
    final tau=0)
    "Primary outlet air temperature"
    annotation (Placement(transformation(extent={{30,20},{50,40}})));
  Buildings.Fluid.Sensors.TemperatureTwoPort senTemSecOut(
    redeclare final package Medium = MediumA,
    final m_flow_nominal=m2_flow_nominal,
    final tau=0)
    "Secondary outlet air temperature"
    annotation (Placement(transformation(extent={{30,-50},{50,-30}})));
  Buildings.Fluid.Sensors.MassFractionTwoPort senMasFraSecOut(
    redeclare final package Medium = MediumA,
    final m_flow_nominal=m2_flow_nominal,
    final tau=0)
    "Secondary outlet air water mass fraction"
    annotation (Placement(transformation(extent={{70,-50},{90,-30}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse wetMod(
    final width=0.5,
    final period=3600,
    final shift=0)
    "Operating mode: wet in the first half and dry in the second half of the simulation"
    annotation (Placement(transformation(extent={{-120,60},{-100,80}})));
  Modelica.Blocks.Sources.Ramp TSecIn(
    final height=15,
    final duration=3600,
    final offset=293.15)
    "Secondary inlet air temperature"
    annotation (Placement(transformation(extent={{-120,-60},{-100,-40}})));
  Modelica.Blocks.Sources.Sine mSec_flow(
    amplitude=0.4*m2_flow_nominal,
    final f=1/900,
    offset=0.6*m2_flow_nominal)
    "Secondary air mass flow rate"
    annotation (Placement(transformation(extent={{-120,-20},{-100,0}})));

  Modelica.Units.SI.TemperatureDifference dTSecOut=
    senTemSecOut.T - wetCoiAirToAirWitBas.TDryBulSecOut
    "Difference between temperature at port_b2 and calculated outlet temperature";
  Modelica.Units.SI.MassFlowRate dmWat_flow=
    souSec.m_flow_in*(senMasFraSecOut.X - souSec.X[1])
    - wetCoiAirToAirWitBas.mEvaWat_flow
    "Residual of the secondary air water balance";
  Modelica.Units.SI.HeatFlowRate dH_flow=
    souPri.m_flow*(
      inStream(wetCoiAirToAirWitBas.port_a1.h_outflow)
      - wetCoiAirToAirWitBas.port_b1.h_outflow)
    + souSec.m_flow_in*(
      inStream(wetCoiAirToAirWitBas.port_a2.h_outflow)
      - wetCoiAirToAirWitBas.port_b2.h_outflow)
    + wetCoiAirToAirWitBas.mEvaWat_flow
      *MediumA.enthalpyOfLiquid(wetCoiAirToAirWitBas.TWatSpray)
    "Residual of the energy balance of both air streams and the evaporated water";

equation
  assert(abs(dTSecOut) < 1e-3,
    "The temperature at port_b2 must be equal to TDryBulSecOut.");
  assert(abs(dmWat_flow) < 1e-6,
    "The water added to the secondary air must be equal to mEvaWat_flow.");
  assert(abs(dH_flow) < 1,
    "Energy must be conserved between the two air streams and the evaporated water.");

  connect(wetMod.y, wetCoiAirToAirWitBas.wetMod) annotation (Line(points={{-98,70},
          {-20,70},{-20,0},{-12,0}}, color={255,0,255}));
  connect(mSec_flow.y, souSec.m_flow_in) annotation (Line(points={{-99,-10},{-80,
          -10},{-80,-32},{-62,-32}}, color={0,0,127}));
  connect(TSecIn.y, souSec.T_in) annotation (Line(points={{-99,-50},{-80,-50},{-80,
          -36},{-62,-36}}, color={0,0,127}));
  connect(souPri.ports[1], wetCoiAirToAirWitBas.port_a1) annotation (Line(
        points={{-40,30},{-30,30},{-30,6},{-10,6}}, color={0,127,255}));
  connect(souSec.ports[1], wetCoiAirToAirWitBas.port_a2) annotation (Line(
        points={{-40,-40},{-30,-40},{-30,-6},{-10,-6}}, color={0,127,255}));
  connect(wetCoiAirToAirWitBas.port_b1, senTemPriOut.port_a) annotation (Line(
        points={{10,6},{20,6},{20,30},{30,30}}, color={0,127,255}));
  connect(wetCoiAirToAirWitBas.port_b2, senTemSecOut.port_a) annotation (Line(
        points={{10,-6},{20,-6},{20,-40},{30,-40}}, color={0,127,255}));
  connect(senTemSecOut.port_b, senMasFraSecOut.port_a)
    annotation (Line(points={{50,-40},{70,-40}}, color={0,127,255}));
  connect(senTemPriOut.port_b, sin.ports[1]) annotation (Line(points={{50,30},{100,
          30},{100,-1},{110,-1}}, color={0,127,255}));
  connect(senMasFraSecOut.port_b, sin.ports[2]) annotation (Line(points={{90,-40},
          {100,-40},{100,1},{110,1}}, color={0,127,255}));

annotation (
  Diagram(coordinateSystem(extent={{-140,-100},{140,100}})),
  experiment(
      StopTime=3600,
      Tolerance=1e-06),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/WetCoils/Validation/WetCoilAirToAirWithBasin_DryWetSwitch.mos"
        "Simulate and plot"),
  Documentation(info="<html>
<p>
This model validates the secondary outlet air of
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin</a>
in the wet mode, which is active during the first half of the simulation, and
in the dry mode.
</p>
<p>
The secondary inlet air temperature and mass flow rate vary with time, and the air
pressure is below the standard atmospheric pressure. Assertions verify that
</p>
<ul>
<li>
the temperature at <code>port_b2</code> is equal to the output <code>TDryBulSecOut</code>,
</li>
<li>
the water added to the secondary air is equal to the output <code>mEvaWat_flow</code>, and
</li>
<li>
energy is conserved between the two air streams and the evaporated water.
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 22, 2026 by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end WetCoilAirToAirWithBasin_DryWetSwitch;
