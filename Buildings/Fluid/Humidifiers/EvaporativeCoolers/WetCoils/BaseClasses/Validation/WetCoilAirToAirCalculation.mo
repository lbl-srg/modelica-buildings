within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.Validation;
model WetCoilAirToAirCalculation "Validation of the WetCoilAirToAirCalculation block"
  extends Modelica.Icons.Example;

  parameter Buildings.Fluid.Types.HeatExchangerConfiguration configuration=
    Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed
    "Heat exchanger configuration in dry mode";

  parameter Real eps_nominal(
    unit="1",
    min=0,
    max=1)=0.65
    "Nominal dry heat exchanger effectiveness";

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

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation wetCoiAirToAirCal1(
    final configuration=configuration,
    final use_Q_flow_nominal=false,
    final VPri_flow_nominal=V_flow_nominal,
    final VSec_flow_nominal=V_flow_nominal,
    final eps_nominal=eps_nominal,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with time-varying primary air volume flowrate in wet mode"
    annotation (Placement(transformation(origin={70,50}, extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation wetCoiAirToAirCal2(
    final configuration=configuration,
    final use_Q_flow_nominal=false,
    final VPri_flow_nominal=V_flow_nominal,
    final VSec_flow_nominal=V_flow_nominal,
    final eps_nominal=eps_nominal,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final phiSecOut=0.95,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with time-varying secondary air volume flowrate in wet mode"
    annotation (Placement(transformation(origin={70,10},extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation wetCoiAirToAirCal3(
    final configuration=configuration,
    final use_Q_flow_nominal=false,
    final VPri_flow_nominal=V_flow_nominal,
    final VSec_flow_nominal=V_flow_nominal,
    final eps_nominal=eps_nominal,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with time-varying secondary air drybulb temperature in dry mode"
    annotation (Placement(transformation(origin={70,-30}, extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation wetCoiAirToAirCal4(
    final configuration=configuration,
    final use_Q_flow_nominal=false,
    final VPri_flow_nominal=V_flow_nominal,
    final VSec_flow_nominal=V_flow_nominal,
    final eps_nominal=eps_nominal,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with time-varying secondary air wetbulb temperature in dry mode"
    annotation (Placement(transformation(origin={70,-90}, extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation wetCoiAirToAirCal5(
    final configuration=configuration,
    final use_Q_flow_nominal=false,
    final VPri_flow_nominal=V_flow_nominal,
    final VSec_flow_nominal=V_flow_nominal,
    final eps_nominal=eps_nominal,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with negligible secondary airflow"
    annotation (Placement(transformation(origin={70,-130}, extent={{-10,-10},{10,
            10}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation wetCoiAirToAirCal6(
    final configuration=configuration,
    final use_Q_flow_nominal=false,
    final VPri_flow_nominal=V_flow_nominal,
    final VSec_flow_nominal=V_flow_nominal,
    final eps_nominal=eps_nominal,
    final maxEffWet=maxEffWet,
    final effRedCof=effRedCof,
    final phiSecOut=0.7,
    final XPriIn=XPriIn_nominal)
    "Calculation instance with increasingly humid secondary inlet air in wet mode"
    annotation (Placement(transformation(origin={70,-170}, extent={{-10,-10},{10,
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
  connect(wetModSig.y, wetCoiAirToAirCal1.wetMod) annotation (Line(points={{-19,90},{-10,
          90},{-10,55},{58.3333,55}},  color={255,0,255}));
  connect(wetModSig.y, wetCoiAirToAirCal2.wetMod) annotation (Line(points={{-19,90},{
          -10,90},{-10,15},{58.3333,15}},
                                     color={255,0,255}));
  connect(dryModSig.y, wetCoiAirToAirCal3.wetMod) annotation (Line(points={{21,-60},{40,
          -60},{40,-25},{58.3333,-25}},color={255,0,255}));
  connect(dryModSig.y, wetCoiAirToAirCal4.wetMod) annotation (Line(points={{21,-60},{40,
          -60},{40,-85},{58.3333,-85}},color={255,0,255}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal1.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,58.3333},{58.3333,58.3333}},
                                      color={0,0,127}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal1.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,51.6667},{58.3333,51.6667}},
                                      color={0,0,127}));
  connect(TWetBulSupCon.y, wetCoiAirToAirCal1.TWetBulSecIn) annotation (Line(points={{-59,70},
          {-30,70},{-30,48.3333},{58.3333,48.3333}},
                                      color={0,0,127}));
  connect(V_flowRam.y, wetCoiAirToAirCal1.VPri_flow) annotation (Line(points={{21,80},{
          40,80},{40,45},{58.3333,45}},
                                color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal1.VSec_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,41.6667},{58.3333,41.6667}},
                                      color={0,0,127}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal2.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,18.3333},{58.3333,18.3333}},
                                      color={0,0,127}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal2.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,11.6667},{58.3333,11.6667}},
                                    color={0,0,127}));
  connect(TWetBulSupCon.y, wetCoiAirToAirCal2.TWetBulSecIn) annotation (Line(points={{-59,70},
          {-30,70},{-30,8.33333},{58.3333,8.33333}},
                                        color={0,0,127}));
  connect(V_flowRam.y, wetCoiAirToAirCal2.VSec_flow) annotation (Line(points={{21,80},{
          40,80},{40,1.66667},{58.3333,1.66667}},
                                  color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal2.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,5},{58.3333,5}},
                                       color={0,0,127}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal3.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-21.6667},{58.3333,-21.6667}},
                                            color={0,0,127}));
  connect(TDryBulSupRam.y, wetCoiAirToAirCal3.TDryBulSecIn) annotation (Line(points={{-59,
          -100},{-34,-100},{-34,-28.3333},{58.3333,-28.3333}},
                                                color={0,0,127}));
  connect(TWetBulSupCon.y, wetCoiAirToAirCal3.TWetBulSecIn) annotation (Line(points={{-59,70},
          {-30,70},{-30,-31.6667},{58.3333,-31.6667}},
                                            color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal3.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-35},{58.3333,-35}},
                                         color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal3.VSec_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-38.3333},{58.3333,-38.3333}},
                                         color={0,0,127}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal4.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-81.6667},{58.3333,-81.6667}},
                                            color={0,0,127}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal4.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-88.3333},{58.3333,-88.3333}},
                                            color={0,0,127}));
  connect(TWetBulSupRam.y, wetCoiAirToAirCal4.TWetBulSecIn) annotation (Line(points={{-59,-50},
          {-44,-50},{-44,-91.6667},{58.3333,-91.6667}},
                                              color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal4.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-95},{58.3333,-95}},
                                         color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal4.VSec_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-98.3333},{58.3333,-98.3333}},
                                           color={0,0,127}));
  connect(wetModSig.y, wetCoiAirToAirCal5.wetMod) annotation (Line(points={{-19,90},
          {-10,90},{-10,-125},{58.3333,-125}}, color={255,0,255}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal5.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-121.6667},{58.3333,-121.6667}}, color={0,0,127}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal5.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-128.3333},{58.3333,-128.3333}}, color={0,0,127}));
  connect(TWetBulSupCon.y, wetCoiAirToAirCal5.TWetBulSecIn) annotation (Line(points={{-59,70},
          {-50,70},{-50,-131.6667},{58.3333,-131.6667}}, color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal5.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-135},{58.3333,-135}}, color={0,0,127}));
  connect(VSecLowCon.y, wetCoiAirToAirCal5.VSec_flow) annotation (Line(points={{-59,
          -140},{40,-140},{40,-138.333},{58.3333,-138.333}},
                                                         color={0,0,127}));
  connect(wetModSig.y, wetCoiAirToAirCal6.wetMod) annotation (Line(points={{-19,90},
          {-10,90},{-10,-165},{58.3333,-165}}, color={255,0,255}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal6.TDryBulPriIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-161.6667},{58.3333,-161.6667}}, color={0,0,127}));
  connect(TDryBulSupCon.y, wetCoiAirToAirCal6.TDryBulSecIn) annotation (Line(points={{-59,30},
          {-40,30},{-40,-168.3333},{58.3333,-168.3333}}, color={0,0,127}));
  connect(TWetBulSupRam.y, wetCoiAirToAirCal6.TWetBulSecIn) annotation (Line(points={{-59,-50},
          {-44,-50},{-44,-171.6667},{58.3333,-171.6667}}, color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal6.VPri_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-175},{58.3333,-175}}, color={0,0,127}));
  connect(V_flowCon.y, wetCoiAirToAirCal6.VSec_flow) annotation (Line(points={{-59,-10},
          {-20,-10},{-20,-178.3333},{58.3333,-178.3333}}, color={0,0,127}));

  when terminal() then
    assert(abs(wetCoiAirToAirCal3.eff - eps_nominal) < 1e-8,
      "The dry-mode effectiveness must equal eps_nominal at nominal air flow rates.");
    assert(abs(wetCoiAirToAirCal3.TDryBulPriOut - 305.9) < 1e-5,
      "Incorrect dry-mode final primary outlet temperature.");
    assert(abs(wetCoiAirToAirCal3.TDryBulSecOut - 301.4) < 1e-5,
      "Incorrect dry-mode final secondary outlet temperature.");
    assert(abs(wetCoiAirToAirCal4.TDryBulPriOut - TDryBulSup_nominal) < 1e-8,
      "The dry-mode primary outlet temperature must not depend on the secondary wet-bulb temperature.");
    assert(abs(wetCoiAirToAirCal4.TDryBulSecOut - TDryBulSup_nominal) < 1e-8,
      "The dry-mode secondary outlet temperature must equal its inlet when both dry-bulb inlet temperatures are equal.");
    assert(abs(wetCoiAirToAirCal6.mEvaWat_flow) < 1e-12,
      "The evaporated-water flow must be zero when the secondary inlet air is too humid to reach phiSecOut.");
    assert(abs(wetCoiAirToAirCal6.TDryBulSecOut - 297.329228) < 1e-4,
      "Incorrect secondary outlet temperature when the secondary outlet humidity limit is active.");
  end when;

initial equation
  assert(abs(wetCoiAirToAirCal5.eff) < 1e-12,
    "The effectiveness must be zero when the secondary-air volume flow rate is below the threshold.");
  assert(abs(wetCoiAirToAirCal5.TDryBulPriOut - TDryBulSup_nominal) < 1e-12,
    "The primary-air outlet temperature must equal its inlet temperature when secondary airflow is below the threshold.");
  assert(abs(wetCoiAirToAirCal5.TDryBulSecOut - TDryBulSup_nominal) < 1e-12,
    "The secondary-air outlet temperature must equal its inlet temperature when secondary airflow is below the threshold.");
  assert(abs(wetCoiAirToAirCal5.mEvaWat_flow) < 1e-12,
    "There must be no evaporated water flow when secondary airflow is below the threshold.");

  assert(abs(wetCoiAirToAirCal1.TDryBulSecOut - 290.841301002334) < 1e-4,
    "Incorrect secondary outlet temperature at the nominal wet operating point with phiSecOut=1.");
  assert(abs(wetCoiAirToAirCal1.mEvaWat_flow - 0.004812820557248) < 1e-8,
    "Incorrect evaporated-water flow at the nominal wet operating point with phiSecOut=1.");
  assert(abs(wetCoiAirToAirCal2.TDryBulSecOut - 291.377575854570) < 1e-4,
    "Incorrect secondary outlet temperature at the nominal wet operating point with phiSecOut=0.95.");
  assert(abs(wetCoiAirToAirCal2.mEvaWat_flow - 0.004544833312323) < 1e-8,
    "Incorrect evaporated-water flow at the nominal wet operating point with phiSecOut=0.95.");
  assert(abs(wetCoiAirToAirCal6.TDryBulSecOut - 294.529871) < 1e-4,
    "Incorrect secondary outlet temperature at the nominal wet operating point with phiSecOut=0.7.");
  assert(abs(wetCoiAirToAirCal6.mEvaWat_flow - 0.002973966770) < 1e-8,
    "Incorrect evaporated-water flow at the nominal wet operating point with phiSecOut=0.7.");

  assert(abs(wetCoiAirToAirCal3.mEvaWat_flow) < 1e-12,
    "The evaporated-water flow must be zero in dry mode.");
  assert(abs(wetCoiAirToAirCal3.eff - eps_nominal) < 1e-8,
    "The dry-mode effectiveness must equal eps_nominal at nominal air flow rates.");
  assert(abs(wetCoiAirToAirCal3.TDryBulPriOut - TDryBulSup_nominal) < 1e-8,
    "The initial primary outlet temperature must equal its inlet when both dry-bulb inlet temperatures are equal.");
  assert(abs(wetCoiAirToAirCal3.TDryBulSecOut - TDryBulSup_nominal) < 1e-8,
    "The initial secondary outlet temperature must equal its inlet when both dry-bulb inlet temperatures are equal.");

annotation (Documentation(info="<html>
<p>
This model validates
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.WetCoilAirToAirCalculation</a>.
The wet-mode instances test the empirical effectiveness correlation and coupled secondary
moisture and energy balances. The dry-mode instances test delegation to
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation</a>
and its effectiveness-NTU calculation.
</p>
<p>
The first two instances use <code>wetMod=true</code>, with
<code>maxEffWet=0.8</code> and secondary outlet relative humidity parameters of
<code>phiSecOut=1</code> and <code>phiSecOut=0.95</code>, respectively. The third
and fourth instances use <code>wetMod=false</code>. The fifth instance operates in wet
mode with negligible secondary airflow. The sixth instance uses <code>wetMod=true</code>
and <code>phiSecOut=0.7</code>. All instances use <code>effRedCof=0.16</code>
for their wet-mode calculation and the same dry-coil nominal data:
<code>configuration=CrossFlowUnmixed</code>, nominal primary and secondary volume
flow rates of <code>1 m3/s</code>, and <code>eps_nominal=0.65</code> with
<code>use_Q_flow_nominal=false</code>.
</p>
<p>
Mass flow rates are derived internally from the input volume flows using
<code>Buildings.Media.Air.dStp=1.2 kg/m3</code>. The secondary inlet water mass fraction
is derived from the secondary dry- and wet-bulb temperatures at 101325 Pa for the wet
calculations. The primary inlet water mass fraction is <code>XPriIn=0.01</code>, and
the spray-water temperature retains its default value of 293.15 K.
</p>
<p>
This model considers six validation instances with:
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
verify that <code>wetCoiAirToAirCal5.eff=0</code> and that
<code>wetCoiAirToAirCal5.TDryBulPriOut=TDryBulSup_nominal</code>.
</li>
<li>
Increasingly humid secondary inlet air. The wet-bulb temperature <code>TWetBulSecIn</code>
increases while <code>TDryBulSecIn</code> is constant, until the inlet air is too humid
to reach <code>phiSecOut=0.7</code> by evaporation.
</li>
</ul>
<p>
In each of the first four instances and in the sixth instance, only the input identified above varies with time;
the other physical inputs and the operating-mode signal are held constant.
</p>
<p>
Initialization assertions check the unchanged wet-mode outlet temperatures and evaporation
flows at 100%, 95% and 70% relative humidity. In dry mode, they check zero evaporation,
<code>eff=eps_nominal</code> at nominal flow, and unchanged outlet temperatures when
both inlet dry-bulb temperatures are equal. For the fifth instance, additional assertions
check zero effectiveness, zero evaporation, and unchanged primary and secondary temperatures.
</p>
<p>
At the end of the simulation, assertions check that the third instance retains
<code>eff=0.65</code> and produces <code>TDryBulPriOut=305.9 K</code> and
<code>TDryBulSecOut=301.4 K</code> when the secondary inlet reaches 311.15 K.
The fourth instance must keep both outlet temperatures at 296.15 K despite its
secondary wet-bulb temperature ramp, confirming that this signal does not affect dry heat transfer.
The sixth instance must have zero evaporation and <code>TDryBulSecOut=297.33 K</code>,
which confirms that the limit on the secondary outlet humidity prevents negative evaporation
and that the energy balance remains satisfied.
</p>
<p>
The plots generated by the validation scripts demonstrate the mode-specific dependencies:
</p>
<ul>
<li>
In wet-mode plot 1, increasing <code>VPri_flow</code> reduces the wet effectiveness,
so <code>TDryBulPriOut</code> increases (less primary-air cooling).
</li>
<li>
In wet-mode plot 2, increasing <code>VSec_flow</code> increases the wet effectiveness,
so <code>TDryBulPriOut</code> decreases (more primary-air cooling).
</li>
<li>
In dry-mode plot 3, the primary and secondary flow rates remain at their nominal values,
so <code>eff=0.65</code>. As the secondary inlet becomes hotter than the primary inlet,
the primary outlet temperature increases and the secondary outlet temperature decreases.
</li>
<li>
In dry-mode plot 4, changing <code>TWetBulSecIn</code> has no effect because both
dry-bulb inlet temperatures and both flow rates are constant. Both outlet temperatures
remain at <code>TDryBulSup_nominal</code>.
</li>
<li>
In wet-mode plot 5, evaporation in the sixth instance decreases as <code>TWetBulSecIn</code>
increases, and remains zero after about 49 s. Before this time, <code>TDryBulSecOut</code>
increases. Afterwards, it decreases because the secondary air is only heated by the primary
air, whose temperature drop becomes smaller.
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 22, 2026 by Weiping Huang:<br/>
Added wet-mode, dry-mode, negligible secondary airflow and humid secondary inlet
instances, with assertions for effectiveness, outlet temperatures and evaporated water
flow. Renamed <code>floRat</code> to <code>effRedCof</code>, and updated the documentation.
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
    __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/WetCoils/BaseClasses/Validation/WetCoilAirToAirCalculation.mos"
        "Simulate and plot"),
    Diagram(coordinateSystem(extent={{-100,-200},{100,120}})),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}})));
end WetCoilAirToAirCalculation;
