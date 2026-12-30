within Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads;
model PadWithBasin
  "Rigid media pad and sink for blowdown"
  extends Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.RigidMediaPad;

  parameter Modelica.Units.SI.Height basHei
    "Basin height";
  parameter Modelica.Units.SI.Area basBasAre
    "Basin base area";
  parameter Modelica.Units.SI.Height levTar(min=0, max=basHei)=0.5*basHei
    "Target water level in the water basin";
  parameter Modelica.Units.SI.Height levHys(min=0)=0.1*basHei
    "Water level hysteresis, applied both above and below the basin level target";
  parameter Modelica.Units.SI.MassFlowRate mMakUpWat_flow_nominal
    "Make up water mass flow nominal";
  parameter Modelica.Units.SI.MassFlowRate mRecLoo_flow_nominal
    "Recirculation loop water nominal mass flow rate for the pump group";
  parameter Modelica.Units.SI.Pressure dpRecLoo_nominal
    "Nominal pressure drop of the recirculation loop";
  parameter Real cycCon
    "Cycle of concentration for blowdown";
  parameter Integer numRecPum=2
    "Number of recirculation pumps";
  replaceable package MediumRecWat = Buildings.Media.Water
    "Recirculation water medium";
  replaceable parameter Buildings.Fluid.Movers.Data.Generic perRecPum
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Performance record for the recirculation pump"
    annotation (choicesAllMatching=true,
      Placement(transformation(extent={{-60,-100},{-40,-80}})));

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput wetMod
    "True: the rigid media pad and its basin are operating on the wet mode; false: they are operating on the dry mode"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}}),
      iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mEvaWat_flow(
    final unit="kg/s",
    final quantity="MassFlowRate")
    "Water vapor mass flow rate that is evaporated into the air"
    annotation (Placement(transformation(origin={120,70},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={120,80}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mMakUpWat_flow
    "Makeup water flow"
    annotation (Placement(transformation(extent={{100,-150},{140,-110}}),
      iconTransformation(extent={{100,-100},{140,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mBloDowWat_flow
    "Blowdown water mass flow rate"
    annotation (Placement(transformation(extent={{100,-70},{140,-30}}),
      iconTransformation(extent={{100,20},{140,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PRecPumGro
    "Recirculation pump group total electrical power"
    annotation (Placement(transformation(extent={{100,-110},{140,-70}}),
      iconTransformation(extent={{100,-60},{140,-20}})));

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.WaterBasin watBas(
    basHei=basHei,
    basBasAre=basBasAre,
    levTar=levTar,
    levHys=levHys,
    mMakUpWat_flow_nominal=mMakUpWat_flow_nominal,
    dpRecLoo_nominal=dpRecLoo_nominal,
    mRecLoo_flow_nominal=mRecLoo_flow_nominal,
    cycCon=cycCon,
    numRecPum=numRecPum,
    redeclare package MediumRecWat = MediumRecWat,
    perRecPum=perRecPum)
    "Water basin"
    annotation (Placement(transformation(extent={{0,-120},{20,-100}})));

equation
  connect(watBas.mMakUpWat_flow, mMakUpWat_flow)
    annotation (Line(points={{22,-116},{80,-116},{80,-130},{120,-130}},
      color={0,0,127}));
  connect(wetMod, watBas.wetMod)
    annotation (Line(points={{-120,-60},{-80,-60},{-80,-116},{-2,-116}},
      color={255,0,255}));
  connect(watBas.mBloDowWat_flow, mBloDowWat_flow)
    annotation (Line(points={{22,-104},{70,-104},{70,-50},{120,-50}},
      color={0,0,127}));
  connect(watBas.PRecPumGro, PRecPumGro)
    annotation (Line(points={{22,-110},{80,-110},{80,-90},{120,-90}},
      color={0,0,127}));
  connect(rigMedPadCal.mEvaWat_flow, mEvaWat_flow)
    annotation (Line(points={{42,45},{90,45},{90,70},{120,70}}, color={0,0,127}));
  connect(rigMedPadCal.mEvaWat_flow, watBas.mEvaWat_flow)
    annotation (Line(points={{42,45},{60,45},{60,-80},{-20,-80},{-20,-104},
      {-2,-104}}, color={0,0,127}));
  connect(wetMod, rigMedPadCal.wetMod)
    annotation (Line(points={{-120,-60},{-70,-60},{-70,58},{18,58}},
      color={255,0,255}));

  annotation (defaultComponentName="padWitBas",
    Icon(coordinateSystem(preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}, grid={2,2}),
      graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,140},{100,100}},
          textColor={0,0,255},
          textString="%name"),
        Line(points={{-45,-65},{-75,-65},{-75,60},{-10,60},{-10,70}},
          color={28,108,200}, thickness=1),
        Ellipse(
          extent={{-86,-29},{-64,-51}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-81,-47},{-69,-47},{-75,-34},{-81,-47}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-100,5},{-45,-5}},
          lineColor={0,0,255},
          fillColor={0,0,255},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{45,5},{100,-5}},
          lineColor={255,0,0},
          fillColor={255,0,0},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-45,75},{45,-15}},
          lineColor={160,120,0},
          fillColor={255,249,196},
          fillPattern=FillPattern.CrossDiag),
        Polygon(
          points={{-18,70},{-2,70},{-10,57},{-18,70}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-30,43},{-32,35},{-27,32},{-21,35},{-23,43},{-27,52},{-30,43}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{4,43},{2,35},{7,32},{13,35},{11,43},{7,52},{4,43}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-30,11},{-32,3},{-27,0},{-21,3},{-23,11},{-27,20},{-30,11}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{4,11},{2,3},{7,0},{13,3},{11,11},{7,20},{4,11}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Line(points={{75,-20},{30,-20},{30,-32}}, color={28,108,200}, thickness=1),
        Polygon(
          points={{22,-32},{38,-32},{30,-44},{22,-32}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-45,-45},{55,-75}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Line(points={{-50,-30},{-50,-80},{60,-80},{60,-30}}, color={95,95,95},
          thickness=1),
        Line(points={{-45,-45},{-30,-41},{-15,-45},{0,-41},{15,-45},{30,-41},
          {45,-45},{55,-45}}, color={28,108,200}, thickness=1)}),
    Diagram(coordinateSystem(preserveAspectRatio=false, grid={2,2},
        extent={{-100,-140},{100,100}})),
    Documentation(info="<html>
<p>
Model of a rigid media pad with a water basin.
</p>
<p>
This model extends
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.RigidMediaPad\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.RigidMediaPad</a>,
which cools and humidifies the airstream by evaporating water from the pad, and
calculates the air pressure drop.
</p>
<p>
This model also uses
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.WaterBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.WaterBasin</a>,
which recirculates water with a pump group, removes blowdown water, and adds make-up
water to control the basin water level. Refer to these two models for more detail.
</p>
<p>
The boolean input <code>wetMod</code> switches both the pad and the basin between the
wet mode (<code>wetMod = true</code>) and the dry mode (<code>wetMod = false</code>).
The water that evaporates from the pad is removed from the recirculation loop of the
basin.
</p>
<p>
Note that this model works correctly only when the air flows from
<code>port_a</code> to <code>port_b</code>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
November 27, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end PadWithBasin;
