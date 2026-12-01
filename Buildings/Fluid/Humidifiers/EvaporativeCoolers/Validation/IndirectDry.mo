within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Validation;
model IndirectDry
  "Validation model for indirect dry evaporative cooler"

  extends Modelica.Icons.Example;
  replaceable package MediumW = Buildings.Media.Water
    "Medium Water";
  parameter Modelica.Units.SI.MassFlowRate m1_flow_nominal= 0.5
    "Primary water nominal mass flow rate";
  parameter Modelica.Units.SI.Pressure dp1_nominal=6000
    "Nominal heat exchanger pressure drop of medium flow to be cooled";

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry indDryEvaCoo(
    redeclare package Medium = MediumW,
    final dp1_nominal(displayUnit="Pa") = 200,
    dpInlFil_nominal(displayUnit="Pa") = 20,
    dpMoiEli_nominal(displayUnit="Pa") = 25,
    dpPle_nominal(displayUnit="Pa") = 10,
    final m1_flow_nominal=m1_flow_nominal,
    final padAre=0.6,
    redeclare
      Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPad.Data.EnergyPlus
      perPad(d=0.2),
    height=0.5,
    crossArea=2,
    level_target=0.15,
    mMakUp_flow_nominal=0.5,
    cycCon=4,
    redeclare Buildings.Fluid.Movers.Data.Fans.Greenheck.BIDW12 perFan,
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8
      perRecPum) "Indirect dry evaporative cooler" annotation (Placement(
        transformation(origin={-2,0}, extent={{-10,-10},{10,10}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant wetMod(final k=true)
    "True: the rigid media pad and its basin are operating on the wet mode; false: they are operating on the dry mode"
    annotation (Placement(transformation(extent={{-140,-20},{-120,0}})));
  Movers.FlowControlled_m_flow                 pum(
    redeclare package Medium = MediumW,
    addPowerToMedium=false,
    m_flow_nominal=m1_flow_nominal,
    nominalValuesDefineDefaultPressureCurve=true)
    "Pump for condenser water loop"
    annotation (Placement(transformation(extent={{-140,20},{-120,40}})));
  Sensors.TemperatureTwoPort                 TEnt(redeclare package Medium =
        MediumW, m_flow_nominal=m1_flow_nominal) "Water entering temperature"
    annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow fixHeaFlo(Q_flow=0.5*
        m1_flow_nominal*4200*5)       "Fixed heat flow rate"
    annotation (Placement(transformation(extent={{-20,100},{0,120}})));
  MixingVolumes.MixingVolume                 vol(
    nPorts=2,
    redeclare package Medium = MediumW,
    m_flow_nominal=m1_flow_nominal,
    V=0.5,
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
  Modelica.Blocks.Sources.Constant TSwi(k=273.15 + 22)
    "Switch temperature for switching tower pump on"
    annotation (Placement(transformation(extent={{-170,114},{-150,134}})));
  Modelica.Blocks.Sources.Constant zer(k=0) "Zero flow rate"
    annotation (Placement(transformation(extent={{-110,90},{-90,110}})));
  Modelica.Blocks.Sources.Constant m_flow(k=m1_flow_nominal)
    "Water flow rate"
    annotation (Placement(transformation(extent={{-110,150},{-90,170}})));
  Modelica.Thermal.HeatTransfer.Sensors.TemperatureSensor TVol
    "Water temperature"
    annotation (Placement(transformation(extent={{-160,160},{-140,180}})));
  Modelica.Blocks.Sources.Constant TSetLea(k=273.15 + 18)
    "Setpoint for leaving temperature"
    annotation (Placement(transformation(extent={{-160,-120},{-140,-100}})));
  Controls.Continuous.LimPID conFan(
    k=1,
    Ti=60,
    Td=10,
    reverseActing=false,
    initType=Modelica.Blocks.Types.Init.InitialState)
    "Controller for tower fan"
    annotation (Placement(transformation(extent={{-100,-120},{-80,-100}})));
  BoundaryConditions.WeatherData.ReaderTMY3           weaDat(final
      computeWetBulbTemperature=false, filNam=
        Modelica.Utilities.Files.loadResource(
        "modelica://Buildings/Resources/weatherdata/USA_CA_San.Francisco.Intl.AP.724940_TMY3.mos"))
    annotation (Placement(transformation(extent={{-180,-50},{-160,-30}})));
  Sensors.TemperatureTwoPort TLvg(redeclare package Medium = MediumW,
      m_flow_nominal=m1_flow_nominal) "Water leaving temperature"
    annotation (Placement(transformation(extent={{20,0},{40,20}})));
equation

  connect(wetMod.y, indDryEvaCoo.wetMod) annotation (Line(points={{-118,-10},{
          -100,-10},{-100,4},{-11,4}},
                                 color={255,0,255}));
  connect(pum.port_b, TEnt.port_a)
    annotation (Line(points={{-120,30},{-100,30}}, color={0,127,255}));
  connect(TEnt.port_b, indDryEvaCoo.port_a) annotation (Line(points={{-80,30},{
          -60,30},{-60,0},{-12,0}}, color={0,127,255}));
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
  connect(onOffCon.u,TSwi. y)
   annotation (Line(points={{-112,124},{-149,124}},color={0,0,127}));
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
      points={{-160,-40},{0,-40},{0,-5},{1,-5}},
      color={255,204,51},
      thickness=0.5));
  connect(conFan.y, indDryEvaCoo.uFan) annotation (Line(points={{-79,-110},{-40,
          -110},{-40,-4},{-11,-4}},color={0,0,127}));
  connect(indDryEvaCoo.port_b, TLvg.port_a)
    annotation (Line(points={{8,0},{14,0},{14,10},{20,10}},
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
      StartTime=21600000,
      StopTime=21686400,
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
<p>
The EnergyPlus results were generated using the example file <code>IndirectDry.idf</code>
from EnergyPlus 23.1. The results were then used to set-up the boundary conditions
for the model as well as the input signals. To compare the results, the Modelica
outputs are averaged over 600 seconds.
</p>
<p>
Note that EnergyPlus mass fractions (Xi) are in mass of water vapor per mass
of dry air, whereas Modelica uses the total mass as a reference. Also, the
temperatures in Modelica are in Kelvin whereas they are in Celsius in EnergyPlus.
Hence, the EnergyPlus values are corrected by using the appropriate conversion
blocks.
</p>
<p>
The validation generates three subplots.
</p>
<ul>
<li>
Subplot 1 shows the inlet air mass flowrate measured from the EnergyPlus model
used to activate the component model.
</li>
<li>
Subplot 2 compares the outlet air dry bulb temperature measurements from the Modelica
(<code>TOut_mean.y</code>) and EnergyPlus (<code>combiTimeTable.y[7]</code>) models.
The Modelica measurements converge on and then track the EnergyPlus measurements
with continuous operation of the component.
</li>
<li>
Subplot 3 compares the outlet air humidity ratio measurements from the Modelica
(<code>XOut_mean.y</code>) and EnergyPlus (<code>toTotAirPriOut.XiTotalAir</code>)
models. Again, the Modelica measurements converge on and then closely track the
EnergyPlus measurements with continuous operation of the component.
</li>
</ul>
<p>
The validation results demostrate that, with time-varying air flow rate, the
Modelica model can effectively capture the dynamics of outlet air humidity ratio
and dry bulb temperature.
</p>
</html>", revisions="<html>
<ul>
<li>
September 20, 2023 by Cerrina Mouchref, Karthikeya Devaprasad, Lingzhe Wang:<br/>
First implementation.
</li>
</ul>
</html>"));
end IndirectDry;
