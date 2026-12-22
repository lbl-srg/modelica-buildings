within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.Validation;
model DryCoilAirToAirCalculation "Validation of the DryCoilAirToAirCalculation block"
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
  annotation (Documentation(info="<html>
<p>
This model validates
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.DryCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses.DryCoilAirToAirCalculation</a>,
which computes the outlet air dry-bulb temperatures of a dry air-to-air heat exchanger
using the effectiveness-NTU method.
</p>
<p>
Both instances are configured as an unmixed cross-flow heat exchanger with equal
nominal primary and secondary volume flow rates of <code>4 m3/s</code>.
All inputs are held constant at their nominal values, so each instance operates exactly
at its nominal operating point and its effectiveness equals the nominal effectiveness.
The two instances differ in how the nominal performance is specified.
</p>
<ul>
<li>
The first instance specifies the nominal performance with <code>use_Q_flow_nominal=true</code>,
a nominal heat flow rate of <code>Q_flow_nominal=10000 W</code> from primary to secondary air,
and nominal inlet temperatures of <code>308.15 K</code> and <code>298.15 K</code>.
This yields a nominal effectiveness of about <code>0.207</code>. At the operating point,
the block transfers <code>Q_flow = 10000 W</code>, cooling the primary air to about
<code>306.08 K</code> and heating the secondary air to about <code>300.22 K</code>.
</li>
<li>
The second instance specifies the nominal performance directly with
<code>use_Q_flow_nominal=false</code> and <code>eps_nominal=0.4</code>.
At the operating point, the block transfers about <code>19315 W</code>, cooling the
primary air to <code>304.15 K</code> and heating the secondary air to <code>302.15 K</code>.
</li>
</ul>
<p>
The heat capacity flow rates are computed internally from the air density
<code>Buildings.Media.Air.dStp=1.2 kg/m3</code>, the dry-air specific heat capacity,
and the input volume flow rates. The validation therefore confirms that both
parameterization options yield the effectiveness at which they were specified, and that
the computed outlet temperatures satisfy the sensible heat balance.
</p>
</html>", revisions="<html>
<ul>
<li>
December 22, 2026 by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"),
    experiment(
      StopTime=3600,
      Interval=60,
    __Dymola_Algorithm="Dassl"),
    __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/WetCoil/BaseClasses/Validation/DryCoilAirToAirCalculation.mos"
        "Simulate and plot"));
end DryCoilAirToAirCalculation;
