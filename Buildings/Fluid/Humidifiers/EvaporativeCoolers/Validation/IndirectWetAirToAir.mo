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
This model validates
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir</a>.
</p>
<p>
The validation considers the cooler operating in the wet mode at full fan speed,
with constant primary air inlet conditions and time-varying outdoor air conditions
for the secondary air.
</p>
<p>
The outdoor air conditions are obtained from the Denver TMY3 weather file.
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
