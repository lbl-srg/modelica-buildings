within Buildings.Examples.DemandFlexibility.ChillerSetpointReset;
model Guideline36
  "Variable air volume flow system with terminal reheat and five thermal zones"
  extends Modelica.Icons.Example;
  extends Buildings.Examples.DemandFlexibility.ChillerSetpointReset.BaseClasses.HVACBuilding(
    mCor_flow_nominal=ACHCor*VRooCor*conv,
    mSou_flow_nominal=ACHSou*VRooSou*conv,
    mEas_flow_nominal=ACHEas*VRooEas*conv,
    mNor_flow_nominal=ACHNor*VRooNor*conv,
    mWes_flow_nominal=ACHWes*VRooWes*conv,
    redeclare Buildings.Examples.VAVReheat.BaseClasses.Guideline36 hvac,
    redeclare Buildings.Examples.VAVReheat.BaseClasses.Floor flo(sampleModel=
          true));

  parameter Real ACHCor(final unit="1/h")=6
    "Design air change per hour core";
  parameter Real ACHSou(final unit="1/h")=6
    "Design air change per hour south";
  parameter Real ACHEas(final unit="1/h")=9
    "Design air change per hour east";
  parameter Real ACHNor(final unit="1/h")=6
    "Design air change per hour north";
  parameter Real ACHWes(final unit="1/h")=7
    "Design air change per hour west";
  Fluid.HeatExchangers.HeaterCooler_u hea(redeclare package Medium = MediumW,
      Q_flow_nominal=10000)
    annotation (Placement(transformation(extent={{-84,-132},{-64,-112}})));
  Fluid.MixingVolumes.MixingVolume vol(
    V=0.1,
    nPorts=1,
    redeclare package Medium = MediumW)
    annotation (Placement(transformation(extent={{-120,-60},{-100,-40}})));
  Fluid.Sources.Boundary_pT bou(nPorts=2, redeclare package Medium = MediumW)
    annotation (Placement(transformation(extent={{-140,-100},{-120,-80}})));
  Controls.Continuous.LimPID conPID(k=0.3, Ti=300)
    annotation (Placement(transformation(extent={{-170,-76},{-150,-56}})));
  Modelica.Thermal.HeatTransfer.Sensors.TemperatureSensor temperatureSensor
    annotation (Placement(transformation(extent={{-160,-40},{-180,-20}})));
  Controls.OBC.CDL.Reals.Sources.Constant con(k=THeaWatInl_nominal)
    annotation (Placement(transformation(extent={{-240,-80},{-220,-60}})));
equation
  connect(vol.ports[1], bou.ports[1]) annotation (Line(points={{-110,-60},{-116,
          -60},{-116,-91},{-120,-91}}, color={0,127,255}));
  connect(bou.ports[2], hea.port_a) annotation (Line(points={{-120,-89},{-100,
          -89},{-100,-122},{-84,-122}}, color={0,127,255}));
  connect(conPID.y, hea.u) annotation (Line(points={{-149,-66},{-116,-66},{-116,
          -116},{-86,-116}}, color={0,0,127}));
  connect(temperatureSensor.port, vol.heatPort) annotation (Line(points={{-160,
          -30},{-142,-30},{-142,-50},{-120,-50}}, color={191,0,0}));
  connect(temperatureSensor.T, conPID.u_m) annotation (Line(points={{-181,-30},
          {-192,-30},{-192,-32},{-200,-32},{-200,-78},{-160,-78}}, color={0,0,
          127}));
  connect(con.y, conPID.u_s) annotation (Line(points={{-218,-70},{-198,-70},{
          -198,-66},{-172,-66}}, color={0,0,127}));
  annotation (
    Documentation(info="<html>
<p>
This model consist of an HVAC system, a building envelope model and a model
for air flow through building leakage and through open doors.
</p>
<p>
The HVAC system is a variable air volume (VAV) flow system with economizer
and a heating and cooling coil in the air handler unit. There is also a
reheat coil and an air damper in each of the five zone inlet branches.
</p>
<p>
See the model
<a href=\"modelica://Buildings.Examples.VAVReheat.BaseClasses.PartialHVAC\">
Buildings.Examples.VAVReheat.BaseClasses.PartialHVAC</a>
for a description of the HVAC system,
and see the model
<a href=\"modelica://Buildings.Examples.VAVReheat.BaseClasses.Floor\">
Buildings.Examples.VAVReheat.BaseClasses.Floor</a>
for a description of the building envelope.
</p>
<p>
The control is based on ASHRAE Guideline 36, and implemented
using the sequences from the library
<a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36\">
Buildings.Controls.OBC.ASHRAE.G36</a> for
multi-zone VAV systems with economizer. The schematic diagram of the HVAC and control
sequence is shown in the figure below.
</p>
<p align=\"center\">
<img alt=\"image\" src=\"modelica://Buildings/Resources/Images/Examples/VAVReheat/vavControlSchematics.png\" border=\"1\"/>
</p>
<p>
A similar model but with a different control sequence can be found in
<a href=\"modelica://Buildings.Examples.VAVReheat.ASHRAE2006\">
Buildings.Examples.VAVReheat.ASHRAE2006</a>.
Note that this model, because of the frequent time sampling,
has longer computing time than
<a href=\"modelica://Buildings.Examples.VAVReheat.ASHRAE2006\">
Buildings.Examples.VAVReheat.ASHRAE2006</a>.
The reason is that the time integrator cannot make large steps
because it needs to set a time step each time the control samples
its input.
</p>
</html>", revisions="<html>
<ul>
<li>
May 31, 2022, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"),
    __Dymola_Commands(file=
          "modelica://Buildings/Resources/Scripts/Dymola/Examples/VAVReheat/Guideline36.mos"
        "Simulate and plot"),
    experiment(StopTime=172800, Tolerance=1e-06),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}})));
end Guideline36;
