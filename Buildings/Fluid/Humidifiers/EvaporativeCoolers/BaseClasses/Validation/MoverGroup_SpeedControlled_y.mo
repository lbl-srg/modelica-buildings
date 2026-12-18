within Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.Validation;
model MoverGroup_SpeedControlled_y
  "Validate a group of three pumps against three pumps connected in parallel"
  extends Modelica.Icons.Example;

  package Medium = Buildings.Media.Water "Medium model";

  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal=6
    "Nominal total mass flow rate used to size the flow resistances";
  parameter Modelica.Units.SI.PressureDifference dp_nominal=20000
    "Resistance pressure drop at the nominal total mass flow rate";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.MoverGroup_SpeedControlled_y
    pumGro(
      redeclare package Medium = Medium,
      nMovers=3,
      redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8 per,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      use_riseTime=false) "Group of three pumps"
    annotation (Placement(transformation(extent={{-30,80},{-10,100}})));

  Buildings.Fluid.Movers.SpeedControlled_y pum1(
    redeclare package Medium = Medium,
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8 per,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    use_riseTime=false) "Reference pump 1"
    annotation (Placement(transformation(extent={{-30,20},{-10,40}})));
  Buildings.Fluid.Movers.SpeedControlled_y pum2(
    redeclare package Medium = Medium,
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8 per,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    use_riseTime=false) "Reference pump 2"
    annotation (Placement(transformation(extent={{-30,-20},{-10,0}})));
  Buildings.Fluid.Movers.SpeedControlled_y pum3(
    redeclare package Medium = Medium,
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8 per,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    use_riseTime=false) "Reference pump 3"
    annotation (Placement(transformation(extent={{-30,-60},{-10,-40}})));

  Buildings.Fluid.Sources.Boundary_pT souGro(
    redeclare package Medium = Medium,
    T=293.15,
    nPorts=1) "Pressure boundary for the pump group"
    annotation (Placement(transformation(extent={{-90,80},{-70,100}})));
  Buildings.Fluid.Sources.Boundary_pT sinGro(
    redeclare package Medium = Medium,
    T=293.15,
    nPorts=1) "Pressure boundary downstream of the pump group"
    annotation (Placement(transformation(extent={{100,80},{80,100}})));
  Buildings.Fluid.FixedResistances.PressureDrop resGro(
    redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal) "Flow resistance in the group circuit"
    annotation (Placement(transformation(extent={{20,80},{40,100}})));

  Buildings.Fluid.Sources.Boundary_pT souPar(
    redeclare package Medium = Medium,
    T=293.15,
    nPorts=3) "Common pressure boundary for the reference pumps"
    annotation (Placement(transformation(extent={{-90,-30},{-70,-10}})));
  Buildings.Fluid.Sources.Boundary_pT sinPar(
    redeclare package Medium = Medium,
    T=293.15,
    nPorts=1) "Pressure boundary downstream of the reference pumps"
    annotation (Placement(transformation(extent={{100,-30},{80,-10}})));
  Buildings.Fluid.FixedResistances.PressureDrop resPar(
    redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal) "Common flow resistance in the reference circuit"
    annotation (Placement(transformation(extent={{20,-30},{40,-10}})));

  Modelica.Blocks.Sources.Ramp spe(
    height=1,
    duration=1,
    offset=0,
    startTime=0) "Normalized speed shared by all four pump models"
    annotation (Placement(transformation(extent={{-90,120},{-70,140}})));

  Modelica.Units.SI.Power PElePar=pum1.P+pum2.P+pum3.P
    "Total electrical power of the three reference pumps";
  Modelica.Units.SI.MassFlowRate mFloPar=
    pum1.m_flow+pum2.m_flow+pum3.m_flow
    "Total water mass flow rate of the three reference pumps";
  Modelica.Units.SI.PressureDifference err_dp=max({
    abs(pumGro.dpMachine-pum1.dpMachine),
    abs(pumGro.dpMachine-pum2.dpMachine),
    abs(pumGro.dpMachine-pum3.dpMachine)})
    "Maximum pressure-rise difference between the group and reference pumps";
  Modelica.Units.SI.Power err_P=abs(pumGro.P-PElePar)
    "Difference in total electrical power";
  Modelica.Units.SI.MassFlowRate err_m_flow=abs(pumGro.m_flow-mFloPar)
    "Difference in total water mass flow rate";

equation
  connect(souGro.ports[1],pumGro.port_a)
    annotation (Line(points={{-70,90},{-30,90}},color={0,127,255}));
  connect(pumGro.port_b,resGro.port_a)
    annotation (Line(points={{-10,90},{20,90}},color={0,127,255}));
  connect(resGro.port_b,sinGro.ports[1])
    annotation (Line(points={{40,90},{80,90}},color={0,127,255}));

  connect(souPar.ports[1],pum1.port_a)
    annotation (Line(points={{-70,-20},{-52,-20},{-52,30},{-30,30}},color={0,127,255}));
  connect(souPar.ports[2],pum2.port_a)
    annotation (Line(points={{-70,-20},{-52,-20},{-52,-10},{-30,-10}},color={0,127,255}));
  connect(souPar.ports[3],pum3.port_a)
    annotation (Line(points={{-70,-20},{-52,-20},{-52,-50},{-30,-50}},color={0,127,255}));
  connect(pum1.port_b,resPar.port_a)
    annotation (Line(points={{-10,30},{0,30},{0,-20},{20,-20}},color={0,127,255}));
  connect(pum2.port_b,resPar.port_a)
    annotation (Line(points={{-10,-10},{20,-10},{20,-20}},color={0,127,255}));
  connect(pum3.port_b,resPar.port_a)
    annotation (Line(points={{-10,-50},{0,-50},{0,-20},{20,-20}},color={0,127,255}));
  connect(resPar.port_b,sinPar.ports[1])
    annotation (Line(points={{40,-20},{80,-20}},color={0,127,255}));

  connect(spe.y,pumGro.y)
    annotation (Line(points={{-69,130},{-20,130},{-20,102}},color={0,0,127}));
  connect(spe.y,pum1.y)
    annotation (Line(points={{-69,130},{-45,130},{-45,42},{-20,42}},color={0,0,127}));
  connect(spe.y,pum2.y)
    annotation (Line(points={{-69,130},{-45,130},{-45,2},{-20,2}},color={0,0,127}));
  connect(spe.y,pum3.y)
    annotation (Line(points={{-69,130},{-45,130},{-45,-38},{-20,-38}},color={0,0,127}));

  assert(err_dp < max(1E-6,1E-6*abs(pumGro.dpMachine)),
    "The group and reference pumps have different pressure rises. Maximum error: "
    + String(err_dp) + " Pa");
  assert(err_P < max(1E-6,1E-6*abs(pumGro.P)),
    "The group and reference pumps have different total electrical power. Error: "
    + String(err_P) + " W");
  assert(err_m_flow < max(1E-9,1E-6*abs(pumGro.m_flow)),
    "The group and reference pumps have different total water flow rates. Error: "
    + String(err_m_flow) + " kg/s");

  annotation (
    Diagram(coordinateSystem(preserveAspectRatio=true,extent={{-100,-100},{160,160}})),
    experiment(
      StopTime=1,
      Tolerance=1e-08,
      __Dymola_Algorithm="Dassl"),
    __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/BaseClasses/Validation/MoverGroup_SpeedControlled_y.mos"
      "Simulate and plot"),
    Documentation(info="<html>
<p>
This model validates
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.MoverGroup_SpeedControlled_y\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.MoverGroup_SpeedControlled_y</a>
against three explicit
<a href=\"modelica://Buildings.Fluid.Movers.SpeedControlled_y\">
Buildings.Fluid.Movers.SpeedControlled_y</a>
pump models connected in parallel.
The grouped model has <code>nMovers=3</code>.
All four pump models use water and the single-pump performance data from
<a href=\"modelica://Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8\">
Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8</a>.
</p>
<p>
The grouped pump and the three parallel reference pumps are in separate,
equivalent hydraulic circuits. Both circuits have the same pressure boundaries
and the same downstream water resistance. Consequently, the differential
pressure across each configuration is determined by its own hydraulic
simulation rather than being prescribed to be equal.
The resistances have a pressure drop of <code>dp_nominal</code> at the total
mass flow rate <code>m_flow_nominal</code>.
The common normalized speed input increases linearly from zero to one during
the one-second simulation.
All pump models use steady-state fluid balances and have speed filtering
disabled, so they receive exactly the same speed signal.
</p>
<p>
Assertions verify that the differential pressure of the grouped pump equals
that of each reference pump, that <code>pumGro.P</code> equals the sum of the
reference pump powers <code>PElePar</code>, and that
<code>pumGro.m_flow</code> equals the sum of the reference pump water mass
flow rates <code>mFloPar</code>.
The assertions use a relative tolerance of <i>10<sup>-6</sup></i>, with small
absolute tolerances near zero.
</p>
<p>
The validation generates three subplots showing the differential pressures,
the grouped and reference total electrical powers, and the grouped and
reference total water mass flow rates. Curves for the grouped model and the
reference configuration overlap if the aggregation is correct.
</p>
</html>", revisions="<html>
<ul>
<li>
December 14, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end MoverGroup_SpeedControlled_y;
