within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Subsequences;
block EnableLag_primary_dP
  "Sequences for enabling and disabling lag pumps for primary-only plants using differential pressure pump speed control"
  parameter Integer nPum = 2 "Total number of pumps";
  parameter Real timPer(
    final unit="s",
    final quantity="Time")=600
      "Delay time period for enabling and disabling lag pumps";
  parameter Real staCon = -0.03 "Constant used in the staging equation"
    annotation (Dialog(tab="Advanced"));
  parameter Real relFloHys = 0.01
    "Constant value used in hysteresis for checking relative flow rate"
    annotation (Dialog(tab="Advanced"));
  parameter Integer nPum_nominal(
    final max = nPum,
    final min = 1) = nPum
    "Total number of pumps that operate at design conditions"
    annotation (Dialog(group="Nominal conditions"));
  parameter Real VChiWat_flow_nominal(
    final unit="m3/s",
    final quantity="VolumeFlowRate",
    final min=1e-6)=0.5
    "Total plant design chilled water flow rate"
    annotation (Dialog(group="Nominal conditions"));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput VChiWat_flow(
    final unit="m3/s",
    final quantity="VolumeFlowRate") "Chilled water flow"
    annotation (Placement(transformation(extent={{-260,60},{-220,100}}),
      iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChiWatPum[nPum]
    "Chilled water pump status"
    annotation (Placement(transformation(extent={{-260,-20},{-220,20}}),
      iconTransformation(extent={{-140,-58},{-100,-18}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yUp
    "Next lag pump status, a rising edge indicates that next lag pump should be enabled"
    annotation (Placement(transformation(extent={{220,80},{260,120}}),
      iconTransformation(extent={{100,20},{140,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yDown
    "Last lag pump status, an edge indicates that last lag pump should be disabled"
    annotation (Placement(transformation(extent={{220,-190},{260,-150}}),
      iconTransformation(extent={{100,-60},{140,-20}})));

  Buildings.Controls.OBC.CDL.Reals.Hysteresis enaPum(
    final uLow=(-1)*relFloHys,
    final uHigh=relFloHys)
    "Check if the condition for enabling next lag pump is satisfied"
    annotation (Placement(transformation(extent={{-80,90},{-60,110}})));
  Buildings.Controls.OBC.CDL.Reals.Hysteresis disPum(
    final uLow=(-1)*relFloHys,
    final uHigh=relFloHys)
    "Check if the condition for disabling last lag pump is satisfied"
    annotation (Placement(transformation(extent={{-80,-160},{-60,-140}})));
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter chiWatFloRat(
    final k=1/VChiWat_flow_nominal) "Chiller water flow ratio"
    annotation (Placement(transformation(extent={{-200,70},{-180,90}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Generic.TimerWithReset tim(
    final t=timPer)
    "Check if it has passed the threshold time"
    annotation (Placement(transformation(extent={{80,110},{100,130}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Generic.TimerWithReset tim1(
    final t=timPer)
    "Check if it has passed the threshold time"
    annotation (Placement(transformation(extent={{80,-180},{100,-160}})));

protected
  Buildings.Controls.OBC.CDL.Conversions.BooleanToInteger booToInt[nPum]
    "Convert boolean input to integer number"
    annotation (Placement(transformation(extent={{-200,-10},{-180,10}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum numOpePum(final nin=nPum)
    "Total number of operating pumps"
    annotation (Placement(transformation(extent={{-140,-10},{-120,10}})));
  Buildings.Controls.OBC.CDL.Conversions.IntegerToReal intToRea
    "Convert integer to real"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  Buildings.Controls.OBC.CDL.Reals.AddParameter addPar1(
    final p=-1) "Add real inputs"
    annotation (Placement(transformation(extent={{-20,-50},{0,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub2
    "Find inputs difference"
    annotation (Placement(transformation(extent={{-120,90},{-100,110}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub1
    "Find inputs difference"
    annotation (Placement(transformation(extent={{-120,-160},{-100,-140}})));
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter nomPum(
    final k=1/nPum_nominal)
    "Pump number ratio"
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  Buildings.Controls.OBC.CDL.Reals.MultiplyByParameter nomPum1(
    final k=1/nPum_nominal)
    "Pump number ratio"
    annotation (Placement(transformation(extent={{20,-50},{40,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant con2(
    final k=-staCon)
    "Constant"
    annotation (Placement(transformation(extent={{20,-90},{40,-70}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub
    "Input difference"
    annotation (Placement(transformation(extent={{80,-50},{100,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Subtract sub3
    "Input difference"
    annotation (Placement(transformation(extent={{80,30},{100,50}})));
  Buildings.Controls.OBC.CDL.Integers.GreaterThreshold intGreThr(final t=0)
    "Check if the lead pump has been enabled"
    annotation (Placement(transformation(extent={{-100,-70},{-80,-50}})));
  Buildings.Controls.OBC.CDL.Integers.LessThreshold lesMaxPum(final t=nPum)
    "Check if operating pumps are fewer than total pumps"
    annotation (Placement(transformation(extent={{-100,-96},{-80,-76}})));
  Buildings.Controls.OBC.CDL.Logical.And canUp
    "Check if lead pump is operating and a lag pump is available"
    annotation (Placement(transformation(extent={{-54,-82},{-34,-62}})));
  Buildings.Controls.OBC.CDL.Integers.GreaterThreshold greOnePum(final t=1)
    "Check if more than one pump is operating"
    annotation (Placement(transformation(extent={{-100,-122},{-80,-102}})));
  Buildings.Controls.OBC.CDL.Logical.And enaPum1
    "Enable pump"
    annotation (Placement(transformation(extent={{-20,110},{0,130}})));
  Buildings.Controls.OBC.CDL.Logical.And disPum1
    "Disable pump"
    annotation (Placement(transformation(extent={{-20,-160},{0,-140}})));
  Buildings.Controls.OBC.CDL.Integers.Change cha
    "Check if there is change in the number of enabled pumps"
    annotation (Placement(transformation(extent={{-100,30},{-80,50}})));

equation
  connect(VChiWat_flow,chiWatFloRat. u)
    annotation (Line(points={{-240,80},{-202,80}}, color={0,0,127}));
  connect(uChiWatPum,booToInt. u)
    annotation (Line(points={{-240,0},{-202,0}}, color={255,0,255}));
  connect(booToInt.y,numOpePum. u)
    annotation (Line(points={{-178,0},{-142,0}},
      color={255,127,0}));
  connect(numOpePum.y,intToRea. u)
    annotation (Line(points={{-118,0},{-102,0}}, color={255,127,0}));
  connect(sub2.y, enaPum.u)
    annotation (Line(points={{-98,100},{-82,100}}, color={0,0,127}));
  connect(sub1.y, disPum.u)
    annotation (Line(points={{-98,-150},{-82,-150}}, color={0,0,127}));
  connect(intToRea.y, addPar1.u)
    annotation (Line(points={{-78,0},{-30,0},{-30,-40},{-22,-40}},
      color={0,0,127}));
  connect(chiWatFloRat.y, sub2.u1)
    annotation (Line(points={{-178,80},{-160,80},{-160,106},{-122,106}},
      color={0,0,127}));
  connect(chiWatFloRat.y, sub1.u2)
    annotation (Line(points={{-178,80},{-160,80},{-160,-156},{-122,-156}},
      color={0,0,127}));
  connect(intToRea.y, nomPum.u)
    annotation (Line(points={{-78,0},{18,0}}, color={0,0,127}));
  connect(addPar1.y, nomPum1.u)
    annotation (Line(points={{2,-40},{18,-40}}, color={0,0,127}));
  connect(nomPum.y, sub3.u1)
    annotation (Line(points={{42,0},{50,0},{50,46},{78,46}}, color={0,0,127}));
  connect(nomPum1.y, sub.u1) annotation (Line(points={{42,-40},{50,-40},{50,-34},
          {78,-34}}, color={0,0,127}));
  connect(con2.y, sub3.u2) annotation (Line(points={{42,-80},{60,-80},{60,34},{78,
          34}}, color={0,0,127}));
  connect(con2.y, sub.u2) annotation (Line(points={{42,-80},{60,-80},{60,-46},{78,
          -46}}, color={0,0,127}));
  connect(sub3.y, sub2.u2) annotation (Line(points={{102,40},{120,40},{120,70},{
          -140,70},{-140,94},{-122,94}}, color={0,0,127}));
  connect(sub.y, sub1.u1) annotation (Line(points={{102,-40},{120,-40},{120,-100},
          {-140,-100},{-140,-144},{-122,-144}},       color={0,0,127}));
  connect(numOpePum.y, intGreThr.u) annotation (Line(points={{-118,0},{-110,0},{
          -110,-60},{-102,-60}}, color={255,127,0}));
  connect(numOpePum.y, lesMaxPum.u)
    annotation (Line(points={{-118,0},{-110,0},{-110,-86},{-102,-86}},
      color={255,127,0}));
  connect(numOpePum.y, greOnePum.u)
    annotation (Line(points={{-118,0},{-110,0},{-110,-112},{-102,-112}},
      color={255,127,0}));
  connect(intGreThr.y, canUp.u1)
    annotation (Line(points={{-78,-60},{-66,-60},{-66,-68},{-56,-68}},
      color={255,0,255}));
  connect(lesMaxPum.y, canUp.u2)
    annotation (Line(points={{-78,-86},{-66,-86},{-66,-76},{-56,-76}},
      color={255,0,255}));
  connect(enaPum.y, enaPum1.u1)
    annotation (Line(points={{-58,100},{-50,100},{-50,120},{-22,120}},
          color={255,0,255}));
  connect(disPum.y, disPum1.u1)
    annotation (Line(points={{-58,-150},{-22,-150}}, color={255,0,255}));
  connect(canUp.y, enaPum1.u2)
    annotation (Line(points={{-32,-72},{-28,-72},{-28,112},{-22,112}},
      color={255,0,255}));
  connect(greOnePum.y, disPum1.u2)
    annotation (Line(points={{-78,-112},{-40,-112},{-40,-158},{-22,-158}},
      color={255,0,255}));
  connect(numOpePum.y, cha.u) annotation (Line(points={{-118,0},{-110,0},{-110,
          40},{-102,40}}, color={255,127,0}));
  connect(cha.up, tim.reset) annotation (Line(points={{-78,46},{40,46},{40,112},
          {78,112}}, color={255,0,255}));
  connect(enaPum1.y, tim.u)
    annotation (Line(points={{2,120},{78,120}}, color={255,0,255}));
  connect(tim.passed, yUp) annotation (Line(points={{102,112},{160,112},{160,100},
          {240,100}}, color={255,0,255}));
  connect(disPum1.y, tim1.u) annotation (Line(points={{2,-150},{40,-150},{40,-170},
          {78,-170}}, color={255,0,255}));
  connect(cha.down, tim1.reset) annotation (Line(points={{-78,34},{-50,34},{-50,
          -178},{78,-178}}, color={255,0,255}));
  connect(tim1.passed, yDown) annotation (Line(points={{102,-178},{160,-178},{160,
          -170},{240,-170}}, color={255,0,255}));
annotation (
  defaultComponentName="enaLagChiPum",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
       graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,150},{100,110}},
          textColor={0,0,255},
          textString="%name"),
        Text(
          extent={{-98,52},{-38,30}},
          textColor={0,0,127},
          textString="VChiWat_flow"),
        Text(
          extent={{-98,-24},{-34,-48}},
          textColor={255,0,255},
          textString="uChiWatPum"),
        Text(
          extent={{64,48},{98,34}},
          textColor={255,0,255},
          textString="yUp"),
        Text(
          extent={{62,-26},{96,-50}},
          textColor={255,0,255},
          textString="yDown")}),
  Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-220,-200},{220,200}})),
  Documentation(info="<html>
<p>
Block that enables and disables lag primary chilled water pump, for plants
with headered primary chilled water pumps,
according to ASHRAE Guideline 36-2021,
section 5.20.6 Primary chilled water pumps, part 5.20.6.6.
</p>
<p>
Chilled water pump shall be staged as a function of chilled water flow ratio (CHWFR),
i.e., the ratio of current chilled water flow <code>VChiWat_flow</code> to design
flow <code>VChiWat_flow_nominal</code>, and the number of pumps <code>num_nominal</code>
that operate at design conditions. Pumps are assumed to be equally sized.
</p>
<pre>
                  VChiWat_flow
     CHWFR = ----------------------
              VChiWat_flow_nominal
</pre>
<p>
1. Start the next lag pump <code>yNexLagPum</code> whenever the following is
true for 10 minutes:
</p>
<pre>
              Number_of_operating_pumps
     CHWFR &gt; ---------------------------  - 0.03
                       num_nominal
</pre>
<p>
2. Shut off the last lag pump whenever the following is true for 10 minutes:
</p>
<pre>
              Number_of_operating_pumps - 1
     CHWFR &le; -------------------------------  - 0.03
                       num_nominal
</pre>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Propagated parameter <code>staCon</code> to <code>con2</code> and added operating pump count bounds on <code>enaPum1</code> and <code>disPum1</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
January 28, 2019, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end EnableLag_primary_dP;
