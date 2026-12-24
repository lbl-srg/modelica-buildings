within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.Validation;
model WetCoilAirToAirWithBasin "Validation model for an air-to-air wet coil"
  extends Modelica.Icons.Example;

  final package MediumA = Buildings.Media.Air
    "Moist air medium";

  parameter Modelica.Units.SI.MassFlowRate m1_flow_nominal=2*1.225
    "Primary nominal mass flow rate";

  parameter Modelica.Units.SI.MassFlowRate m2_flow_nominal=1*1.225
    "Secondary nominal mass flow rate";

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
    annotation (Placement(transformation(origin={-2,0}, extent={{-10,-10},{10,10}})));

  Buildings.Fluid.Sources.Boundary_pT sin(
    redeclare final package Medium = MediumA,
    final nPorts=1)
    "Sink for primary airflow"
    annotation (Placement(transformation(origin={130,0}, extent={{10,-10},{-10,10}})));

  Buildings.Fluid.Sources.Boundary_pT sin1(
    redeclare final package Medium = MediumA,
    final nPorts=1)
    "Sink for secondary airflow"
    annotation (Placement(transformation(origin={130,-40}, extent={{10,-10},{-10,10}})));

  Buildings.Fluid.Sources.MassFlowSource_T souPri(
    redeclare final package Medium = MediumA,
    final use_T_in=true,
    final use_Xi_in=true,
    final use_m_flow_in=true,
    final nPorts=1)
    "Source for primary flow"
    annotation (Placement(transformation(origin={-50,30}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.CombiTimeTable combiTimeTable(
    final columns=2:12,
    final fileName=ModelicaServices.ExternalReferences.loadResource("modelica://Buildings/Resources/Data/Fluid/Humidifiers/EvaporativeCoolers/IndirectWet/IndirectWet.dat"),
    final tableName = "EnergyPlus",
    final tableOnFile = true,
    final timeScale = 1)
    "Table input from EnergyPlus"
    annotation (Placement(transformation(origin={-170,90}, extent={{-10,-10},{10,10}})));

  Buildings.Fluid.Sensors.TemperatureTwoPort senTem(
    redeclare final package Medium = MediumA,
    final m_flow_nominal=m1_flow_nominal)
    "Outlet air drybulb temperature sensor"
    annotation (Placement(transformation(origin={30,20}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Math.UnitConversions.From_degC from_degCPriIn
    "Primary air inlet temperature to Kelvin"
    annotation (Placement(transformation(origin={-110,50}, extent={{-10,-10},{10,10}})));

  Buildings.Fluid.Sensors.MassFractionTwoPort senMasFra(
    redeclare final package Medium = MediumA,
    final m_flow_nominal=m1_flow_nominal)
    "Measured primary outlet air mass fraction"
    annotation (Placement(transformation(origin={60,20}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Math.Mean TOut_mean(
    final f=1/600)
    "Measured outlet air drybulb temperature mean"
    annotation (Placement(transformation(origin={90,90}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Math.Mean XOut_mean(
    final f=1/600)
    "Measured primary outlet air mass fraction mean"
    annotation (Placement(transformation(origin={90,60}, extent={{-10,-10},{10,10}})));

  Buildings.Fluid.Sources.MassFlowSource_T souSec(
    redeclare final package Medium = MediumA,
    final use_T_in=true,
    final use_Xi_in=true,
    final use_m_flow_in=true,
    final nPorts=1)
    "Secondary air source"
    annotation (Placement(transformation(origin={-50,-60}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Math.UnitConversions.From_degC from_degCSecIn
    "Secondary air inlet temperature to Kelvin"
    annotation (Placement(transformation(origin={-110,-80}, extent={{-10,-10},{10,10}})));

  Buildings.Utilities.Psychrometrics.ToTotalAir toTotAirPriIn
    "Primary inlet air mass fraction"
    annotation (Placement(transformation(extent={{-120,0},{-100,20}})));

  Buildings.Utilities.Psychrometrics.ToTotalAir toTotAirSecIn
    "Secondary inlet air mass fraction"
    annotation (Placement(transformation(extent={{-120,-130},{-100,-110}})));

  Buildings.Utilities.Psychrometrics.ToTotalAir toTotAirPriOut
    "Primary outlet air mass fraction"
    annotation (Placement(transformation(extent={{-60,80},{-40,100}})));

  Modelica.Blocks.Math.UnitConversions.To_degC to_degC
    "Measured outlet air temperature to degree C"
    annotation (Placement(transformation(extent={{40,80},{60,100}})));

  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con(
    final k=m2_flow_nominal)
    "Mass flowrate for secondary fluid"
    annotation (Placement(transformation(extent={{-120,-40},{-100,-20}})));

  Modelica.Blocks.Sources.BooleanConstant wetModSig(final k=true)
    "Wet-mode selection matching the EnergyPlus reference simulation"
    annotation (Placement(transformation(extent={{-80,130},{-60,150}})));

equation
  connect(wetModSig.y, wetCoiAirToAirWitBas.wetMod) annotation (Line(points={{-59,
          140},{-30,140},{-30,0},{-14,0}}, color={255,0,255}));
  connect(combiTimeTable.y[5], from_degCPriIn.u) annotation (
    Line(points={{-159,90},{-140,90},{-140,50},{-122,50}},  color = {0, 0, 127}));
  connect(from_degCPriIn.y, souPri.T_in) annotation (
    Line(points={{-99,50},{-90,50},{-90,34},{-62,34}}, color = {0, 0, 127}));
  connect(senMasFra.X, XOut_mean.u) annotation (
    Line(points = {{60, 31}, {60, 60}, {78, 60}}, color = {0, 0, 127}));
  connect(from_degCSecIn.y, souSec.T_in) annotation (
    Line(points={{-99,-80},{-90,-80},{-90,-56},{-62,-56}}, color = {0, 0, 127}));
  connect(wetCoiAirToAirWitBas.port_b1, senTem.port_a) annotation (Line(points={
          {8,6},{12,6},{12,20},{20,20}}, color={0,127,255}));
  connect(combiTimeTable.y[6], toTotAirPriIn.XiDry) annotation (
    Line(points={{-159,90},{-150,90},{-150,10},{-121,10}}, color = {0, 0, 127}));
  connect(toTotAirPriIn.XiTotalAir, souPri.Xi_in[1]) annotation (
    Line(points={{-99,10},{-80,10},{-80,26},{-62,26}}, color = {0, 0, 127}));
  connect(toTotAirSecIn.XiTotalAir, souSec.Xi_in[1]) annotation (
    Line(points={{-99,-120},{-80,-120},{-80,-64},{-62,-64}}, color = {0, 0, 127}));
  connect(senTem.port_b, senMasFra.port_a) annotation (
    Line(points = {{40, 20}, {50, 20}}, color = {0, 127, 255}));
  connect(combiTimeTable.y[8], toTotAirPriOut.XiDry) annotation (
    Line(points={{-159,90},{-61,90}}, color = {0, 0, 127}));
  connect(combiTimeTable.y[9], souPri.m_flow_in) annotation (
    Line(points={{-159,90},{-80,90},{-80,38},{-62,38}}, color = {0, 0, 127}));
  connect(senMasFra.port_b, sin.ports[1]) annotation (
    Line(points={{70,20},{100,20},{100,0},{120,0}}, color = {0, 127, 255}));
  connect(to_degC.y, TOut_mean.u) annotation (
    Line(points = {{61, 90}, {78, 90}}, color = {0, 0, 127}));
  connect(to_degC.u, senTem.T) annotation (
    Line(points = {{38, 90}, {30, 90}, {30, 31}}, color = {0, 0, 127}));
  connect(con.y, souSec.m_flow_in) annotation (
    Line(points={{-98,-30},{-90,-30},{-90,-52},{-62,-52}}, color = {0, 0, 127}));
  connect(combiTimeTable.y[1], from_degCSecIn.u) annotation (
    Line(points={{-159,90},{-140,90},{-140,-80},{-122,-80}}, color = {0, 0, 127}));
  connect(combiTimeTable.y[11], toTotAirSecIn.XiDry) annotation (
    Line(points={{-159,90},{-150,90},{-150,-120},{-121,-120}}, color = {0, 0, 127}));
  connect(wetCoiAirToAirWitBas.port_b2, sin1.ports[1]) annotation (Line(points={
          {8,-6},{40,-6},{40,-40},{120,-40}}, color={0,127,255}));
  connect(souPri.ports[1], wetCoiAirToAirWitBas.port_a1) annotation (Line(
        points={{-40,30},{-20,30},{-20,6},{-12,6}}, color={0,127,255}));
  connect(souSec.ports[1], wetCoiAirToAirWitBas.port_a2) annotation (Line(
        points={{-40,-60},{-20,-60},{-20,-6},{-12,-6}}, color={0,127,255}));

annotation (
  Diagram(coordinateSystem(extent = {{-200, -180}, {180, 180}})),
  Icon(coordinateSystem(extent = {{-100, -100}, {100, 100}})),
  experiment(
      StartTime=350000,
      StopTime=604800,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
  __Dymola_Commands(file = "modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/WetCoils/Validation/WetCoilAirToAirWithBasin.mos" "Simulate and plot"),
  Documentation(info = "<html>
<p>
This model validates the air-to-air wet coil with water basin
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAirWithBasin</a>
by comparing its primary-air outlet dry-bulb temperature and water mass fraction
with EnergyPlus results. The basin and recirculation pump are included in the
simulated component, and the evaporated-water flow calculated by the wet coil is
used as the evaporation input to the basin.
</p>
<p>
The EnergyPlus results were generated using the example file
<code>IndirectWet.idf</code> from EnergyPlus 23.1 and are stored in
<code>IndirectWet.dat</code>. They provide the time-varying primary and secondary
inlet conditions and the primary inlet mass flow rate used as Modelica inputs.
The secondary mass flow rate is held at <code>m2_flow_nominal</code>. For
comparison with the reference data, the Modelica primary outlet temperature and
water mass fraction are averaged over 600 seconds.
</p>
<p>
The component input <code>wetMod</code> is held at <code>true</code> throughout
the simulation. The coil therefore uses <code>maxEffWet=0.8</code>, matching the
indirect wet-coil reference simulation, and the basin operates in wet mode. The
dry-mode selection and the effectiveness-NTU calculation are tested separately in
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.Validation.WetCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.Validation.WetCoilAirToAirCalculation</a>.
</p>
<p>
EnergyPlus reports humidity ratios as mass of water vapor per mass of dry air,
whereas <code>Buildings.Media.Air</code> uses water mass per mass of total moist
air. EnergyPlus temperatures are in degrees Celsius, whereas Modelica uses
Kelvin. Conversion blocks in this validation model account for both differences.
</p>
<p>
The validation script generates three subplots:
</p>
<ul>
<li>
Subplot 1 shows the time-varying primary inlet air mass flow rate
<code>souPri.m_flow_in</code> obtained from EnergyPlus and prescribed to the
Modelica component.
</li>
<li>
Subplot 2 compares the primary outlet air dry-bulb temperature from Modelica
(<code>TOut_mean.y</code>) with EnergyPlus
(<code>combiTimeTable.y[7]</code>). The Modelica result converges towards and
then tracks the EnergyPlus result during continuous operation.
</li>
<li>
Subplot 3 compares the primary outlet water mass fraction from Modelica
(<code>XOut_mean.y</code>) with the converted EnergyPlus value
(<code>toTotAirPriOut.XiTotalAir</code>). The Modelica result again converges
towards and then closely tracks the EnergyPlus result.
</li>
</ul>
<p>
The comparison shows that the expanded component retains the air-side response
of the wet-coil model for the reference case with time-varying primary airflow.
The EnergyPlus comparison covers the primary-air outlet only. There is no
reference data here for the diagnostic secondary outlet temperature, evaporation
rate, basin water level, blowdown, make-up water, or pump power, so these
quantities are not validated by this example.
</p>
</html>", revisions = "<html>
<ul>
<li>
December 22, 2026 by Weiping Huang:<br/>
Updated the cross-reference to the dry-mode effectiveness-NTU validation.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Updated the component parameters for separate wet and dry maximum efficiencies and
connected the wet-mode Boolean input so that the reference simulation remains in wet mode.
</li>
<li>
December 18, 2026 by Weiping Huang:<br/>
Improved documentation by specifying that this model represents an air-to-air wet
coil, rather than a full indirect wet evaporative cooler.
</li>
<li>
September 29, 2023 by Karthikeya Devaprasad:<br/>
First implementation.
</li>
</ul>
</html>"));
end WetCoilAirToAirWithBasin;
