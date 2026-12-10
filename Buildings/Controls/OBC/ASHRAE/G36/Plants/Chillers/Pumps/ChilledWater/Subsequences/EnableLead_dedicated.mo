within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Subsequences;
block EnableLead_dedicated
  "Sequence to enable or disable the lead pump of plants with dedicated primary chilled water pumps"

  final parameter Real offTimThr(
    final unit="s",
    final quantity="Time")=180
      "Threshold to check lead chiller off time";

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uPla
    "True: plant is enabled"
    annotation (Placement(transformation(extent={{-140,50},{-100,90}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uLeaChiEna
    "True: lead chiller is enabled"
    annotation (Placement(transformation(extent={{-140,20},{-100,60}}),
        iconTransformation(extent={{-140,10},{-100,50}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uLeaChiSta
    "True: lead chiller is proven on"
    annotation (Placement(transformation(extent={{-140,-60},{-100,-20}}),
        iconTransformation(extent={{-140,-50},{-100,-10}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uLeaChiWatReq
    "True: lead chiller is requesting chilled water"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yLea
    "Lead pump status setpoint"
    annotation (Placement(transformation(extent={{100,50},{140,90}}),
        iconTransformation(extent={{100,-20},{140,20}})));

  Buildings.Controls.OBC.CDL.Logical.Latch leaPumSta
    "Lead pump status"
    annotation (Placement(transformation(extent={{40,60},{60,80}})));

protected
  Buildings.Controls.OBC.CDL.Logical.Or or2 "Logical or"
    annotation (Placement(transformation(extent={{40,-50},{60,-30}})));
  Buildings.Controls.OBC.CDL.Logical.Not noChiWatReq "No chilled water request"
    annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
  Buildings.Controls.OBC.CDL.Logical.Not proOff "Lead chiller proven off"
    annotation (Placement(transformation(extent={{-80,-50},{-60,-30}})));
  Buildings.Controls.OBC.CDL.Logical.Timer tim(
    final t=offTimThr)
    "Check if the chiller has been OFF for more than 3 minutes"
    annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  Buildings.Controls.OBC.CDL.Logical.And and2 "Logical and"
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  Buildings.Controls.OBC.CDL.Logical.Not disLeaChi "Disabled lead chiller"
    annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  Buildings.Controls.OBC.CDL.Logical.Edge disLeaPum
    "Disable lead pump when the input has rising edge"
    annotation (Placement(transformation(extent={{0,30},{20,50}})));
  Buildings.Controls.OBC.CDL.Logical.Not notPla
    "Plant disabled"
    annotation (Placement(transformation(extent={{-96,80},{-82,94}})));
  Buildings.Controls.OBC.CDL.Logical.Not plaBuf
    "Buffered plant enable signal"
    annotation (Placement(transformation(extent={{-76,80},{-62,94}})));
  Buildings.Controls.OBC.CDL.Logical.Pre prePla(
    final pre_u_start=false)
    "Previous plant enable signal"
    annotation (Placement(transformation(extent={{-56,80},{-42,94}})));
  Buildings.Controls.OBC.CDL.Logical.Not notPrePla
    "Negated previous plant enable signal"
    annotation (Placement(transformation(extent={{-36,80},{-22,94}})));
  Buildings.Controls.OBC.CDL.Logical.And plaRis
    "True when plant becomes enabled at initialization or runtime"
    annotation (Placement(transformation(extent={{-16,76},{-2,90}})));
  Buildings.Controls.OBC.CDL.Logical.And plaAndChi
    "Plant and lead chiller enabled"
    annotation (Placement(transformation(extent={{-16,58},{-2,72}})));
  Buildings.Controls.OBC.CDL.Logical.Or setLea
    "Enable lead pump"
    annotation (Placement(transformation(extent={{8,66},{22,80}})));
  Buildings.Controls.OBC.CDL.Logical.Or clrLea
    "Disable lead pump on chiller off condition or plant disable"
    annotation (Placement(transformation(extent={{24,34},{36,48}})));
equation
  connect(uLeaChiWatReq, noChiWatReq.u)
    annotation (Line(points={{-120,-80},{-82,-80}}, color={255,0,255}));
  connect(uLeaChiSta, proOff.u)
    annotation (Line(points={{-120,-40},{-82,-40}}, color={255,0,255}));
  connect(proOff.y, tim.u)
    annotation (Line(points={{-58,-40},{-42,-40}}, color={255,0,255}));
  connect(noChiWatReq.y, or2.u2)
    annotation (Line(points={{-58,-80},{30,-80},{30,-48},{38,-48}},
      color={255,0,255}));
  connect(uLeaChiEna, disLeaChi.u)
    annotation (Line(points={{-120,40},{-82,40}}, color={255,0,255}));
  connect(disLeaChi.y, and2.u1)
    annotation (Line(points={{-58,40},{-42,40}}, color={255,0,255}));
  connect(or2.y, and2.u2)
    annotation (Line(points={{62,-40},{80,-40},{80,-10},{-50,-10},{-50,32},{-42,
          32}},  color={255,0,255}));
  connect(uPla, notPla.u)
    annotation (Line(points={{-120,70},{-104,70},{-104,87},{-98,87}},
      color={255,0,255}));
  connect(notPla.y, plaBuf.u)
    annotation (Line(points={{-80,87},{-78,87}}, color={255,0,255}));
  connect(plaBuf.y, prePla.u)
    annotation (Line(points={{-60,87},{-58,87}}, color={255,0,255}));
  connect(prePla.y, notPrePla.u)
    annotation (Line(points={{-40,87},{-38,87}}, color={255,0,255}));
  connect(uPla, plaRis.u1)
    annotation (Line(points={{-120,70},{-20,70},{-20,86},{-18,86}},
      color={255,0,255}));
  connect(notPrePla.y, plaRis.u2)
    annotation (Line(points={{-20,87},{-18,80}}, color={255,0,255}));
  connect(uPla, plaAndChi.u1)
    annotation (Line(points={{-120,70},{-20,70},{-20,68},{-18,68}},
      color={255,0,255}));
  connect(uLeaChiEna, plaAndChi.u2)
    annotation (Line(points={{-120,40},{-90,40},{-90,62},{-18,62}},
      color={255,0,255}));
  connect(plaRis.y, setLea.u1)
    annotation (Line(points={{0,83},{6,76}}, color={255,0,255}));
  connect(plaAndChi.y, setLea.u2)
    annotation (Line(points={{0,65},{6,70}}, color={255,0,255}));
  connect(setLea.y, leaPumSta.u)
    annotation (Line(points={{24,73},{38,70}}, color={255,0,255}));
  connect(and2.y, disLeaPum.u)
    annotation (Line(points={{-18,40},{-2,40}}, color={255,0,255}));
  connect(disLeaPum.y, clrLea.u1)
    annotation (Line(points={{22,40},{22,44}}, color={255,0,255}));
  connect(notPla.y, clrLea.u2)
    annotation (Line(points={{-80,87},{-80,100},{20,100},{20,38},{22,38}},
      color={255,0,255}));
  connect(clrLea.y, leaPumSta.clr)
    annotation (Line(points={{38,41},{38,64}}, color={255,0,255}));
  connect(tim.passed, or2.u1) annotation (Line(points={{-18,-48},{20,-48},{20,-40},
          {38,-40}}, color={255,0,255}));
  connect(leaPumSta.y, yLea)
    annotation (Line(points={{62,70},{120,70}}, color={255,0,255}));
annotation (
  defaultComponentName="enaLeaChiPum",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-98,42},{-44,20}},
          textColor={255,0,255},
          textString="uLeaChiEna"),
        Text(
          extent={{62,10},{98,-6}},
          textColor={255,0,255},
          textString="yUp"),
        Text(
          extent={{-100,150},{100,110}},
          textColor={0,0,255},
          textString="%name"),
        Text(
          extent={{-98,-18},{-44,-40}},
          textColor={255,0,255},
          textString="uLeaChiOn"),
        Text(
          extent={{-98,-68},{-26,-90}},
          textColor={255,0,255},
          textString="uLeaChiWatReq"),
        Text(
          extent={{-94,90},{-74,74}},
          textColor={255,0,255},
          textString="uPla")}),
  Diagram(coordinateSystem(preserveAspectRatio=false)),
  Documentation(info="<html>
<p>
Block that enables and disables the leading primary chilled water pump, for plants
with dedicated primary chilled water pumps and parallel chillers, 
according to ASHRAE Guideline 36-2021, section 5.20.6.6.
</p>
<p>
The lead primary chilled water pump should be enabled when the plant is enabled
(<code>uPla</code> = true). It should be disabled when the lead 
chiller is disabled (<code>uLeaChiEna</code> = false) and either the lead chiller
has been proven off (<code>uLeaChiSta</code> = false) for 3 minutes or is not
requesting chilled water flow (<code>uLeaChiWatReq</code> = false).
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Updated set and clear logic of <code>leaPumSta</code> so the lead pump re-enables when <code>uLeaChiEna</code> cycles on while <code>uPla</code> is <code>true</code> and disables whenever <code>uPla</code> becomes <code>false</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
August 1, 2020, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end EnableLead_dedicated;
