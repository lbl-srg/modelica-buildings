within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Validation;
model IndirectDry
  "Validation model for indirect dry evaporative cooler"

  extends Modelica.Icons.Example;
  replaceable package MediumW = Buildings.Media.Water
    "Medium Water";
  /*
  parameter Modelica.Units.SI.MassFlowRate m1_flow_nominal= 0.5
    "Primary water nominal mass flow rate";
  */
  parameter Modelica.Units.SI.Temperature TSwi=308.15
    "Switch temperature for switching tower pump on";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry indDryEvaCoo(
    redeclare package Medium = MediumW,
    final dp1_nominal(displayUnit="Pa") = 6000,
    perIndDryEvaCoo=perIndDryEvaCoo)
                 "Indirect dry evaporative cooler" annotation (Placement(
        transformation(origin={-10,10},
                                      extent={{-10,-10},{10,10}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant wetMod(final k=true)
    "True: the rigid media pad and its basin are operating on the wet mode; false: they are operating on the dry mode"
    annotation (Placement(transformation(extent={{-140,-20},{-120,0}})));
  Movers.FlowControlled_m_flow                 pum(
    redeclare package Medium = MediumW,
    addPowerToMedium=false,
    m_flow_nominal=perIndDryEvaCoo.perDryCoiHex.m1_flow_nominal,
    nominalValuesDefineDefaultPressureCurve=true)
    "Pump for condenser water loop"
    annotation (Placement(transformation(extent={{-140,20},{-120,40}})));
  Sensors.TemperatureTwoPort                 TEnt(redeclare package Medium =
        MediumW, m_flow_nominal=perIndDryEvaCoo.perDryCoiHex.m1_flow_nominal) "Water entering temperature"
    annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow fixHeaFlo(Q_flow=
        perIndDryEvaCoo.perDryCoiHex.Q_flow_nominal*0.9)
                                      "Fixed heat flow rate"
    annotation (Placement(transformation(extent={{-20,100},{0,120}})));
  MixingVolumes.MixingVolume                 vol(
    T_start=TSwi,
    nPorts=2,
    redeclare package Medium = MediumW,
    m_flow_nominal=perIndDryEvaCoo.perDryCoiHex.m1_flow_nominal,
    V=15,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
    annotation (Placement(transformation(extent={{40,60},{60,80}})));
  Sources.Boundary_pT                 exp(redeclare package Medium = MediumW, nPorts=1)
              "Expansion vessel"
    annotation (Placement(transformation(extent={{140,0},{120,20}})));
  Modelica.Blocks.Logical.OnOffController onOffCon(
    bandwidth=2,
    reference(unit="K", displayUnit="degC"),
    u(unit="K", displayUnit="degC"))
    "On/off controller"
    annotation (Placement(transformation(extent={{-110,120},{-90,140}})));
  Modelica.Blocks.Logical.Switch swi "Control switch for chilled water pump"
    annotation (Placement(transformation(extent={{-70,120},{-50,140}})));
  Modelica.Blocks.Sources.Constant TSwiVal(k=TSwi)
    "Switch temperature value for switching tower pump on"
    annotation (Placement(transformation(extent={{-170,114},{-150,134}})));
  Modelica.Blocks.Sources.Constant zer(k=0) "Zero flow rate"
    annotation (Placement(transformation(extent={{-110,90},{-90,110}})));
  Modelica.Blocks.Sources.Constant m_flow(k=perIndDryEvaCoo.perDryCoiHex.m1_flow_nominal)
    "Water flow rate"
    annotation (Placement(transformation(extent={{-110,150},{-90,170}})));
  Modelica.Thermal.HeatTransfer.Sensors.TemperatureSensor TVol
    "Water temperature"
    annotation (Placement(transformation(extent={{-160,160},{-140,180}})));
  Modelica.Blocks.Sources.Constant TSetLea(k=273.15 + 18)
    "Setpoint for leaving temperature"
    annotation (Placement(transformation(extent={{-160,-120},{-140,-100}})));
  Buildings.Controls.Continuous.LimPID conFan(
    k=1,
    Ti=60,
    Td=10,
    reverseActing=false,
    initType=Modelica.Blocks.Types.Init.InitialState)
    "Controller for tower fan"
    annotation (Placement(transformation(extent={{-100,-120},{-80,-100}})));
  BoundaryConditions.WeatherData.ReaderTMY3           weaDat(final
      computeWetBulbTemperature=false, filNam=
        ModelicaServices.ExternalReferences.loadResource(
        "modelica://Buildings/Resources/weatherdata/USA_CO_Denver.Intl.AP.725650_TMY3.mos"))
    annotation (Placement(transformation(extent={{-180,-50},{-160,-30}})));
  Sensors.TemperatureTwoPort TLvg(redeclare package Medium = MediumW,
      m_flow_nominal=perIndDryEvaCoo.perDryCoiHex.m1_flow_nominal) "Water leaving temperature"
    annotation (Placement(transformation(extent={{20,0},{40,20}})));
  parameter Data.IndirectDry.Generic perIndDryEvaCoo
    "Performance record of the indirect dry evaporative cooler"
    annotation (Placement(transformation(extent={{80,60},{100,80}})));
equation

  connect(wetMod.y, indDryEvaCoo.wetMod) annotation (Line(points={{-118,-10},{
          -100,-10},{-100,16},{-22,16}},
                                 color={255,0,255}));
  connect(pum.port_b, TEnt.port_a)
    annotation (Line(points={{-120,30},{-100,30}}, color={0,127,255}));
  connect(TEnt.port_b, indDryEvaCoo.port_a) annotation (Line(points={{-80,30},{
          -60,30},{-60,10},{-20,10}},
                                    color={0,127,255}));
  connect(vol.ports[1], pum.port_a) annotation (Line(points={{49,60},{-160,60},{
          -160,30},{-140,30}},  color={0,127,255}));
  connect(fixHeaFlo.port, vol.heatPort) annotation (Line(points={{0,110},{20,
          110},{20,70},{40,70}},color={191,0,0}));
  connect(onOffCon.y,swi. u2)
   annotation (Line(points={{-89,130},{-72,130}},
                                                color={255,0,255}));
  connect(zer.y,swi. u3)
   annotation (Line(points={{-89,100},{-80,100},{-80,122},{-72,122}},
     color={0,0,127}));
  connect(m_flow.y,swi. u1)
   annotation (Line(points={{-89,160},{-80,160},{-80,138},{-72,138}},
     color={0,0,127}));
  connect(onOffCon.u, TSwiVal.y)
    annotation (Line(points={{-112,124},{-149,124}}, color={0,0,127}));
  connect(TVol.T,onOffCon. reference)
   annotation (Line(points={{-139,170},{-130,170},{-130,136},{-112,136}},
      color={0,0,127}));
  connect(vol.heatPort, TVol.port) annotation (Line(points={{40,70},{-190,70},{
          -190,170},{-160,170}}, color={191,0,0}));
  connect(swi.y, pum.m_flow_in) annotation (Line(points={{-49,130},{-40,130},{
          -40,80},{-130,80},{-130,42}},
                              color={0,0,127}));
  connect(TSetLea.y, conFan.u_s)
    annotation (Line(points={{-139,-110},{-102,-110}},
                                                    color={0,0,127}));
  connect(weaDat.weaBus, indDryEvaCoo.weaBus) annotation (Line(
      points={{-160,-40},{-8,-40},{-8,5},{-7,5}},
      color={255,204,51},
      thickness=0.5));
  connect(conFan.y, indDryEvaCoo.uFan) annotation (Line(points={{-79,-110},{-40,
          -110},{-40,4},{-22,4}},  color={0,0,127}));
  connect(indDryEvaCoo.port_b, TLvg.port_a)
    annotation (Line(points={{0,10},{20,10}},
                                            color={0,127,255}));
  connect(TLvg.port_b, exp.ports[1]) annotation (Line(points={{40,10},{120,10}},
                         color={0,127,255}));
  connect(TLvg.port_b, vol.ports[2]) annotation (Line(points={{40,10},{50,10},{
          50,60},{51,60}},
                        color={0,127,255}));
  connect(TLvg.T, conFan.u_m) annotation (Line(points={{30,21},{30,40},{80,40},
          {80,-140},{-90,-140},{-90,-122}},
                                         color={0,0,127}));
annotation (
  Diagram(coordinateSystem(extent={{-200,-180},{180,180}})),
  Icon(coordinateSystem(extent={{-100,-100},{100,100}})),
  experiment(
      StartTime=15206400,
      StopTime=15292800,
      Interval=60,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/Validation/IndirectDry.mos"
      "Simulate and plot"),
  Documentation(info="<html>
<p>
This model validates the indirect dry evaporative cooler model
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry</a>.
</p>
<h4>Model description</h4>
<p>
The primary medium of the evaporative cooler is water <code>MediumW</code>.
A water storage tank <code>vol</code> is heated with a fixed heat flow rate of
<i>90%</i> of the nominal heat transfer rate of the dry coil,
<code>perIndDryEvaCoo.perDryCoiHex.Q_flow_nominal</code>, which represents the
heat to be rejected by the evaporative cooler. The water circulation pump
<code>pum</code> is switched on and off by the on/off controller
<code>onOffCon</code>, which keeps the tank temperature within the bandwidth of
<i>2 K</i> around the switch temperature <code>TSwi = 35&deg;C</code>.
The water flows through the dry coil of the evaporative cooler, where it is
cooled by the evaporatively cooled secondary air. The water temperatures
entering and leaving the cooler are measured by <code>TEnt</code> and
<code>TLvg</code>, respectively.
</p>
<p>
The evaporative cooler operates in the wet mode (<code>wetMod = true</code>).
The fan group of the cooler is controlled by the PI controller
<code>conFan</code>, which modulates the fan control signal
<code>indDryEvaCoo.uFan</code> to track the leaving water temperature set
point of <i>18&deg;C</i>.
The weather data are read from the Denver TMY3 weather file
<code>USA_CO_Denver.Intl.AP.725650_TMY3.mos</code>.
</p>
<p>
The performance of the evaporative cooler is set by the data record
<code>perIndDryEvaCoo</code> of type
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry.Generic\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry.Generic</a>.
</p>
<h4>Simulation and plots</h4>
<p>
The simulation starts on day <i>176</i> of the year
(<code>startTime = 15206400</code> s) and lasts for one day
(<code>stopTime = 15292800</code> s).
The command <i>Simulate and plot</i> runs the simulation and generates three
subplots:
</p>
<ul>
<li>
Subplot 1 shows the water temperature entering the cooler <code>TEnt.T</code>
and leaving the cooler <code>TLvg.T</code>, which demonstrates the cooling
effect of the indirect dry evaporative cooler.
</li>
<li>
Subplot 2 shows the water mass flow rate <code>pum.m_flow_in</code> and the
fan control signal <code>conFan.y</code>, which demonstrates the on/off
control of the water circulation pump and the modulating control of the fan
group.
</li>
<li>
Subplot 3 shows the evaporated water flow rate
<code>indDryEvaCoo.mEvaWat_flow</code> and the makeup water flow rate
<code>indDryEvaCoo.mMakUpWat_flow</code>, which demonstrate the water
consumption of the evaporative cooler.
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 18, 2026, by Weiping Huang:<br/>
Updated the documentation to describe the current validation set-up with the
performance data record <code>perIndDryEvaCoo</code> and the water-side
on/off and fan speed controls, and updated the simulation and plot script to
use the start and end time of the validation model and to plot the water
temperatures, water mass flow rate, fan control signal, and evaporated and
makeup water flow rates. The outdated description of the comparison against
the EnergyPlus example file <code>IndirectDry.idf</code> was removed.
</li>
<li>
September 20, 2023 by Cerrina Mouchref, Karthikeya Devaprasad, Lingzhe Wang:<br/>
First implementation.
</li>
</ul>
</html>"));
end IndirectDry;
