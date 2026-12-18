within Buildings.Examples.DocFilterDemo;
model ComponentAndPackageDocs "Supply air duct section with temperature control"
  extends Modelica.Icons.Example;

  replaceable package Medium =
    Buildings.Media.Air
    constrainedby Modelica.Media.Interfaces.PartialMedium
    annotation (choicesAllMatching=true);

  constant Real convFac = 1.0
    "Unit conversion factor";

  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal(
    min=0) = 0.5
    "Nominal mass flow rate";

  parameter Real k = 2.0;

  final parameter Modelica.Units.SI.Time Ti = 120
    "Integrator time constant";

  Modelica.Blocks.Interfaces.RealInput TSet(
    unit="K",
    displayUnit="degC")
    "Setpoint signal"
    annotation (Placement(transformation(extent={{-120,20},{-80,60}})));

  Modelica.Blocks.Interfaces.RealOutput yCon
    "Actuator signal"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

  Buildings.Controls.OBC.CDL.Reals.PID conPID(
    k=k,
    Ti=Ti)
    "Zone controller"
    annotation (Placement(transformation(extent={{-20,-10},{0,10}})));

  Buildings.Fluid.Sensors.TemperatureTwoPort senTem(
    redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal)
    "Temperature sensor"
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));

protected
  Real dT(
    unit="K")
    "Temperature error";

  Modelica.Blocks.Sources.Constant TMea(
    k=293.15)
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));

equation
  dT = convFac * (TSet - TMea.y);
  connect(TSet, conPID.u_s)
    annotation (Line(points={{-100,40},{-40,40},{-40,6},{-22,6}}, color={0,0,127}));
  connect(TMea.y, conPID.u_m)
    annotation (Line(points={{-59,-30},{-30,-30},{-30,-6},{-22,-6}}, color={0,0,127}));
  connect(conPID.y, yCon)
    annotation (Line(points={{1,0},{110,0}}, color={0,0,127}));

  annotation (
    Documentation(
      info="<html>
<p>
Example model testing component, variable, block/model instantiation, and
replaceable package documentation strings.
</p>
</html>"));
end ComponentAndPackageDocs;
