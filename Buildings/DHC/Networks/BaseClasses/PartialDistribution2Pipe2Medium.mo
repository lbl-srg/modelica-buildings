within Buildings.DHC.Networks.BaseClasses;
partial model PartialDistribution2Pipe2Medium
  "Partial model for a two-pipe distribution network with two medium declarations"
  extends
    Buildings.DHC.Networks.BaseClasses.PartialDistribution2Medium;
  replaceable model Model_pipDis =
      Buildings.Fluid.Interfaces.PartialTwoPortInterface
      constrainedby Buildings.Fluid.Interfaces.PartialTwoPortInterface(
        redeclare final package Medium = MediumSup,
        final allowFlowReversal=allowFlowReversal)
    "Model for distribution pipe";
  parameter Boolean show_heaFlo=false
    "Set to true to output the heat flow rate transferred to each connected load"
    annotation (Evaluate=true);
  parameter Modelica.Units.SI.MassFlowRate mDis_flow_nominal
    "Nominal mass flow rate in the distribution line before the first connection"
    annotation (Dialog(tab="General",group="Nominal condition"));
  parameter Modelica.Units.SI.MassFlowRate mCon_flow_nominal[nCon]
    "Nominal mass flow rate in each connection line"
    annotation (Dialog(tab="General",group="Nominal condition"));
  parameter Modelica.Units.SI.MassFlowRate mEnd_flow_nominal=mDis_flow_nominal-sum(
    mCon_flow_nominal)
    "Nominal mass flow rate in the end of the distribution line"
    annotation (Dialog(tab="General",group="Nominal condition"));
  parameter Modelica.Units.SI.MassFlowRate mDisCon_flow_nominal[nCon]=cat(
    1,
    {mDis_flow_nominal},
    {mDis_flow_nominal-sum(mCon_flow_nominal[1:i]) for i in 1:(nCon-1)})
    "Nominal mass flow rate in the distribution line before each connection"
    annotation (Dialog(tab="General",group="Nominal condition"));
  parameter Modelica.Fluid.Types.Dynamics energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial
    "Type of energy balance: dynamic (3 initialization options) or steady state"
    annotation (Evaluate=true,Dialog(tab="Dynamics",group="Equations"));
  parameter Modelica.Units.SI.Time tau=10
    "Time constant at nominal flow for dynamic energy and momentum balance"
    annotation (Dialog(tab="Dynamics",group="Nominal condition",enable=not energyDynamics == Modelica.Fluid.Types.Dynamics.SteadyState));
  // IO CONNECTORS
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput dH_flow[nCon](
    each final unit="W") if show_heaFlo
    "Difference in enthalpy flow rate between connection supply and return"
    annotation (Placement(transformation(extent={{100,60},{140,100}}),
      iconTransformation(extent={{200,50},{240,90}})));
  Modelica.Fluid.Interfaces.FluidPort_b port_bDisRet(
    redeclare final package Medium=MediumRet,
    m_flow(
      max=
        if allowFlowReversal then
          +Modelica.Constants.inf
        else
          0),
    h_outflow(
      start=MediumRet.h_default,
      nominal=MediumRet.h_default))
    "Distribution return outlet port"
    annotation (Placement(transformation(extent={{-110,-70},{-90,-50}}),iconTransformation(extent={{-220,-80},{-180,-40}})));
  Modelica.Fluid.Interfaces.FluidPort_a port_aDisRet(
    redeclare final package Medium=MediumRet,
    m_flow(
      min=
        if allowFlowReversal then
          -Modelica.Constants.inf
        else
          0),
    h_outflow(
      start=MediumRet.h_default,
      nominal=MediumRet.h_default))
    "Distribution return inlet port"
    annotation (Placement(transformation(extent={{90,-70},{110,-50}}),iconTransformation(extent={{180,-80},{220,-40}})));
  // COMPONENTS
  replaceable
    Buildings.DHC.Networks.BaseClasses.PartialConnection2Pipe2Medium
    con[nCon]
    constrainedby Buildings.DHC.Networks.BaseClasses.PartialConnection2Pipe2Medium(
    redeclare each final package MediumSup = MediumSup,
    redeclare each final package MediumRet = MediumRet,
    final mDis_flow_nominal=mDisCon_flow_nominal,
    final mCon_flow_nominal=mCon_flow_nominal,
    each final allowFlowReversal=allowFlowReversal,
    each final energyDynamics=energyDynamics,
    each final tau=tau) "Connection to agent"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Model_pipDis pipEnd(
    final m_flow_nominal=mEnd_flow_nominal)
    "Pipe representing the end of the distribution line (after last connection)"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
protected
  Buildings.DHC.Networks.BaseClasses.DifferenceEnthalpyFlowRate senDifEntFlo[nCon](
    redeclare each final package Medium1 = MediumSup,
    redeclare each final package Medium2 = MediumRet,
    each final allowFlowReversal=allowFlowReversal,
    final m_flow_nominal=mCon_flow_nominal) if show_heaFlo
    "Difference in enthalpy flow rate"
    annotation (Placement(transformation(
      extent={{-10,-10},{10,10}},
      rotation=90,
      origin={0,60})));
initial equation
  assert(
    mDis_flow_nominal >= sum(
      mCon_flow_nominal),
    "In "+getInstanceName()+": mDis_flow_nominal = "+String(
      mDis_flow_nominal)+" whereas it must be higher than sum(mCon_flow_nominal) = "+String(
      sum(
        mCon_flow_nominal))+".");
equation
  // Connecting outlets to inlets for all instances of connection component.
  if nCon >= 2 then
    for i in 2:nCon loop
      connect(con[i-1].port_bDisSup,con[i].port_aDisSup);
      connect(con[i-1].port_aDisRet,con[i].port_bDisRet);
    end for;
  end if;
  if not show_heaFlo then
    connect(con.port_bCon,ports_bCon)
      annotation (Line(points={{0,10},{0,40},{-80,40},{-80,100}},color={0,127,255}));
    connect(ports_aCon,con.port_aCon)
      annotation (Line(points={{80,100},{80,40},{6,40},{6,10}},color={0,127,255}));
  end if;
  connect(con.port_bCon, senDifEntFlo.port_a1)
    annotation (Line(points={{0,10},{0,40},{-6,40},{-6,50}}, color={0,127,255}));
  connect(senDifEntFlo.port_b1, ports_bCon)
    annotation (Line(points={{-6,70},{-6,80},{-80,80},{-80,100}}, color={0,127,255}));
  connect(ports_aCon, senDifEntFlo.port_a2)
    annotation (Line(points={{80,100},{80,80},{6,80},{6,70}}, color={0,127,255}));
  connect(senDifEntFlo.port_b2, con.port_aCon)
    annotation (Line(points={{6,50},{6,10}}, color={0,127,255}));
  connect(senDifEntFlo.dH_flow, dH_flow)
    annotation (Line(points={{-2,72},{-2,80},{120,80}}, color={0,0,127}));
  connect(port_aDisSup,con[1].port_aDisSup)
    annotation (Line(points={{-100,0},{-10,0}},color={0,127,255}));
  connect(port_bDisRet,con[1].port_bDisRet)
    annotation (Line(points={{-100,-60},{-40,-60},{-40,-6},{-10,-6}},color={0,127,255}));
  connect(con[nCon].port_aDisRet,port_aDisRet)
    annotation (Line(points={{10,-6},{40,-6},{40,-60},{100,-60}},color={0,127,255}));
  connect(con[nCon].port_bDisSup,pipEnd.port_a)
    annotation (Line(points={{10,0},{60,0}},color={0,127,255}));
  connect(pipEnd.port_b,port_bDisSup)
    annotation (Line(points={{80,0},{100,0}},color={0,127,255}));
  annotation (
    Documentation(
      info="
<html>
<p>
Partial model of a two-pipe distribution network.
</p>
<p>
An array of replaceable partial models is used to represent the
connections along the network, including the pipe segment immediately
upstream each connection.
</p>
<p>
A replaceable partial model is used to represent the pipe segment of
the supply and return line after the last connection.
</p>
<p>
Optionally the enthalpy flow rate difference at each connection can be output.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Implemented conditional enthalpy flow rate difference output <code>dH_flow</code> controlled by <code>show_heaFlo</code> and removed unused <code>iConDpSen</code> documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
March 2, 2022, by Antoine Gautier and Kathryn Hinkelman:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(
      coordinateSystem(
        preserveAspectRatio=false),
      graphics={
        Rectangle(
          extent={{-6,-200},{6,200}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          origin={0,0},
          rotation=90),
        Rectangle(
          extent={{-53,4},{53,-4}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          origin={-120,47},
          rotation=90),
        Rectangle(
          extent={{-44,4},{44,-4}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          origin={120,56},
          rotation=90),
        Rectangle(
          extent={{-6,-200},{6,200}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          origin={0,-60},
          rotation=90),
        Rectangle(
          extent={{-27,4},{27,-4}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          origin={120,-39},
          rotation=90)}),
    Diagram(
      coordinateSystem(
        preserveAspectRatio=false)));
end PartialDistribution2Pipe2Medium;
