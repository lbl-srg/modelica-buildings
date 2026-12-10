within Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.EnabledWSE.Subsequences;
block IntegratedOperation
  "Tower fan speed control when the waterside economizer is enabled and the chillers are running"

  parameter Integer nChi = 2 "Total number of chillers";
  parameter Real chiMinCap[nChi](
    each final unit="W",
    final quantity=fill("HeatFlowRate", nChi))={1e4, 1e4}
    "Minimum cycling load below which chiller will begin cycling";
  parameter Real fanSpeMin = 0.1 "Minimum cooling tower fan speed";
  parameter Buildings.Controls.OBC.CDL.Types.SimpleController conTyp=
    Buildings.Controls.OBC.CDL.Types.SimpleController.PI
    "Type of controller"
    annotation (Dialog(group="Load controller"));
  parameter Real k=1 "Gain of controller"
    annotation (Dialog(group="Load controller"));
  parameter Real Ti(final quantity="Time", final unit="s")=0.5
    "Time constant of integrator block"
    annotation (Dialog(group="Load controller",
                       enable=conTyp==Buildings.Controls.OBC.CDL.Types.SimpleController.PI or
                              conTyp==Buildings.Controls.OBC.CDL.Types.SimpleController.PID));
  parameter Real Td(final quantity="Time", final unit="s")=0.1
    "Time constant of derivative block"
    annotation (Dialog(group="Load controller",
                       enable=conTyp==Buildings.Controls.OBC.CDL.Types.SimpleController.PD or
                              conTyp==Buildings.Controls.OBC.CDL.Types.SimpleController.PID));
  parameter Real yMax=1 "Upper limit of load controller output"
    annotation (Dialog(group="Load controller"));
  parameter Real yMin=0 "Lower limit of load controller output"
    annotation (Dialog(group="Load controller"));
  parameter Real intModTim(final quantity="Time", final unit="s")=600
    "Threshold time after switching from WSE-only mode to integrated mode"
    annotation (Dialog(tab="Advanced"));

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uChi[nChi]
    "Vector of chillers proven on status: true=ON"
    annotation (Placement(transformation(extent={{-200,80},{-160,120}}),
      iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput uChiLoa(
    final unit="W",
    final quantity="HeatFlowRate")
    "Current cooling load"
    annotation (Placement(transformation(extent={{-200,40},{-160,80}}),
      iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uWse
    "Waterside economizer enabling status: true=ON"
    annotation (Placement(transformation(extent={{-200,-20},{-160,20}}),
      iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput ySpeSet(
    final min=0,
    final max=1,
    final unit="1")
    "Tower fan speed setpoint when WSE is enabled and there is any chiller running"
    annotation (Placement(transformation(extent={{160,-88},{200,-48}}),
      iconTransformation(extent={{100,-20},{140,20}})));

  Buildings.Controls.OBC.CDL.Reals.Switch fanSpe
    "Switch from the holding maximum speed to regulated speed"
    annotation (Placement(transformation(extent={{120,-78},{140,-58}})));

protected
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant chiMinCycLoa[nChi](
    final k=chiMinCap)
    "Minimum cycling load of each chiller"
    annotation (Placement(transformation(extent={{-120,130},{-100,150}})));
  Buildings.Controls.OBC.CDL.Reals.Switch swi[nChi] "Logical switch"
    annotation (Placement(transformation(extent={{-60,90},{-40,110}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant zer[nChi](
    final k=fill(0, nChi)) "Zero constant"
    annotation (Placement(transformation(extent={{-120,70},{-100,90}})));
  Buildings.Controls.OBC.Utilities.PIDWithEnable loaCon(
    final controllerType=conTyp,
    final k=k,
    final Ti=Ti,
    final Td=Td,
    final yMax=yMax,
    final yMin=yMin,
    final reverseActing=false,
    final y_reset=yMax)
    "Controller to maintain chiller load at the sum of minimum cycling load of operating chillers"
    annotation (Placement(transformation(extent={{80,90},{100,110}})));
  Buildings.Controls.OBC.CDL.Reals.MultiSum totMinCycLoa(
    final k=fill(1.1, nChi),
    final nin=nChi)
    "Sum of minimum cycling load for the operating chillers"
    annotation (Placement(transformation(extent={{-20,90},{0,110}})));
  Buildings.Controls.OBC.CDL.Reals.MultiSum minCycLoa(final nin=nChi)
    "Sum of minimum cycling load for all chillers"
    annotation (Placement(transformation(extent={{-20,130},{0,150}})));
  Buildings.Controls.OBC.CDL.Reals.Divide div "Output first input divided by second input"
    annotation (Placement(transformation(extent={{40,90},{60,110}})));
  Buildings.Controls.OBC.CDL.Reals.Divide div1 "Output first input divided by second input"
    annotation (Placement(transformation(extent={{40,50},{60,70}})));
  Buildings.Controls.OBC.CDL.Logical.MultiOr chiOn(final nin=nChi)
    "Check if there is any chiller running"
    annotation (Placement(transformation(extent={{-120,20},{-100,40}})));
  Buildings.Controls.OBC.CDL.Reals.Line regFanSpe "Regulated fan speed"
    annotation (Placement(transformation(extent={{60,-50},{80,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant zer1(
    final k=yMin) "Load control minimum limit"
    annotation (Placement(transformation(extent={{0,-30},{20,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant one(
    final k=yMax)
    "Load control maximum limit"
    annotation (Placement(transformation(extent={{-40,-70},{-20,-50}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant minTowSpe(
    final k=fanSpeMin)
    "Minimum speed"
    annotation (Placement(transformation(extent={{-40,-30},{-20,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant maxTowSpe(final k=1)
    "Maximum tower fan speed"
    annotation (Placement(transformation(extent={{0,-70},{20,-50}})));
  Buildings.Controls.OBC.CDL.Logical.And froWseOnl
    "Check if it switches from WSE only mode to integrated operation mode"
    annotation (Placement(transformation(extent={{-40,-120},{-20,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Latch lat
    "Logical latch, maintain ON signal until condition changes"
    annotation (Placement(transformation(extent={{20,-120},{40,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Timer intOpeTim(
    final t=intModTim)
    "Count the time after plant switching from WSE-only mode to integrated operation mode"
    annotation (Placement(transformation(extent={{120,-150},{140,-130}})));
  Buildings.Controls.OBC.CDL.Logical.And and3 "Logical and"
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  Buildings.Controls.OBC.CDL.Logical.Pre pre
    "Breaks algebraic loops by an infinitesimal small time delay"
    annotation (Placement(transformation(extent={{-20,-150},{0,-130}})));
  Buildings.Controls.OBC.CDL.Logical.And intOpeMod
    "Enable integrated operation mode"
    annotation (Placement(transformation(extent={{0,10},{20,30}})));
  Buildings.Controls.OBC.CDL.Logical.Not notSwi "Not just switch"
    annotation (Placement(transformation(extent={{80,-120},{100,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Not noChi
    "True when no chiller is running"
    annotation (Placement(transformation(extent={{-120,-20},{-100,0}})));
  Buildings.Controls.OBC.CDL.Logical.And wseOnl
    "True when operating in WSE-only mode"
    annotation (Placement(transformation(extent={{-90,-60},{-70,-40}})));
  Buildings.Controls.OBC.CDL.Logical.Pre preWseOnl
    "Previous WSE-only mode status"
    annotation (Placement(transformation(extent={{-66,-60},{-46,-40}})));
  Buildings.Controls.OBC.CDL.Logical.And intMod
    "True when both WSE and at least one chiller are running"
    annotation (Placement(transformation(extent={{-70,-120},{-50,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Not notIntMod
    "True when not in integrated operation mode"
    annotation (Placement(transformation(extent={{-46,-150},{-26,-130}})));
  Buildings.Controls.OBC.CDL.Logical.Or clrLat
    "Clear hold latch after timer expires or when leaving integrated mode"
    annotation (Placement(transformation(extent={{0,-144},{14,-130}})));

equation
  connect(uChi, swi.u2)
    annotation (Line(points={{-180,100},{-62,100}}, color={255,0,255}));
  connect(chiMinCycLoa.y, swi.u1)
    annotation (Line(points={{-98,140},{-80,140},{-80,108},{-62,108}}, color={0,0,127}));
  connect(zer.y, swi.u3)
    annotation (Line(points={{-98,80},{-80,80},{-80,92},{-62,92}}, color={0,0,127}));
  connect(minCycLoa.y, div.u2)
    annotation (Line(points={{2,140},{20,140},{20,94},{38,94}}, color={0,0,127}));
  connect(minCycLoa.y, div1.u2)
    annotation (Line(points={{2,140},{20,140},{20,54},{38,54}}, color={0,0,127}));
  connect(totMinCycLoa.y, div.u1)
    annotation (Line(points={{2,100},{10,100},{10,106},{38,106}}, color={0,0,127}));
  connect(div.y, loaCon.u_s)
    annotation (Line(points={{62,100},{78,100}}, color={0,0,127}));
  connect(div1.y, loaCon.u_m)
    annotation (Line(points={{62,60},{90,60},{90,88}}, color={0,0,127}));
  connect(loaCon.y, regFanSpe.u) annotation (Line(points={{102,100},{120,100},{120,
          0},{40,0},{40,-40},{58,-40}}, color={0,0,127}));
  connect(zer1.y, regFanSpe.x1) annotation (Line(points={{22,-20},{30,-20},{30,-32},
          {58,-32}}, color={0,0,127}));
  connect(minTowSpe.y, regFanSpe.f1) annotation (Line(points={{-18,-20},{-10,-20},
          {-10,-36},{58,-36}}, color={0,0,127}));
  connect(maxTowSpe.y, regFanSpe.f2) annotation (Line(points={{22,-60},{30,-60},
          {30,-48},{58,-48}}, color={0,0,127}));
  connect(one.y, regFanSpe.x2) annotation (Line(points={{-18,-60},{-10,-60},{-10,
          -44},{58,-44}}, color={0,0,127}));
  connect(chiOn.y, noChi.u)
    annotation (Line(points={{-98,30},{-90,30},{-90,10},{-126,10},{-126,-10},{-122,-10}}, color={255,0,255}));
  connect(uWse, wseOnl.u1)
    annotation (Line(points={{-180,0},{-130,0},{-130,-50},{-92,-50}}, color={255,0,255}));
  connect(noChi.y, wseOnl.u2)
    annotation (Line(points={{-98,-10},{-94,-10},{-94,-58},{-92,-58}}, color={255,0,255}));
  connect(wseOnl.y, preWseOnl.u)
    annotation (Line(points={{-68,-50},{-68,-50}}, color={255,0,255}));
  connect(uWse, intMod.u1)
    annotation (Line(points={{-180,0},{-80,0},{-80,-110},{-72,-110}}, color={255,0,255}));
  connect(chiOn.y, intMod.u2)
    annotation (Line(points={{-98,30},{-90,30},{-90,-118},{-72,-118}}, color={255,0,255}));
  connect(preWseOnl.y, froWseOnl.u1)
    annotation (Line(points={{-44,-50},{-44,-110},{-42,-110}}, color={255,0,255}));
  connect(intMod.y, froWseOnl.u2)
    annotation (Line(points={{-48,-110},{-45,-110},{-45,-118},{-42,-118}}, color={255,0,255}));
  connect(froWseOnl.y, lat.u)
    annotation (Line(points={{-18,-110},{18,-110}}, color={255,0,255}));
  connect(lat.y, intOpeTim.u)
    annotation (Line(points={{42,-110},{60,-110},{60,-140},{118,-140}}, color={255,0,255}));
  connect(lat.y, fanSpe.u2)
    annotation (Line(points={{42,-110},{60,-110},{60,-68},{118,-68}}, color={255,0,255}));
  connect(regFanSpe.y, fanSpe.u3)
    annotation (Line(points={{82,-40},{100,-40},{100,-76},{118,-76}}, color={0,0,127}));
  connect(maxTowSpe.y, fanSpe.u1)
    annotation (Line(points={{22,-60},{118,-60}}, color={0,0,127}));
  connect(fanSpe.y,ySpeSet)
    annotation (Line(points={{142,-68},{180,-68}}, color={0,0,127}));
  connect(chiMinCycLoa.y, minCycLoa.u)
    annotation (Line(points={{-98,140},{-22,140}}, color={0,0,127}));
  connect(swi.y, totMinCycLoa.u)
    annotation (Line(points={{-38,100},{-22,100}}, color={0,0,127}));
  connect(uChi,chiOn. u)
    annotation (Line(points={{-180,100},{-140,100},{-140,30},{-122,30}},
      color={255,0,255}));
  connect(chiOn.y, and3.u1)
    annotation (Line(points={{-98,30},{-62,30}}, color={255,0,255}));
  connect(intMod.y, notIntMod.u)
    annotation (Line(points={{-48,-110},{-48,-140},{-48,-140}}, color={255,0,255}));
  connect(pre.y, clrLat.u1)
    annotation (Line(points={{2,-140},{2,-137}}, color={255,0,255}));
  connect(notIntMod.y, clrLat.u2)
    annotation (Line(points={{-24,-140},{-10,-140},{-10,-143},{-2,-143}}, color={255,0,255}));
  connect(clrLat.y, lat.clr)
    annotation (Line(points={{16,-137},{16,-116},{18,-116}},
      color={255,0,255}));
  connect(intOpeTim.passed, pre.u)
    annotation (Line(points={{142,-148},{150,-148},{150,-154},{-40,-154},{-40,-140},
          {-22,-140}}, color={255,0,255}));
  connect(and3.y, intOpeMod.u1) annotation (Line(points={{-38,30},{-20,30},{-20,
          20},{-2,20}}, color={255,0,255}));
  connect(uWse, intOpeMod.u2) annotation (Line(points={{-180,0},{-80,0},{-80,12},
          {-2,12}}, color={255,0,255}));
  connect(intOpeMod.y, loaCon.uEna)
    annotation (Line(points={{22,20},{86,20},{86,88}}, color={255,0,255}));
  connect(uChiLoa, div1.u1) annotation (Line(points={{-180,60},{0,60},{0,66},{38,
          66}}, color={0,0,127}));
  connect(lat.y, notSwi.u)
    annotation (Line(points={{42,-110},{78,-110}}, color={255,0,255}));
  connect(notSwi.y, and3.u2) annotation (Line(points={{102,-110},{120,-110},{120,
          -90},{-70,-90},{-70,22},{-62,22}}, color={255,0,255}));
annotation (
  defaultComponentName="wseTowSpeIntOpe",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={
        Rectangle(
        extent={{-100,-100},{100,100}},
        lineColor={0,0,127},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
        Text(
          extent={{-120,146},{100,108}},
          textColor={0,0,255},
          textString="%name"),
        Rectangle(
          extent={{-40,10},{40,-10}},
          lineColor={28,108,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-20,80},{20,80},{0,10},{-20,80}},
          lineColor={28,108,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{0,-10},{-20,-80},{20,-80},{0,-10}},
          lineColor={28,108,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{40,-40},{80,-46}},
          lineColor={200,200,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{40,-56},{80,-68}},
          lineColor={200,200,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{44,-46},{48,-56}},
          lineColor={200,200,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{72,-46},{76,-56}},
          lineColor={200,200,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{40,-80},{76,-94}},
          lineColor={200,200,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{76,-78},{78,-96}},
          lineColor={200,200,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{78,-78},{80,-96}},
          lineColor={200,200,200},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid)}),
  Diagram(coordinateSystem(preserveAspectRatio=false,
          extent={{-160,-160},{160,160}})),
Documentation(info="<html>
<p>
Block that outputs cooling tower fan speed <code>ySpeSet</code> when both waterside 
economizer and chillers are enabled, i.e., integrated operation. This is implemented 
according to ASHRAE Guideline 36-2021, section 5.20.12.2, item c.1.
</p>
<p>
When the waterside economizer is enabled (<code>uWse=true</code>) and chillers
are running (<code>uChi=true</code>):
</p>
<ol>
<li>
Fan speed shall be equal to the waterside economizer tower maximum speed.
</li>
<li>
The waterside economizer tower maximum speed shall be reset by a direct acting PID
loop maintaining the chiller load at 110% of the sum of the minimum cycling load for
the operating chillers. Map the tower maximum speed from the minimum speed
<code>fanSpeMin</code> at 0% loop output to 100% speed at 100% loop output.
Bias the loop to launch from 100% output.
</li>
<li>
When starting integrated operation after previously operating with only the waterside
economizer, hold the tower maximum speed at 100% for 10 minutes (<code>intModTim</code>) 
to give the chiller time to get up to speed and produce at least the minimum cycling 
load, then enable the loop.
</li>
</ol>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Triggered the maximum-speed hold latch <code>lat</code> only upon transition from WSE-only mode to integrated operation and cleared <code>lat</code> when leaving integrated operation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
August 9, 2019, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end IntegratedOperation;
