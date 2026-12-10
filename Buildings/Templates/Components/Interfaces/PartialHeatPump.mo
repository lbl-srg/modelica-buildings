within Buildings.Templates.Components.Interfaces;
model PartialHeatPump
  extends Buildings.Fluid.Interfaces.PartialTwoPortInterface(
    redeclare final package Medium=MediumHeaWat,
    final m_flow_nominal=max(mHeaWat_flow_nominal, mChiWat_flow_nominal));

  replaceable package MediumHeaWat = Buildings.Media.Water
    constrainedby Modelica.Media.Interfaces.PartialMedium
    "HW medium"
    annotation(__ctrlFlow(enable=false));

  replaceable package MediumChiWat = MediumHeaWat
    constrainedby Modelica.Media.Interfaces.PartialMedium
    "CHW medium"
    annotation(Dialog(enable=typMod==Buildings.Templates.Components.Types.HeatPumpCapability.Polyvalent),
      __ctrlFlow(enable=false));

  /*
   * Derived classes representing AWHP shall use:
   * redeclare final package MediumSou = MediumAir
   */
  replaceable package MediumSou = Buildings.Media.Water
    constrainedby Modelica.Media.Interfaces.PartialMedium
    "Source-side medium"
    annotation(Dialog(
      enable=typ == Buildings.Templates.Components.Types.HeatPump.WaterToWater),
      __ctrlFlow(enable=false));

  replaceable package MediumAir = Buildings.Media.Air
    constrainedby Modelica.Media.Interfaces.PartialMedium
    "Air medium"
    annotation(Dialog(
      enable=typ == Buildings.Templates.Components.Types.HeatPump.AirToWater),
      __ctrlFlow(enable=false));

  parameter Buildings.Templates.Components.Types.HeatPump typ
    "Heat pump source/sink type"
    annotation(Evaluate=true);
  parameter Buildings.Templates.Components.Types.HeatPumpCapability typMod
    "Heat pump operating mode capability"
    annotation(Evaluate=true);
  parameter Buildings.Templates.Components.Data.HeatPump dat(
    typ=typ,
    typMod=typMod,
    cpHeaWat_default=cpHeaWat_default,
    cpChiWatPhp_default=cpChiWat_default,
    cpSou_default=cpSou_default)
    "Design and operating parameters"
    annotation(Placement(transformation(extent={{70,140},{90,160}})),
      __ctrlFlow(enable=false));
  final parameter Modelica.Units.SI.MassFlowRate mHeaWat_flow_nominal =
    dat.mHeaWat_flow_nominal
    "Design HW mass flow rate";
  final parameter Modelica.Units.SI.HeatFlowRate capHea_nominal =
    dat.capHea_nominal
    "Design heating capacity";
  final parameter Modelica.Units.SI.HeatFlowRate QHea_flow_nominal =
    abs(capHea_nominal)
    "Design heating heat flow rate";
  final parameter Modelica.Units.SI.PressureDifference dpHeaWat_nominal =
    dat.dpHeaWat_nominal
    "Design HW pressure drop";
  final parameter Modelica.Units.SI.Temperature THeaWatSup_nominal =
    dat.THeaWatSup_nominal
    "Design HW supply temperature";
  final parameter Modelica.Units.SI.Temperature THeaWatRet_nominal =
    dat.THeaWatRet_nominal
    "Design HW return temperature";
  final parameter Modelica.Units.SI.MassFlowRate mChiWat_flow_nominal =
    dat.mChiWat_flow_nominal
    "Design CHW mass flow rate"
    annotation(Dialog(group="Nominal condition"));
  final parameter Modelica.Units.SI.PressureDifference dpChiWat_nominal =
    dat.dpChiWat_nominal
    "Design CHW pressure drop";
  final parameter Modelica.Units.SI.HeatFlowRate capCoo_nominal =
    dat.capCoo_nominal
    "Design cooling capacity";
  final parameter Modelica.Units.SI.HeatFlowRate QCoo_flow_nominal =
    -abs(capCoo_nominal)
    "Design cooling heat flow rate";
  final parameter Modelica.Units.SI.Temperature TChiWatSup_nominal =
    dat.TChiWatSup_nominal
    "Design CHW supply temperature";
  final parameter Modelica.Units.SI.Temperature TChiWatRet_nominal =
    dat.TChiWatRet_nominal
    "Design CHW return temperature";
  final parameter Modelica.Units.SI.MassFlowRate mSouHea_flow_nominal =
    dat.mSouHea_flow_nominal
    "Design source fluid mass flow rate in heating mode";
  final parameter Modelica.Units.SI.PressureDifference dpSouHea_nominal =
    dat.dpSouHea_nominal
    "Design source fluid pressure drop in heating mode";
  final parameter Modelica.Units.SI.MassFlowRate mSouCoo_flow_nominal =
    dat.mSouCoo_flow_nominal
    "Design source fluid mass flow rate in cooling mode";
  final parameter Modelica.Units.SI.PressureDifference dpSouCoo_nominal =
    dat.dpSouCoo_nominal
    "Designs source fluid pressure drop in cooling mode";
  final parameter Modelica.Units.SI.Temperature TSouCoo_nominal =
    dat.TSouCoo_nominal
    "Design OAT or source fluid supply temperature (condenser entering) in cooling mode";
  final parameter Modelica.Units.SI.Temperature TSouHea_nominal =
    dat.TSouHea_nominal
    "Design OAT or source fluid supply temperature (evaporator entering) in heating mode";
  parameter Modelica.Fluid.Types.Dynamics energyDynamics =
    Modelica.Fluid.Types.Dynamics.DynamicFreeInitial
    "Type of energy balance: dynamic (3 initialization options) or steady state"
    annotation(Evaluate=true,
      Dialog(tab="Dynamics",
        group="Conservation equations"));
  parameter Boolean allowFlowReversalSou = true
    "Source side flow reversal: false to simplify equations, assuming, but not enforcing, no flow reversal"
    annotation(Dialog(tab="Assumptions",
      enable=typ == Buildings.Templates.Components.Types.HeatPump.WaterToWater),
      Evaluate=true);
  parameter Boolean have_dpChiHeaWat = true
    "Set to true for CHW/HW pressure drop computed by this model, false for external computation"
    annotation(Evaluate=true,
      Dialog(tab="Assumptions"));
  parameter Boolean have_dpSou = true
    "Set to true for source fluid pressure drop computed by this model, false for external computation"
    annotation(Evaluate=true,
      Dialog(tab="Assumptions",
        enable=typ ==
          Buildings.Templates.Components.Types.HeatPump.WaterToWater));
  final parameter MediumHeaWat.SpecificHeatCapacity cpHeaWat_default =
    MediumHeaWat.specificHeatCapacityCp(staHeaWat_default)
    "HW default specific heat capacity";
  final parameter MediumHeaWat.ThermodynamicState staHeaWat_default =
    MediumHeaWat.setState_pTX(
      T=THeaWatSup_nominal, p=MediumHeaWat.p_default, X=MediumHeaWat.X_default)
    "HW default state";
  final parameter MediumChiWat.SpecificHeatCapacity cpChiWat_default =
    MediumChiWat.specificHeatCapacityCp(staChiWat_default)
    "CHW default specific heat capacity";
  final parameter MediumChiWat.ThermodynamicState staChiWat_default =
    MediumChiWat.setState_pTX(
      T=TChiWatSup_nominal, p=MediumChiWat.p_default, X=MediumChiWat.X_default)
    "CHW default state";
  final parameter MediumSou.SpecificHeatCapacity cpSou_default =
    MediumSou.specificHeatCapacityCp(staSou_default)
    "Source fluid default specific heat capacity";
  final parameter MediumSou.ThermodynamicState staSou_default =
    MediumSou.setState_pTX(
      T=TSouHea_nominal, p=MediumSou.p_default, X=MediumSou.X_default)
    "Source fluid default state";
  Modelica.Fluid.Interfaces.FluidPort_a port_aChiWat(
    redeclare final package Medium=MediumChiWat)
    if typMod == Buildings.Templates.Components.Types.HeatPumpCapability.Polyvalent
    "CHW fluid connector a (positive design flow direction is from port_a to port_b)"
    annotation(Placement(transformation(extent={{90,50},{110,70}}),
      iconTransformation(extent={{90,90},{110,110}})));
  Modelica.Fluid.Interfaces.FluidPort_b port_bChiWat(
    redeclare final package Medium=MediumChiWat)
    if typMod == Buildings.Templates.Components.Types.HeatPumpCapability.Polyvalent
    "CHW fluid connector b (positive design flow direction is from port_a to port_b)"
    annotation(Placement(transformation(extent={{-90,50},{-110,70}}),
      iconTransformation(extent={{-90,90},{-110,110}})));
  Modelica.Fluid.Interfaces.FluidPort_a port_aSou(
    redeclare final package Medium=MediumSou)
    "Source fluid connector a (positive design flow direction is from port_a to port_b)"
    annotation(Placement(
      iconVisible=typ ==
        Buildings.Templates.Components.Types.HeatPump.WaterToWater,
      transformation(extent={{70,-150},{90,-130}}),
      iconTransformation(extent={{90,-110},{110,-90}})));
  Modelica.Fluid.Interfaces.FluidPort_b port_bSou(
    redeclare final package Medium=MediumSou)
    "Source fluid connector b (positive design flow direction is from port_a to port_b)"
    annotation(Placement(
      iconVisible=typ ==
        Buildings.Templates.Components.Types.HeatPump.WaterToWater,
      transformation(extent={{-70,-150},{-90,-130}}),
      iconTransformation(extent={{-90,-110},{-110,-90}})));
  Buildings.Templates.Components.Interfaces.Bus bus
    "Control bus"
    annotation(Placement(transformation(extent={{-20,140},{20,180}}),
      iconTransformation(extent={{-20,80},{20,120}})));
  Buildings.BoundaryConditions.WeatherData.Bus busWea
    if typ == Buildings.Templates.Components.Types.HeatPump.AirToWater
    "Weather bus"
    annotation(Placement(transformation(extent={{-60,-160},{-20,-120}}),
      iconTransformation(extent={{-80,80},{-40,120}})));
  Fluid.Sources.Outside air(redeclare final package Medium=MediumAir, nPorts=2)
    if typ == Buildings.Templates.Components.Types.HeatPump.AirToWater
    "Outdoor air"
    annotation(Placement(transformation(extent={{10,-10},{-10,10}},
      rotation=-90,
      origin={0,-130})));
  MediumSou.ThermodynamicState sta_aSou =
    MediumSou.setState_phX(
      port_aSou.p,
      noEvent(actualStream(port_aSou.h_outflow)),
      noEvent(actualStream(port_aSou.Xi_outflow)))
    if show_T
    "Source medium properties in port_aSou";
  MediumSou.ThermodynamicState sta_bSou =
    MediumSou.setState_phX(
      port_bSou.p,
      noEvent(actualStream(port_bSou.h_outflow)),
      noEvent(actualStream(port_bSou.Xi_outflow)))
    if show_T
    "Source medium properties in port_bSou";
equation
  connect(busWea, air.weaBus)
    annotation(Line(points={{-40,-140},{0.2,-140}},
      color={255,204,51},
      thickness=0.5));
  connect(port_aSou, air.ports[1])
    annotation(Line(points={{80,-140},{80,-120},{-1,-120}},
      color={0,127,255}));
  connect(port_bSou, air.ports[2])
    annotation(Line(points={{-80,-140},{-80,-120},{1,-120}},
      color={0,127,255}));
annotation(Icon(graphics={Rectangle(extent={{100,100},{-100,-100}},
  lineColor={0,0,0},
  lineThickness=1),
Bitmap(extent={{-20,50},{20,90}},
  fileName="modelica://Buildings/Resources/Images/Templates/Components/Boilers/ControllerOnboard.svg"),
Text(extent={{-60,0},{60,-40}},
  textColor={0,0,0},
  textString="HP")}),
  Documentation(
    info="<html>
<p>This partial class provides a standard interface for heat pump models.</p>
</html>",
    revisions="<html>
<ul>
  <li>
    December 9, 2026, by Michael Wetter:<br/>
    Propagated <code>cpChiWat_default</code> to <code>dat.cpChiWatPhp_default</code>.<br/>
    This is for
    <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
  </li>
  <li>
    July 10, 2026, by Antoine Gautier:<br />
    Added the <code>typMod</code> parameter and the replaceable CHW medium
    to support polyvalent heat pumps.<br />
    This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4512\">#4512</a>.
  </li>
  <li>
    March 29, 2024, by Antoine Gautier:<br />
    First implementation.
  </li>
</ul>
</html>"),
  Diagram(coordinateSystem(extent={{-100,-140},{100,160}})));
  // Diagnostics
end PartialHeatPump;
