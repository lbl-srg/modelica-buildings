within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils;
model WetCoilAirToAirWithBasin
  "Wet coil air to air with basin"
  extends Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAir;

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
  parameter Integer numRecPum=1
    "Number of recirculation pumps";
  replaceable package MediumRecWat = Buildings.Media.Water
    "Recirculation water medium";
  replaceable parameter Buildings.Fluid.Movers.Data.Generic perRecPum
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Performance record for the recirculation pump"
    annotation (choicesAllMatching=true,
      Placement(transformation(extent={{-80,140},{-60,160}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealOutput PRecPumGro
    "Recirculation pump group total electrical power"
    annotation (Placement(transformation(extent={{100,130},{120,150}}),
      iconTransformation(extent={{100,20},{120,40}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mBloDowWat_flow
    "Blowdown water mass flow rate"
    annotation (Placement(transformation(extent={{100,150},{120,170}}),
      iconTransformation(extent={{100,80},{120,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mMakUpWat_flow
    "Makeup water flow"
    annotation (Placement(transformation(extent={{100,110},{120,130}}),
      iconTransformation(extent={{100,-10},{120,10}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulSecOut(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Calculated dry bulb temperature of the secondary outlet air"
    annotation (Placement(transformation(extent={{100,90},{120,110}}),
      iconTransformation(extent={{100,-40},{120,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mEvaWat_flow(
    final unit="kg/s",
    final quantity="MassFlowRate")
    "Liquid-water mass flow rate calculated to evaporate into the secondary air"
    annotation (Placement(transformation(extent={{100,70},{120,90}}),
      iconTransformation(extent={{100,-100},{120,-80}})));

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
    annotation (Placement(transformation(extent={{-20,120},{0,140}})));

equation
  connect(watBas.mBloDowWat_flow, mBloDowWat_flow)
    annotation (Line(points={{2,136},{40,136},{40,160},{110,160}}, color={0,0,127}));
  connect(watBas.PRecPumGro, PRecPumGro)
    annotation (Line(points={{2,130},{60,130},{60,140},{110,140}}, color={0,0,127}));
  connect(watBas.mMakUpWat_flow, mMakUpWat_flow)
    annotation (Line(points={{2,124},{60,124},{60,120},{110,120}}, color={0,0,127}));
  connect(wetMod, watBas.wetMod)
    annotation (Line(points={{-120,0},{-90,0},{-90,124},{-22,124}},
      color={255,0,255}));
  connect(wetCoiAirToAirCal.TDryBulSecOut, TDryBulSecOut)
    annotation (Line(points={{41.6667,85},{50,85},{50,100},{110,100}},
      color={0,0,127}));
  connect(wetCoiAirToAirCal.mEvaWat_flow, mEvaWat_flow)
    annotation (Line(points={{41.6667,75},{50,75},{50,64},{90,64},{90,80},{110,80}},
      color={0,0,127}));
  connect(wetCoiAirToAirCal.mEvaWat_flow, watBas.mEvaWat_flow)
    annotation (Line(points={{41.6667,75},{50,75},{50,64},{90,64},{90,170},{-40,170},
      {-40,136},{-22,136}}, color={0,0,127}));

  annotation (defaultComponentName="wetCoiAirToAirWitBas",
    Icon(coordinateSystem(preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}, grid={2,2}),
      graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-40,70},{40,-10}},
          lineColor={0,127,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid),
        Line(points={{-25,60},{25,60},{25,45},{-25,45},{-25,30},{25,30},{25,15},
          {-25,15},{-25,0},{25,0},{25,-5},{-25,-5}}, color={95,95,95}, thickness=1),
        Line(points={{-100,60},{100,60}}, color={0,127,255}, thickness=1),
        Polygon(
          points={{68,66},{84,60},{68,54},{68,66}},
          lineColor={0,127,255},
          fillColor={0,127,255},
          fillPattern=FillPattern.Solid),
        Line(points={{-100,-60},{-80,-60},{-80,25},{-40,25}}, color={0,127,255},
          thickness=1),
        Line(points={{40,25},{80,25},{80,-60},{100,-60}}, color={0,127,255},
          thickness=1),
        Polygon(
          points={{-52,30},{-42,25},{-52,20},{-52,30}},
          lineColor={0,127,255},
          fillColor={0,127,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{58,30},{68,25},{58,20},{58,30}},
          lineColor={0,127,255},
          fillColor={0,127,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-40,-54},{40,-80}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Line(points={{-45,-46},{-45,-85},{45,-85},{45,-46}}, color={95,95,95},
          thickness=1),
        Line(points={{-40,-54},{-25,-50},{-10,-54},{5,-50},{20,-54},{40,-50}},
          color={28,108,200}, thickness=1),
        Line(points={{-25,-54},{-25,76},{0,76},{0,68}}, color={28,108,200},
          thickness=1),
        Ellipse(
          extent={{-37,-24},{-13,-48}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-31,-43},{-19,-43},{-25,-30},{-31,-43}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid),
        Line(points={{25,-10},{25,-54}}, color={28,108,200}, thickness=1),
        Polygon(
          points={{19,-46},{31,-46},{25,-56},{19,-46}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-5,-18},{-7,-24},{-2,-27},{4,-24},{2,-18},{-2,-12},{-5,-18}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{11,-18},{9,-24},{14,-27},{20,-24},{18,-18},{14,-12},{11,-18}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier)}),
    Diagram(coordinateSystem(preserveAspectRatio=false, grid={2,2},
        extent={{-100,-100},{100,180}})),
    Documentation(revisions="<html>
<ul>
<li>
December 22, 2026, by Weiping Huang:<br/>
Updated the documentation for the effectiveness-NTU dry-coil calculation and for the
secondary outlet state, which is now imposed on the secondary air stream.
</li>
<li>
December 20, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>",
      info="<html>
<p>
Model of an unfinned air-to-air wet-coil heat exchanger with a water basin.
</p>
<p>
This model extends
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAir\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.WetCoilAirToAir</a>,
which cools the primary air indirectly by evaporating water into the secondary air, or
by dry heat exchange if no water is sprayed.
</p>
<p>
This model also uses
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.WaterBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.WaterBasin</a>,
which recirculates water with a pump group, removes blowdown water, and adds make-up
water to control the basin water level. Refer to these two models for more detail.
</p>
<p>
The boolean input <code>wetMod</code> switches both the coil and the basin between the
wet mode (<code>wetMod = true</code>) and the dry mode (<code>wetMod = false</code>).
The water that evaporates from the coil is removed from the recirculation loop of the
basin. The spray water temperature is set by the parameter <code>TWatSpray</code> and
does not depend on the water temperature in the basin.
</p>
<p>
Note that this model works correctly only when <code>port_a1</code> and
<code>port_a2</code> are the inlets, and <code>port_b1</code> and
<code>port_b2</code> are the outlets.
</p>
</html>"));
end WetCoilAirToAirWithBasin;
