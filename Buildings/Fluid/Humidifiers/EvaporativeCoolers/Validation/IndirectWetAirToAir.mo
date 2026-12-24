within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Validation;
model IndirectWetAirToAir
  "Indirect wet evaporative cooler for air to air heat exchange"
  extends Modelica.Icons.Example;

  final package MediumA=Buildings.Media.Air "Moist air medium";

  parameter
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir.Generic
    perIndWetAirToAirEvaCoo
    "Performance record for the indirect wet air-to-air evaporative cooler"
    annotation (Placement(transformation(extent={{120,100},{140,120}})));

  parameter Modelica.Units.SI.Temperature TPriIn=308.15
    "Primary air inlet dry-bulb temperature";
  final parameter Modelica.Units.SI.MassFraction XPriIn=
    perIndWetAirToAirEvaCoo.XPriIn
    "Primary air inlet water mass fraction per kilogram of total moist air";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir
    indWetEvaCoo(
      final perIndWetAirToAirEvaCoo(
        Q_flow_nominal(fixed=true),
        T_a1_nominal(fixed=true),
        T_a2_nominal(fixed=true),
        eps_nominal(fixed=true))=perIndWetAirToAirEvaCoo)
    "Indirect wet air-to-air evaporative cooler"
    annotation (Placement(transformation(extent={{-10,10},{10,30}})));

  Buildings.Fluid.Sources.MassFlowSource_T souPri(
    redeclare final package Medium=MediumA,
    final m_flow=perIndWetAirToAirEvaCoo.m1_flow_nominal,
    final T=TPriIn,
    final X={XPriIn,1 - XPriIn},
    final nPorts=1)
    "Prescribed primary air inlet conditions"
    annotation (Placement(transformation(extent={{-160,10},{-140,30}})));

  Buildings.Fluid.Sources.Boundary_pT sinPri(
    redeclare final package Medium=MediumA,
    final nPorts=1)
    "Sink for primary air"
    annotation (Placement(transformation(extent={{140,10},{120,30}})));

  Buildings.Fluid.Sensors.MassFlowRate senMasFlo(
    redeclare final package Medium=MediumA)
    "Primary air mass flow rate"
    annotation (Placement(transformation(extent={{-120,10},{-100,30}})));

  Buildings.Fluid.Sensors.TemperatureTwoPort senTemIn(
    redeclare final package Medium=MediumA,
    final m_flow_nominal=perIndWetAirToAirEvaCoo.m1_flow_nominal)
    "Primary air inlet dry-bulb temperature"
    annotation (Placement(transformation(extent={{-70,10},{-50,30}})));

  Buildings.Fluid.Sensors.TemperatureTwoPort senTemOut(
    redeclare final package Medium=MediumA,
    final m_flow_nominal=perIndWetAirToAirEvaCoo.m1_flow_nominal)
    "Primary air outlet dry-bulb temperature"
    annotation (Placement(transformation(extent={{40,10},{60,30}})));

  Buildings.Fluid.Sensors.MassFractionTwoPort senMasFra(
    redeclare final package Medium=MediumA,
    final m_flow_nominal=perIndWetAirToAirEvaCoo.m1_flow_nominal,
    final tau=0)
    "Primary air outlet water mass fraction"
    annotation (Placement(transformation(extent={{80,10},{100,30}})));

  Buildings.BoundaryConditions.WeatherData.ReaderTMY3 weaDat(
    final computeWetBulbTemperature=true,
    final filNam=ModelicaServices.ExternalReferences.loadResource(
      "modelica://Buildings/Resources/weatherdata/USA_CO_Denver.Intl.AP.725650_TMY3.mos"))
    "Weather data for outdoor secondary air"
    annotation (Placement(transformation(extent={{-160,-100},{-140,-80}})));

  Modelica.Blocks.Sources.BooleanConstant wetModSig(final k=true)
    "Wet-mode selection"
    annotation (Placement(transformation(extent={{-100,70},{-80,90}})));

  Buildings.Controls.OBC.CDL.Reals.Sources.Constant uFan(final k=1)
    "Full-speed fan control signal"
    annotation (Placement(transformation(extent={{-100,-40},{-80,-20}})));

equation
  connect(souPri.ports[1], senMasFlo.port_a)
    annotation (Line(points={{-140,20},{-120,20}}, color={0,127,255}));
  connect(senMasFlo.port_b, senTemIn.port_a)
    annotation (Line(points={{-100,20},{-70,20}}, color={0,127,255}));
  connect(senTemIn.port_b, indWetEvaCoo.port_a)
    annotation (Line(points={{-50,20},{-10,20}}, color={0,127,255}));
  connect(indWetEvaCoo.port_b, senTemOut.port_a)
    annotation (Line(points={{10,20},{40,20}}, color={0,127,255}));
  connect(senTemOut.port_b, senMasFra.port_a)
    annotation (Line(points={{60,20},{80,20}}, color={0,127,255}));
  connect(senMasFra.port_b, sinPri.ports[1])
    annotation (Line(points={{100,20},{120,20}}, color={0,127,255}));
  connect(wetModSig.y, indWetEvaCoo.wetMod)
    annotation (Line(points={{-79,80},{-30,80},{-30,24},{-10,24}},
      color={255,0,255}));
  connect(uFan.y, indWetEvaCoo.uFan)
    annotation (Line(points={{-79,-30},{-30,-30},{-30,16},{-10,16}},
      color={0,0,127}));
  connect(weaDat.weaBus, indWetEvaCoo.weaBus) annotation (Line(
      points={{-140,-90},{0,-90},{0,10}},
      color={255,204,51}, thickness=0.5));

  annotation (
    Diagram(coordinateSystem(extent={{-180,-120},{160,140}})),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}})),
    experiment(
      StartTime=15206400,
      StopTime=15292800,
      Interval=60,
      Tolerance=1e-6,
      __Dymola_Algorithm="Cvode"),
    __Dymola_Commands(file=
      "modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/Validation/IndirectWetAirToAir.mos"
      "Simulate and plot"),
    Documentation(info="<html>
<p>
This model exercises the complete indirect wet air-to-air evaporative cooler
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir</a>,
including its unfinned wet coil, water basin, recirculation pump group, fan group,
and outdoor-air boundary conditions.
</p>
<h4>Test setup</h4>
<p>
The primary boundary <code>souPri</code> supplies moist air at a constant
dry-bulb temperature of 35 &deg;C, the nominal primary mass flow rate, and a
water mass fraction of <code>XPriIn=0.01</code> kg/kg total air. Temperature and
mass-fraction sensors check the primary inlet and outlet streams. The primary
mass flow is measured by <code>senMasFlo</code>.
</p>
<p>
Outdoor secondary air is obtained from the Denver TMY3 weather file. The cooler
operates continuously in wet mode (<code>wetModSig.k=true</code>) with the fan
control input set to one (<code>uFan.k=1</code>). The generic performance record
supplies all component parameters. The simulation covers day 176 of the year,
from 15206400 s to 15292800 s.
</p>
<h4>Checks and plots</h4>
<p>
The primary outlet temperature demonstrates the indirect cooling effect. Its
water mass fraction remains unchanged because evaporation occurs only in the
secondary air stream. The calculated secondary outlet temperature, evaporated
water, basin makeup and blowdown, pump power, and fan power expose the coupled
water-system and fan behavior for inspection.
</p>
<p>
The <i>Simulate and plot</i> command generates five subplots:
</p>
<ol>
<li>Primary inlet and outlet temperatures, calculated secondary outlet
temperature, and outdoor dry- and wet-bulb temperatures.</li>
<li>Primary outlet water mass fraction.</li>
<li>Primary air mass flow rate and normalized fan control signal.</li>
<li>Evaporated, makeup, and blowdown water mass flow rates.</li>
<li>Fan-group and recirculation-pump-group electrical power.</li>
</ol>
<h4>Validation scope</h4>
<p>
This is a functional integration test, not a comparison with manufacturer data
for a complete cooler. The generic scalar parameters are engineering defaults.
The underlying wet-coil calculation has a separate comparison with EnergyPlus in
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.Validation.WetCoilAirToAirWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.Validation.WetCoilAirToAirWithBasin</a>.
The secondary outlet temperature and evaporation rate remain diagnostic outputs;
they are not validated here against independent measurements.
</p>
</html>",
revisions="<html>
<ul>
<li>
December 22, 2026, by Weiping Huang:<br/>
Updated the performance-record assignment for the nominal dry-coil parameters
required by the effectiveness-NTU calculation.
</li>
<li>
December 20, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end IndirectWetAirToAir;
