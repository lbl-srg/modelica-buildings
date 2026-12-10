within Buildings.DHC.Plants.Combined.Subsystems;
model CoolingTowerGroup "Model of multiple identical cooling towers in parallel"
  extends Buildings.Fluid.Interfaces.PartialTwoPortInterface(
    final m_flow_nominal(final min=Modelica.Constants.small)=mConWat_flow_nominal);

  parameter Integer nUni(final min=1, start=1)
    "Number of units operating at design conditions"
    annotation(Evaluate=true);
  parameter Modelica.Units.SI.MassFlowRate mConWatUni_flow_nominal(
    final min=0)
    "CW design mass flow rate (each unit)"
    annotation(Dialog(group="Nominal condition"));
  final parameter Modelica.Units.SI.MassFlowRate mConWat_flow_nominal(
    final min=0)=nUni * mConWatUni_flow_nominal
    "CW design mass flow rate (all units)"
    annotation(Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.PressureDifference dpConWatFriUni_nominal(
      displayUnit="Pa")
    "CW flow-friction losses through tower and piping only (without elevation head or valve)"
    annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.MassFlowRate mAirUni_flow_nominal(
    final min=0,
    start=mConWatUni_flow_nominal / 1.45)
    "Air mass flow rate (each unit)"
    annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.Temperature TWetBulEnt_nominal(
    final min=273.15)
    "Entering air wetbulb temperature"
    annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.Temperature TConWatRet_nominal(
    final min=273.15)
    "CW return temperature (tower entering)"
    annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.Temperature TConWatSup_nominal(
    final min=273.15)
    "CW supply temperature (tower leaving)"
    annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.Power PFanUni_nominal(
    final min=0,
    start=340 * mConWatUni_flow_nominal)
    "Fan power (each unit)"
    annotation (Dialog(group="Nominal condition"));
  parameter Real yFan_min(unit="1")=0.1
    "CT fan minimum speed";

  // Assumptions
  parameter Modelica.Fluid.Types.Dynamics energyDynamics=
    Modelica.Fluid.Types.Dynamics.DynamicFreeInitial
    "Type of energy balance: dynamic (3 initialization options) or steady state"
    annotation(Evaluate=true, Dialog(tab = "Dynamics", group="Conservation equations"));

  parameter Modelica.Units.SI.Time tau=30
    "Time constant of fluid volume for nominal flow, used if energy or mass balance is dynamic"
    annotation (Dialog(
      tab="Dynamics",
      group="Nominal condition",
      enable=energyDynamics <> Modelica.Fluid.Types.Dynamics.SteadyState));
  final parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal =
    mConWatUni_flow_nominal*cp_nominal*(TConWatSup_nominal-TConWatRet_nominal)
    "Cooling tower design load";

  parameter Fluid.HeatExchangers.CoolingTowers.Data.Merkel.Generic datCooTow(
    PFan_Q_flow_nominal=PFanUni_nominal/Q_flow_nominal,
    Q_flow_nominal=Q_flow_nominal,
    ratCooAir_nominal=mConWatUni_flow_nominal/mAirUni_flow_nominal,
    TAirInWB_nominal=TWetBulEnt_nominal,
    TCooIn_nominal=TConWatRet_nominal,
    TCooOut_nominal=TConWatSup_nominal,
    dp_nominal=dpConWatFriUni_nominal)
    "Cooling tower performance data"
    annotation (Placement(transformation(extent={{60,100},{80,120}})));

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput y1[nUni]
    "Cooling tower Start command"
    annotation (Placement(transformation(extent={{-140,80},{-100,120}}),
                         iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput y(
    final unit="1", final min=0)
    "Cooling tower speed (common to all tower cells)"
    annotation (Placement(
        transformation(extent={{-140,40},{-100,80}}),   iconTransformation(
          extent={{-140,-80},{-100,-40}})));
  BoundaryConditions.WeatherData.Bus weaBus
    "Bus with weather data"
    annotation (Placement(transformation(extent={{90,-50},{110,-30}}),
        iconTransformation(extent={{-20,80},{20,120}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput P(final unit="W")
    "Power drawn by tower fans"
    annotation (Placement(transformation(extent={{100,60},{140,100}}),
      iconTransformation(extent={{100,60},{140,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TConWatSup(
    final unit="K", displayUnit="degC")
    "CW supply temperature (tower leaving)"
    annotation (Placement(
        transformation(extent={{100,20},{140,60}}), iconTransformation(extent={{100,20},
            {140,60}})));

  Fluid.BaseClasses.MassFlowRateMultiplier mulInl(
    redeclare final package Medium = Medium,
    final allowFlowReversal=allowFlowReversal,
    final use_input=false,
    final k=1/nUni)       "Flow rate multiplier"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Fluid.BaseClasses.MassFlowRateMultiplier mulOut(
    redeclare final package Medium = Medium,
    final allowFlowReversal=allowFlowReversal,
    final use_input=false,
    final k=nUni)         "Flow rate multiplier"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Buildings.Templates.Components.Controls.MultipleCommands com(final nUni=nUni)
    "Convert command signals"
    annotation (Placement(transformation(extent={{-60,90},{-40,110}})));
  Buildings.Controls.OBC.CDL.Reals.Multiply mulP "Scale power"
    annotation (Placement(transformation(extent={{60,90},{80,70}})));

  Fluid.HeatExchangers.CoolingTowers.Merkel coo(
    redeclare final package Medium = Medium,
    final dat=datCooTow,
    final yMin=yFan_min,
    final tau=tau,
    final allowFlowReversal=allowFlowReversal,
    final show_T=show_T,
    final energyDynamics=energyDynamics)
    "Cooling tower"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

  Buildings.Controls.OBC.CDL.Logical.Pre preY1[nUni]
    "Left limit of signal avoiding direct feedback of status to controller"
    annotation (Placement(transformation(extent={{-90,90},{-70,110}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal booToRea
    "Convert to real"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={-14,80})));
  Buildings.Controls.OBC.CDL.Reals.Multiply inp
    "Compute pump input signal"
    annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={-20,30})));
protected
  parameter Medium.ThermodynamicState staCoo_nominal=Medium.setState_pTX(
    T=TConWatRet_nominal,
    p=Medium.p_default,
    X=Medium.X_default)
    "State of condenser water at nominal entering temperature";
  parameter Modelica.Units.SI.SpecificHeatCapacity cp_nominal=
    Medium.specificHeatCapacityCp(staCoo_nominal)
    "Specific heat capacity at nominal entering temperature";
  Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses.Merkel perOff(
    redeclare final package Medium=Medium,
    final dat=datCooTow,
    final yMin=yFan_min) if nUni > 1
    "Thermal performance of unpowered cooling tower cell";
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant zerFan(final k=0)
    if nUni > 1
    "Zero fan speed for unpowered cell";
  Modelica.Blocks.Sources.RealExpression TCooIn(
    final y=Medium.temperature(
      Medium.setState_phX(
        p=port_a.p,
        h=inStream(port_a.h_outflow),
        X=inStream(port_a.Xi_outflow)))) if nUni > 1
    "Inlet temperature of cooled fluid";
  Modelica.Blocks.Sources.RealExpression mWatUni_flow(
    final y=port_a.m_flow/nUni) if nUni > 1
    "Water mass flow rate per cell";
  Modelica.Blocks.Sources.RealExpression QOn_flow(
    final y=coo.Q_flow) if nUni > 1
    "Heat flow rate of active cell";
  Buildings.Controls.OBC.CDL.Reals.Subtract dQUni if nUni > 1
    "Difference between free-convection and active cell heat flow rate";
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter fraOn(
    final k=-1/nUni) if nUni > 1
    "Negative fraction of cells commanded on";
  Buildings.Controls.OBC.CDL.Reals.AddParameter fraOff(
    final p=1) if nUni > 1
    "Fraction of cells commanded off";
  Buildings.Controls.OBC.CDL.Reals.Multiply dQTotUni if nUni > 1
    "Per-cell heat flow rate adjustment for unpowered cells";
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter normQ(
    final k=1/Q_flow_nominal) if nUni > 1
    "Normalized heat flow rate adjustment";
  Fluid.HeatExchangers.HeaterCooler_u heaOff(
    redeclare final package Medium=Medium,
    final m_flow_nominal=mConWatUni_flow_nominal,
    final Q_flow_nominal=Q_flow_nominal,
    final dp_nominal=0,
    final allowFlowReversal=allowFlowReversal,
    final show_T=false,
    final energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) if nUni > 1
    "Heat transfer adjustment for free-convection cells";
  Fluid.Sensors.TemperatureTwoPort temSup(
    redeclare final package Medium=Medium,
    final m_flow_nominal=mConWatUni_flow_nominal,
    final allowFlowReversal=allowFlowReversal) if nUni > 1
    "Leaving condenser water temperature sensor";
equation
  connect(com.nUniOn, mulP.u2) annotation (Line(points={{-38,100},{40,100},{40,
          86},{58,86}},     color={0,0,127}));

  connect(mulP.y, P)
    annotation (Line(points={{82,80},{120,80}}, color={0,0,127}));
  connect(mulOut.port_b, port_b)
    annotation (Line(points={{80,0},{100,0}}, color={0,127,255}));
  connect(mulInl.port_b, coo.port_a)
    annotation (Line(points={{-60,0},{-10,0}},
                                             color={0,127,255}));
  if nUni == 1 then
    connect(coo.port_b, mulOut.port_a)
      annotation (Line(points={{10,0},{60,0}}, color={0,127,255}));
    connect(coo.TLvg, TConWatSup) annotation (Line(points={{11,-6},{50,-6},{50,40},
            {120,40}}, color={0,0,127}));
  else
    connect(zerFan.y, perOff.y);
    connect(weaBus.TWetBul, perOff.TWetBul);
    connect(mWatUni_flow.y, perOff.m_flow);
    connect(TCooIn.y, perOff.TCooIn);
    connect(perOff.Q_flow, dQUni.u1);
    connect(QOn_flow.y, dQUni.u2);
    connect(com.nUniOn, fraOn.u);
    connect(fraOn.y, fraOff.u);
    connect(fraOff.y, dQTotUni.u1);
    connect(dQUni.y, dQTotUni.u2);
    connect(dQTotUni.y, normQ.u);
    connect(normQ.y, heaOff.u);
    connect(coo.port_b, heaOff.port_a);
    connect(heaOff.port_b, temSup.port_a);
    connect(temSup.port_b, mulOut.port_a);
    connect(temSup.T, TConWatSup);
  end if;
  connect(weaBus.TWetBul, coo.TWetBul) annotation (Line(
      points={{100,-40},{-20,-40},{-20,4},{-12,4}},
      color={255,204,51},
      thickness=0.5), Text(
      string="%first",
      index=-1,
      extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(coo.PFan, mulP.u1)
    annotation (Line(points={{11,8},{40,8},{40,74},{58,74}}, color={0,0,127}));
  connect(y1, preY1.u)
    annotation (Line(points={{-120,100},{-92,100}},
                                                  color={255,0,255}));
  connect(preY1.y, com.y1)
    annotation (Line(points={{-68,100},{-62,100}},
                                                 color={255,0,255}));
  connect(com.y1One, booToRea.u) annotation (Line(points={{-38,106},{-14,106},{
          -14,92}}, color={255,0,255}));
  connect(inp.y, coo.y)
    annotation (Line(points={{-20,18},{-20,8},{-12,8}}, color={0,0,127}));
  connect(y, inp.u1)
    annotation (Line(points={{-120,60},{-26,60},{-26,42}}, color={0,0,127}));
  connect(booToRea.y, inp.u2)
    annotation (Line(points={{-14,68},{-14,42}}, color={0,0,127}));
  connect(port_a, mulInl.port_a)
    annotation (Line(points={{-100,0},{-80,0}}, color={0,127,255}));
  annotation (
    defaultComponentName="coo",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-70,80},{70,-80}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Text(
         extent={{190,-12},{70,-62}},
          textColor={0,0,0},
          textString=DynamicSelect("", String(TConWatSup-273.15, format=".1f"))),
        Ellipse(
          extent={{-54,56},{0,44}},
          lineColor={255,255,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{0,56},{54,44}},
          lineColor={255,255,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{0,56},{54,44}},
          lineColor={255,255,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-54,56},{0,44}},
          lineColor={255,255,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}),
    Diagram(coordinateSystem(extent={{-100,-120},{100,120}})),
    Documentation(info="<html>
<p>
This model represents a set of identical cooling towers
that are piped in parallel.
No actuated isolation valves are included.
</p>
<h4>Control points</h4>
<p>
The following input and output points are available.
</p>
<ul>
<li>
Start command (VFD Run) <code>y1</code>:
DO signal dedicated to each unit, with a dimensionality of one
</li>
<li>
Speed command <code>y</code>:
AO signal common to all units, with a dimensionality of zero
</li>
<li>
CW supply temperature <code>TConWatSup</code>:
AI signal common to all units, with a dimensionality of zero
</li>
</ul>
<h4>Details</h4>
<h5>Modeling approach</h5>
<p>
In a parallel arrangement, all operating units have the same operating point.
This allows modeling the heat transfer from outdoor air to condenser water
with a single instance of
<a href=\"modelica://Buildings.Fluid.HeatExchangers.CoolingTowers.Merkel\">
Buildings.Fluid.HeatExchangers.CoolingTowers.Merkel</a>.
Hydronics are resolved with mass flow rate multiplier components.
Note that the elevation head of open-circuit cooling towers is not modeled,
which is an inherent limitation of the cooling tower component model.
</p>
<p>
The fan cycling On and Off is implicitly modeled
in the cooling tower component which uses a low limit of the control signal
to switch to a free convection regime at zero fan power.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Computed <code>Q_flow_nominal</code> using the medium specific heat capacity <code>cp_nominal</code> instead of a hardcoded constant, and accounted for free-convection heat transfer on unpowered cells when <code>nUni</code> cells are partially staged.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
April 27, 2026, by Michael Wetter:<br/>
Refactored for new cooling tower implementation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4567\">issue 4567</a>.
</li>
<li>
June 20, 2024, by Michael Wetter:<br/>
Corrected annotation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/3900\">issue 3900</a>.
</li>
<li>
February 24, 2023, by Antoine Gautier:<br/>
First implementation.
</li>
</ul>
</html>"));
end CoolingTowerGroup;
