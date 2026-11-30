within Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses;
model EvaporatorCondenserWithCapacity
  "Evaporaotr or condenser model with added capacity for heat losses to the ambient"
  extends Buildings.Fluid.Interfaces.TwoPortHeatMassExchanger(
    redeclare final Buildings.Fluid.MixingVolumes.MixingVolume vol(final V=
          m_flow_nominal*tau/rho_default,
    final prescribedHeatFlowRate=true));

  parameter Boolean isCon "=true for condenser, false for evaporator"
    annotation (Dialog( descriptionLabel = true),
      choices(
        choice=true "Condenser",
        choice=false "Evaporator",
        radioButtons=true));
  parameter Boolean use_cap=true
    "False if capacity and heat losses are neglected"
    annotation (Dialog(group="Heat losses"),choices(checkBox=true));
  parameter Modelica.Units.SI.HeatCapacity C
    "Capacity of heat exchanger, set to zero to ignore its dry mass"
    annotation (Dialog(group="Heat losses", enable=use_cap));
  parameter Modelica.Units.SI.Temperature TCap_start=Medium.T_default
    "Initial temperature of heat capacity"
    annotation (Dialog(tab="Initialization", group="Capacity"));
  Modelica.Units.SI.ThermalConductance GOut
    "Exterior heat transfer coefficient,
    set to zero to ignore external heat loss but keep the dry mass"
      annotation (Dialog(group="Heat losses", enable=use_cap));
  Modelica.Blocks.Interfaces.RealOutput GInn
    "Interior heat transfer coefficient"
      annotation (Dialog(group="Heat losses", enable=use_cap));
  Modelica.Thermal.HeatTransfer.Components.Convection conIns if has_cap
    "Convection between the wall and the working fluid" annotation (Placement(transformation(
        extent={{-12,-12},{12,12}},
        rotation=90,
        origin={-10,30})));
  Modelica.Thermal.HeatTransfer.Components.Convection conOut if has_cap
    "Convection and conduction between the wall and ambient air" annotation (
      Placement(transformation(
        extent={{12,12},{-12,-12}},
        rotation=270,
        origin={-10,74})));
  Modelica.Thermal.HeatTransfer.Components.Convection conNoCap
    if use_cap and not has_cap
    "Series thermal conductance between working fluid and ambient when dry mass is neglected"
    annotation (Placement(transformation(
        extent={{12,12},{-12,-12}},
        rotation=270,
        origin={80,50})));
  Modelica.Thermal.HeatTransfer.Components.HeatCapacitor heaCap(
    final C=C,
    final T(final fixed=(energyDynamics == Modelica.Fluid.Types.Dynamics.FixedInitial),
        final start=TCap_start),
    final der_T(final fixed=(energyDynamics == Modelica.Fluid.Types.Dynamics.SteadyStateInitial),
        start=0)) if has_cap "Heat Capacity" annotation (Placement(
        transformation(
        extent={{-10,10},{10,-10}},
        rotation=270,
        origin={-50,50})));
  Modelica.Blocks.Sources.RealExpression heaLosInt(final y=GInn) if has_cap
    "Nominal heat loss coefficient to the interior" annotation (Placement(
        transformation(
        extent={{-20,-10},{20,10}},
        rotation=0,
        origin={-60,30})));
  Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a port_out if use_cap
    "Temperature and heat flow to the ambient"
    annotation (Placement(transformation(extent={{-5,105},{5,95}}),
        iconTransformation(extent={{-5,105},{5,95}})));
  Modelica.Blocks.Sources.RealExpression heaLosExt(final y=GOut) if has_cap
    "Nominal heat loss coefficient to the exterior" annotation (Placement(
        transformation(
        extent={{-20,-10},{20,10}},
        rotation=0,
        origin={-60,74})));
  Modelica.Blocks.Sources.RealExpression heaLosNoCap(
    final y=noEvent(if GInn > G_small and GOut > G_small then GInn*GOut/(GInn + GOut) else 0))
    if use_cap and not has_cap
    "Equivalent series heat loss conductance when dry mass is neglected"
    annotation (Placement(transformation(
        extent={{-20,-10},{20,10}},
        rotation=0,
        origin={34,50})));

  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow preHea(final alpha=0,
      final T_ref=293.15) "Heat flow rate of the condenser" annotation (
      Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=270,
        origin={0,-70})));
  Modelica.Blocks.Interfaces.RealInput Q_flow
    "Heat flow rate from the refrigerant to the medium"
    annotation (
      Placement(transformation(extent={{-20,-20},{20,20}},
      rotation=90,
        origin={0,-120})));

  Modelica.Thermal.HeatTransfer.Sensors.TemperatureSensor senT
    "Temperature sensor for the condenser volume" annotation (Placement(transformation(
        extent={{10,10},{-10,-10}},
        rotation=180,
        origin={50,-50})));
  Modelica.Blocks.Interfaces.RealOutput T(
    final unit="K",
    displayUnit="degC")
    "Temperature of the condenser volume" annotation (Placement(
        transformation(extent={{100,-62},{124,-38}}), iconTransformation(extent=
           {{100,-62},{124,-38}})));
protected
  constant Modelica.Units.SI.HeatCapacity C_small=Modelica.Constants.eps
    "Small heat capacity threshold";
  constant Modelica.Units.SI.ThermalConductance G_small=Modelica.Constants.eps
    "Small thermal conductance threshold";
  final parameter Boolean has_cap=
    use_cap and C > C_small and energyDynamics <> Modelica.Fluid.Types.Dynamics.SteadyState
    "= true if dry mass heat capacitor is active";
equation
  connect(conIns.fluid, heaCap.port) annotation (Line(
      points={{-10,42},{-10,46},{-30,46},{-30,50},{-40,50}},
      color={191,0,0},
      pattern=LinePattern.Dash));
  connect(heaCap.port, conOut.solid) annotation (Line(
      points={{-40,50},{-30,50},{-30,56},{-10,56},{-10,62}},
      color={191,0,0},
      pattern=LinePattern.Dash));
  connect(conIns.Gc, heaLosInt.y) annotation (Line(
      points={{-22,30},{-38,30}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(conOut.fluid, port_out)
    annotation (Line(points={{-10,86},{-10,90},{0,90},{0,100}},
                                                  color={191,0,0},
      pattern=LinePattern.Dash));
  connect(conOut.Gc, heaLosExt.y) annotation (Line(
      points={{-22,74},{-38,74}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(vol.heatPort, conIns.solid) annotation (Line(
      points={{-9,-10},{-14,-10},{-14,12},{-10,12},{-10,18}},
      color={191,0,0},
      pattern=LinePattern.Dash));
  connect(vol.heatPort, conNoCap.solid) annotation (Line(
      points={{-9,-10},{-14,-10},{-14,8},{44,8},{44,38},{80,38}},
      color={191,0,0},
      pattern=LinePattern.Dash));
  connect(conNoCap.fluid, port_out) annotation (Line(
      points={{80,62},{80,92},{0,92},{0,100}},
      color={191,0,0},
      pattern=LinePattern.Dash));
  connect(conNoCap.Gc, heaLosNoCap.y) annotation (Line(
      points={{68,50},{56,50}},
      color={0,0,127},
      pattern=LinePattern.Dash));
  connect(vol.heatPort, preHea.port) annotation (Line(points={{-9,-10},{-14,-10},
          {-14,-34},{0,-34},{0,-60},{1.77636e-15,-60}},   color={191,0,0}));
  connect(preHea.Q_flow, Q_flow)
  annotation (Line(points={{-1.77636e-15,-80},{-1.77636e-15,-100},{0,-100},{0,
          -120}},              color={0,0,127}));
  connect(senT.port, vol.heatPort) annotation (Line(points={{40,-50},{0,-50},{0,
          -34},{-14,-34},{-14,-10},{-9,-10}}, color={191,0,0}));
  connect(senT.T, T)
    annotation (Line(points={{61,-50},{112,-50}}, color={0,0,127}));
  annotation (Icon(graphics={ Ellipse(
          extent={{-48,46},{46,-42}},
          lineColor={0,0,0},
          fillPattern=FillPattern.Sphere,
          fillColor={170,213,255}),
        Rectangle(
          extent={{-18,100},{18,-100}},
          lineColor={0,0,0},
          fillColor={192,192,192},
          fillPattern=FillPattern.Backward,
          origin={0,68},
          rotation=90,
          visible=use_cap),
        Text(
          extent={{-36,52},{36,82}},
          textColor={0,0,0},
          textString="C",
          visible=use_cap),
        Text(
          extent={{-36,-18},{36,12}},
          textColor={0,0,0},
          textString="V"),
        Rectangle(
          extent={{-107,5},{-44,-4}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          visible=isCon),
        Rectangle(
          extent={{44,-4},{100,5}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid,
          visible=isCon),
        Line(
          points={{0,-96},{0,-50},{0,-46}},
          color={0,0,0},
          pattern=LinePattern.None),
        Line(
          points={{-12,-76},{-12,-122},{50,-80},{82,-64},{4,-100}},
          color={0,0,0},
          pattern=LinePattern.None),
        Line(
          points={{-18,-70},{42,-44}},
          color={0,0,0},
          pattern=LinePattern.None),
        Rectangle(
          extent={{0,-98},{0,-60}},
          lineColor={238,46,47},
          pattern=LinePattern.None,
          fillColor={191,0,0},
          fillPattern=FillPattern.Solid),
        Line(
          points={{-102,34},{-96,56},{-140,52},{-100,88},{-84,84},{-106,36}},
          color={238,46,47},
          pattern=LinePattern.None),
        Line(
          points={{-80,88},{-80,110},{-76,104},{-80,110},{-84,104}},
          color={28,108,200},
          visible=use_cap),
        Line(
          points={{-80,34},{-80,56},{-76,50},{-80,56},{-84,50}},
          color={238,46,47},
          visible=use_cap),
        Line(
          points={{-50,34},{-50,56},{-46,50},{-50,56},{-54,50}},
          color={238,46,47},
          visible=use_cap),
        Line(
          points={{-50,88},{-50,110},{-46,104},{-50,110},{-54,104}},
          color={28,108,200},
          visible=use_cap),
        Line(
          points={{80,34},{80,56},{84,50},{80,56},{76,50}},
          color={238,46,47},
          visible=use_cap),
        Line(
          points={{80,88},{80,110},{84,104},{80,110},{76,104}},
          color={28,108,200},
          visible=use_cap),
        Line(
          points={{50,88},{50,110},{54,104},{50,110},{46,104}},
          color={28,108,200},
          visible=use_cap),
        Line(
          points={{50,34},{50,56},{54,50},{50,56},{46,50}},
          color={238,46,47},
          visible=use_cap),
        Line(
          points={{20,34},{20,56},{24,50},{20,56},{16,50}},
          color={238,46,47},
          visible=use_cap),
        Line(
          points={{20,88},{20,110},{24,104},{20,110},{16,104}},
          color={28,108,200},
          visible=use_cap),
        Line(
          points={{-20,88},{-20,110},{-16,104},{-20,110},{-24,104}},
          color={28,108,200},
          visible=use_cap),
        Line(
          points={{-20,34},{-20,56},{-16,50},{-20,56},{-24,50}},
          color={238,46,47},
          visible=use_cap),
        Rectangle(
          extent={{-100,-4},{-44,5}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid,
          visible=not isCon),
        Rectangle(
          extent={{43,5},{106,-4}},
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid,
          visible=not isCon),
        Text(
          extent={{-100,-100},{100,-60}},
          textColor={28,108,200},
          textString="Q_flow")}),Documentation(revisions="<html><ul>
<li>
November 15, 2026, by Michael Wetter:<br/>
Conditionally disabled <a href=\"modelica://Modelica.Thermal.HeatTransfer.Components.HeatCapacitor\">HeatCapacitor</a> <code>heaCap</code> when <code>C &lt;= C_small</code> or in steady-state mode and replaced it with equivalent series conductance <code>conNoCap</code>.<br/>
This is for
<a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, #2208</a>.
</li>
  <li>
    <i>November 26, 2018,</i> by Fabian Wuellhorst:<br/>
    First implementation (see issue <a href=
    \"https://github.com/RWTH-EBC/AixLib/issues/577\">AixLib #577</a>)
  </li>
</ul>
</html>", info="<html>
<p>
  Model for an evaporator or condenser with the use of a capacity to
  simulate heat losses.
</p>
<p>
  Used in <a href=
  \"modelica://Buildings.Fluid.HeatPumps.ModularReversible.Modular\">
  Buildings.Fluid.HeatPumps.ModularReversible.Modular</a> and <a href=
  \"modelica://Buildings.Fluid.Chillers.ModularReversible.Modular\">
  Buildings.Fluid.Chillers.ModularReversible.Modular</a>,
  the heat flow to or from the volume is calculated in a black-box.
  Thus the heat is directly added to the medium.
</p>
<p>
  Transient heat losses are modelled by adding a capacity
  and two convection components to
  <a href=\"modelica://Buildings.Fluid.Interfaces.TwoPortHeatMassExchanger\">
  Buildings.Fluid.Interfaces.TwoPortHeatMassExchanger</a>.
  One of the convection component is between the capacity and the volume
  (with thermal conductance <code>GInn</code>) and the other between
  the capacity and the ambient heat port (with <code>GOut</code>).
</p>
<h4>Implementation</h4>
<p>
  Both <code>GInn</code> and <code>GOut</code> are constants
  but declared without a <code>parameter</code> keyword so that
  the calculation can follow a temperature or flow-rate based approach.
</p>
</html>"));
end EvaporatorCondenserWithCapacity;
