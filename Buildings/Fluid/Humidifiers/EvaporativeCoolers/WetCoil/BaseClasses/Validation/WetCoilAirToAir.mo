within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.Validation;
model WetCoilAirToAir "Validation of the WetCoilAirToAir block"
  extends Modelica.Icons.Example;

  parameter Real maxEffDry(
    unit="1")=0.65
    "Maximum efficiency of heat exchanger coil in dry mode";

  parameter Real maxEffWet(
    unit="1")=0.8
    "Maximum efficiency of heat exchanger coil in wet mode";

  parameter Real effRedCof(
    unit="1")=0.16
    "Effectiveness reduction coefficient for primary-to-secondary flow ratio";

  parameter Modelica.Units.SI.ThermodynamicTemperature TDryBulSup_nominal = 296.15
    "Nominal supply air drybulb temperature";

  parameter Modelica.Units.SI.ThermodynamicTemperature TWetBulSup_nominal = 289.3
    "Nominal supply air wetbulb temperature";

  parameter Modelica.Units.SI.VolumeFlowRate V_flow_nominal = 1
    "Nominal supply air volume flowrate";
  parameter Modelica.Units.SI.MassFraction XPriIn_nominal=0.01
    "Primary inlet water mass fraction per kilogram of total moist air";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir indWetCal(
    final maxEffDry=maxEffDry,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with time-varying primary air volume flowrate in wet mode"
    annotation (Placement(transformation(origin={70,50}, extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir indWetCal1(
    final maxEffDry=maxEffDry,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final phiSecOut=0.95,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with time-varying secondary air volume flowrate in wet mode"
    annotation (Placement(transformation(origin={70,10},extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir indWetCal2(
    final maxEffDry=maxEffDry,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with time-varying secondary air drybulb temperature in dry mode"
    annotation (Placement(transformation(origin={70,-30}, extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir indWetCal3(
    final maxEffDry=maxEffDry,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with time-varying secondary air wetbulb temperature in dry mode"
    annotation (Placement(transformation(origin={70,-90}, extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir indWetCal4(
    final maxEffDry=maxEffDry,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with negligible secondary airflow"
    annotation (Placement(transformation(origin={70,-130}, extent={{-10,-10},{10,
            10}})));

protected
  Modelica.Blocks.Sources.Constant TWetBulSupCon(k=TWetBulSup_nominal)
    "Constant wet bulb temperature signal"
    annotation (Placement(transformation(origin={-70,70}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.Constant TDryBulSupCon(k=TDryBulSup_nominal)
    "Constant drybulb temperature signal"
    annotation (Placement(transformation(origin={-70,30}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.Ramp TWetBulSupRam(
    duration=60,
    height=5,
    offset=TWetBulSup_nominal,
    startTime=0)
    "Ramp signal for wet-bulb temperature"
    annotation (Placement(transformation(origin={-70,-50}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.Ramp TDryBulSupRam(
    duration=60,
    height=15,
    offset=TDryBulSup_nominal,
    startTime=0)
    "Ramp signal for drybulb temperature"
    annotation (Placement(transformation(origin={-70,-100}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.Constant V_flowCon(k=V_flow_nominal)
    "Constant volume flowrate signal"
    annotation (Placement(transformation(origin={-70,-10}, extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.Ramp V_flowRam(
    duration=60,
    height=0.5,
    offset=V_flow_nominal,
    startTime=0)
    "Ramp signal for volume flowrate"
    annotation (Placement(transformation(origin={10,80},  extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.BooleanConstant wetModSig(final k=true)
    "Wet-mode selection for the first two calculation instances"
    annotation (Placement(transformation(origin={-30,90},  extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.BooleanConstant dryModSig(final k=false)
    "Wet-mode selection set to false for the third and fourth calculation instances"
    annotation (Placement(transformation(origin={10,-60},  extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Sources.Constant VSecLowCon(final k=0.0005)
    "Secondary-air volume flow rate below the zero-effectiveness threshold"
    annotation (Placement(transformation(origin={-70,-140},extent={{-10,-10},{10,10}})));

equation
  connect(wetModSig.y, indWetCal.wetMod) annotation (Line(points={{-19,90},{-10,
          90},{-10,55},{58.3333,55}},  color={255,0,255}));
  connect(wetModSig.y, indWetCal1.wetMod) annotation (Line(points={{-19,90},{
          -10,90},{-10,15},{58.3333,15}},
                                     color={255,0,255}));
  connect(dryModSig.y, indWetCal2.wetMod) annotation (Line(points={{21,-60},{40,
          -60},{40,-25},{58.3333,-25}},color={255,0,255}));
  connect(dryModSig.y, indWetCal3.wetMod) annotation (Line(points={{21,-60},{40,
          -60},{40,-85},{58.3333,-85}},color={255,0,255}));
  connect(TDryBulSupCon.y, indWetCal.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,58.3333},{58.3333,58.3333}},
                                      color={0,0,127}));
  connect(TDryBulSupCon.y, indWetCal.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,51.6667},{58.3333,51.6667}},
                                      color={0,0,127}));
  connect(TWetBulSupCon.y, indWetCal.TWetBulSecIn) annotation (Line(points={{-59,70},
          {-30,70},{-30,48.3333},{58.3333,48.3333}},
                                      color={0,0,127}));
  connect(V_flowRam.y, indWetCal.VPri_flow) annotation (Line(points={{21,80},{
          40,80},{40,45},{58.3333,45}},
                                color={0,0,127}));
  connect(V_flowCon.y, indWetCal.VSec_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,41.6667},{58.3333,41.6667}},
                                      color={0,0,127}));
  connect(TDryBulSupCon.y, indWetCal1.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,18.3333},{58.3333,18.3333}},
                                      color={0,0,127}));
  connect(TDryBulSupCon.y, indWetCal1.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,11.6667},{58.3333,11.6667}},
                                    color={0,0,127}));
  connect(TWetBulSupCon.y, indWetCal1.TWetBulSecIn) annotation (Line(points={{-59,70},
          {-30,70},{-30,8.33333},{58.3333,8.33333}},
                                        color={0,0,127}));
  connect(V_flowRam.y, indWetCal1.VSec_flow) annotation (Line(points={{21,80},{
          40,80},{40,1.66667},{58.3333,1.66667}},
                                  color={0,0,127}));
  connect(V_flowCon.y, indWetCal1.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,5},{58.3333,5}},
                                       color={0,0,127}));
  connect(TDryBulSupCon.y, indWetCal2.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-21.6667},{58.3333,-21.6667}},
                                            color={0,0,127}));
  connect(TDryBulSupRam.y, indWetCal2.TDryBulSecIn) annotation (Line(points={{-59,
          -100},{-34,-100},{-34,-28.3333},{58.3333,-28.3333}},
                                                color={0,0,127}));
  connect(TWetBulSupCon.y, indWetCal2.TWetBulSecIn) annotation (Line(points={{-59,70},
          {-30,70},{-30,-31.6667},{58.3333,-31.6667}},
                                            color={0,0,127}));
  connect(V_flowCon.y, indWetCal2.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-35},{58.3333,-35}},
                                         color={0,0,127}));
  connect(V_flowCon.y, indWetCal2.VSec_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-38.3333},{58.3333,-38.3333}},
                                         color={0,0,127}));
  connect(TDryBulSupCon.y, indWetCal3.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-81.6667},{58.3333,-81.6667}},
                                            color={0,0,127}));
  connect(TDryBulSupCon.y, indWetCal3.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-88.3333},{58.3333,-88.3333}},
                                            color={0,0,127}));
  connect(TWetBulSupRam.y, indWetCal3.TWetBulSecIn) annotation (Line(points={{-59,-50},
          {-44,-50},{-44,-91.6667},{58.3333,-91.6667}},
                                              color={0,0,127}));
  connect(V_flowCon.y, indWetCal3.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-95},{58.3333,-95}},
                                         color={0,0,127}));
  connect(V_flowCon.y, indWetCal3.VSec_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-98.3333},{58.3333,-98.3333}},
                                           color={0,0,127}));
  connect(wetModSig.y, indWetCal4.wetMod) annotation (Line(points={{-19,90},
          {-10,90},{-10,-125},{58.3333,-125}}, color={255,0,255}));
  connect(TDryBulSupCon.y, indWetCal4.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-121.6667},{58.3333,-121.6667}}, color={0,0,127}));
  connect(TDryBulSupCon.y, indWetCal4.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-128.3333},{58.3333,-128.3333}}, color={0,0,127}));
  connect(TWetBulSupCon.y, indWetCal4.TWetBulSecIn) annotation (Line(points={{-59,70},
          {-50,70},{-50,-131.6667},{58.3333,-131.6667}}, color={0,0,127}));
  connect(V_flowCon.y, indWetCal4.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-135},{58.3333,-135}}, color={0,0,127}));
  connect(VSecLowCon.y, indWetCal4.VSec_flow) annotation (Line(points={{-59,
          -140},{40,-140},{40,-138.333},{58.3333,-138.333}},
                                                         color={0,0,127}));
initial equation
  assert(abs(indWetCal4.eff) < 1e-12,
    "The effectiveness must be zero when the secondary-air volume flow rate is below the threshold.");
  assert(abs(indWetCal4.TDryBulPriOut - TDryBulSup_nominal) < 1e-12,
    "The primary-air outlet temperature must equal its inlet temperature when secondary airflow is below the threshold.");
  assert(abs(indWetCal4.TDryBulSecOut - TDryBulSup_nominal) < 1e-12,
    "The secondary-air outlet temperature must equal its inlet temperature when secondary airflow is below the threshold.");
  assert(abs(indWetCal4.mEvaWat_flow) < 1e-12,
    "There must be no evaporated water flow when secondary airflow is below the threshold.");

  assert(abs(indWetCal.TDryBulSecOut - 290.841301002334) < 1e-4,
    "Incorrect secondary outlet temperature at the nominal wet operating point with phiSecOut=1.");
  assert(abs(indWetCal.mEvaWat_flow - 0.004812820557248) < 1e-8,
    "Incorrect evaporated-water flow at the nominal wet operating point with phiSecOut=1.");
  assert(abs(indWetCal1.TDryBulSecOut - 291.377575854570) < 1e-4,
    "Incorrect secondary outlet temperature at the nominal wet operating point with phiSecOut=0.95.");
  assert(abs(indWetCal1.mEvaWat_flow - 0.004544833312323) < 1e-8,
    "Incorrect evaporated-water flow at the nominal wet operating point with phiSecOut=0.95.");

  assert(abs(indWetCal2.mEvaWat_flow) < 1e-12,
    "The evaporated-water flow must be zero in dry mode.");
  assert(abs(indWetCal2.TDryBulSecOut - 299.510550521172) < 1e-5,
    "The dry-mode secondary outlet temperature does not satisfy the heat balance.");

annotation (Documentation(info="<html>
<p>
This model validates
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.WetCoilAirToAir</a>,
which calculates the primary- and secondary-air outlet dry-bulb temperatures and the
evaporated liquid-water flow using inlet-air conditions, volume flow rates,
and empirically determined performance coefficients.
</p>
<p>
The first two instances use <code>wetMod=true</code> and therefore select
<code>maxEffWet</code>. Their respective secondary outlet relative humidity parameters
are <code>phiSecOut=1</code> and <code>phiSecOut=0.95</code>. The third and fourth instances
use <code>wetMod=false</code> and select <code>maxEffDry</code>. The fifth instance operates
in wet mode with zero secondary airflow. All instances use <code>effRedCof=0.16</code>.
Both mass flow rates are derived internally from the input volume flows using
<code>Buildings.Media.Air.dStp=1.2 kg/m3</code>. The secondary inlet water mass fraction
is derived from the secondary dry- and wet-bulb temperatures using the fixed pressure
101325 Pa. The primary inlet water mass fraction parameter has a default value of
<code>XPriIn=0.01</code>, and the spray-water temperature retains its default value
of 293.15 K. Thus, the validation exercises both
operating-mode selections and two outlet humidity levels.
</p>
<p>
This model considers five validation instances with:
</p>
<ul>
<li>
Time-varying primary fluid volume flowrate <code>VPri_flow</code>.
</li>
<li>
Time-varying secondary air volume flowrate <code>VSec_flow</code>.
</li>
<li>
Time-varying secondary air inlet drybulb temperature <code>TDryBulSecIn</code>.
</li>
<li>
Time-varying secondary air inlet wetbulb temperature <code>TWetBulSecIn</code>.
</li>
<li>
Negligible secondary-air volume flow rate, <code>VSec_flow=0.0005 m3/s</code>, below
<code>0.001 m3/s</code>. Initialization assertions
verify that <code>indWetCal4.eff=0</code> and that
<code>indWetCal4.TDryBulPriOut=TDryBulSup_nominal</code>.
</li>
</ul>
<p>
In each of the first four instances, only the input identified above varies with time;
the other physical inputs and the operating-mode signal are held constant.
</p>
<p>
Initialization assertions independently check the wet-mode
outlet temperatures and evaporation flows at 100% and 95% relative humidity, and the
dry-mode heat balance with zero evaporation. For the fifth instance, additional assertions
check zero effectiveness, zero evaporation, and unchanged primary and secondary temperatures.
</p>
<p>
The plots generated by the validation scripts show that the outlet primary fluid
drybulb temperature <code>TDryBulPriOut</code>, and hence the cooling rate,
changes as follows.
</p>
<ul>
<li>
On plot 1, an increasing <code>VPri_flow</code> leads to an increase in
<code>TDryBulPriOut</code>.
</li>
<li>
On plot 2, an increasing <code>VSec_flow</code> results in a decrease in
<code>TDryBulPriOut</code>.
</li>
<li>
On plot 3, an increasing <code>TDryBulSecIn</code> leads to a decrease in
<code>TDryBulPriOut.
</code></li>
<li>
On plot 4, an increasing <code>TWetBulSecIn</code> leads to an increase in
<code>TDryBulPriOut.</code>
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 19, 2026 by Weiping Huang:<br/>
Changed the primary inlet water mass fraction assignments to parameter bindings and
renamed the evaporated-water output to <code>mEvaWat_flow</code>.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Removed mass-flow, secondary-humidity and pressure assignments after these quantities
were made internal to the calculation block. Updated the nominal evaporation references
for mass flow calculated using a fixed air density of 1.2 kg/m3.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Added mass-flow, moisture and pressure inputs required for the secondary balances.
Added wet-mode cases at 100% and 95% outlet relative humidity and dry-mode and wet-mode
reference assertions for the secondary outlet temperature and evaporated-water flow.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Added a zero-secondary-airflow instance with assertions for zero effectiveness and
unchanged primary-air temperature.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Updated the validation for separate wet and dry maximum efficiencies. The first two
instances exercise wet mode and the last two exercise dry mode.
</li>
<li>
December 18, 2026 by Weiping Huang:<br/>
Improved documentation. Renamed the parameter <code>floRat</code> to
<code>effRedCof</code>.
</li>
<li>
September 29, 2023 by Karthikeya Devaprasad:<br/>
First implementation.
</li>
</ul>
</html>"),
experiment(
    StopTime=60,
    Interval=1,
      Tolerance=1e-6),
    __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/WetCoil/BaseClasses/Validation/WetCoilAirToAir.mos"
        "Simulate and plot"),
    Diagram(coordinateSystem(extent={{-100,-180},{100,120}})),
    Icon(coordinateSystem(extent={{-100,-180},{100,120}})));
end WetCoilAirToAir;
