within Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Subsequences;
block Qualification "Chiller plant qualification check"

  parameter Integer nChi(final min=1)
    "Number of chillers";
  parameter Real uCooCoiMax[nChi](
    each final unit="1",
    each final min=0,
    each final max=1)
    "Cooling coil control signal threshold, set slightly below full signal (e.g., 0.95) so a fully open coil is detected";
  parameter Real fanSpeMax[nChi](
    each final unit="1",
    each final min=0,
    each final max=1)
    "Fan speed threshold, set slightly below maximum speed (e.g., 0.95) so a fan at full speed is detected";
  parameter Real dTSupMax[nChi](
    each final unit="K",
    each final quantity="TemperatureDifference")
    "Threshold for the supply air temperature deviation above its setpoint";
  parameter Real uCooCoiHys(
    final unit="1",
    final min=0)
    "Cooling coil control signal hysteresis";
  parameter Real fanSpeHys(
    final unit="1",
    final min=0)
    "Fan speed hysteresis";
  parameter Real dTSupHys(
    final unit="K",
    final quantity="TemperatureDifference",
    final min=0)
    "Supply air temperature deviation hysteresis";
  parameter Real TZonMax[nChi](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "Maximum zone air temperature threshold for the zone served by the air handling unit of the chiller";
  parameter Real TChiWatSupMax[nChi](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "Maximum chiller supply water temperature threshold";
  parameter Real TZonHys(
    final unit="K",
    final displayUnit="degC",
    final quantity="ThermodynamicTemperature",
    final min=0)
    "Zone air temperature hysteresis";
  parameter Real TChiWatSupHys(
    final unit="K",
    final displayUnit="degC",
    final quantity="ThermodynamicTemperature",
    final min=0)
    "Chiller supply water temperature hysteresis";

  Buildings.Controls.OBC.CDL.Interfaces.RealInput uCooCoi[nChi](
    each final unit="1")
    "Cooling coil control signal, one per chiller"
    annotation (Placement(transformation(extent={{-180,20},{-140,60}}),
        iconTransformation(extent={{-140,20},{-100,60}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput fanSpe[nChi](
    each final unit="1")
    "Supply fan speed, one per chiller"
    annotation (Placement(transformation(extent={{-180,-20},{-140,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput dTSup[nChi](
    each final unit="K",
    each final quantity="TemperatureDifference")
    "Supply air temperature minus its setpoint, one per chiller, positive when supply air is warmer than setpoint"
    annotation (Placement(transformation(extent={{-180,-60},{-140,-20}}),
        iconTransformation(extent={{-140,-60},{-100,-20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TZon[nChi](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "Zone air temperature of the zone served by the air handling unit of the chiller"
    annotation (Placement(transformation(extent={{-180,60},{-140,100}}),
        iconTransformation(extent={{-140,60},{-100,100}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TChiWatSup[nChi](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "Chiller supply water temperature"
    annotation (Placement(transformation(extent={{-180,-100},{-140,-60}}),
        iconTransformation(extent={{-140,-100},{-100,-60}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yQua[nChi]
    "True if the chiller is qualified for chilled water setpoint reset"
    annotation (Placement(transformation(extent={{140,-20},{180,20}}),
        iconTransformation(extent={{100,-20},{140,20}})));

protected
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greUCooCoiMax[nChi](
    final t=uCooCoiMax,
    final h=fill(uCooCoiHys, nChi))
    "Check if the cooling coil signal is greater than its threshold"
    annotation (Placement(transformation(extent={{-120,30},{-100,50}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greFanSpeMax[nChi](
    final t=fanSpeMax,
    final h=fill(fanSpeHys, nChi))
    "Check if the fan speed is greater than its threshold"
    annotation (Placement(transformation(extent={{-120,-10},{-100,10}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greDTSupMax[nChi](
    final t=dTSupMax,
    final h=fill(dTSupHys, nChi))
    "Check if the supply air temperature deviation is greater than its threshold"
    annotation (Placement(transformation(extent={{-120,-50},{-100,-30}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greTZonMax[nChi](
    final t=TZonMax,
    final h=fill(TZonHys, nChi))
    "Check if the zone air temperature is greater than its maximum threshold"
    annotation (Placement(transformation(extent={{-120,70},{-100,90}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greTChiWatSupMax[nChi](
    final t=TChiWatSupMax,
    final h=fill(TChiWatSupHys, nChi))
    "Check if the chiller supply water temperature is greater than its maximum threshold"
    annotation (Placement(transformation(extent={{-120,-90},{-100,-70}})));
  Buildings.Controls.OBC.CDL.Logical.And andCooCoiFanSpe[nChi]
    "Check if both conditions for the cooling coil signal and the fan speed are met"
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  Buildings.Controls.OBC.CDL.Logical.And andAll[nChi]
    "Check if all 3 conditions are met, meaning the cooling load served by the chiller is at its limit"
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  Buildings.Controls.OBC.CDL.Logical.Or orCooLimZonTem[nChi]
    "Check if the chiller is disqualified by its cooling load limit or by the zone temperature"
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  Buildings.Controls.OBC.CDL.Logical.Or orDisQua[nChi]
    "Check if the chiller is disqualified by its cooling load limit, the zone temperature, or the supply water temperature"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Buildings.Controls.OBC.CDL.Logical.Not notDisQua[nChi]
    "Qualify the chiller if it is not disqualified"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  connect(uCooCoi, greUCooCoiMax.u)
    annotation (Line(points={{-160,40},{-122,40}},color={0,0,127}));
  connect(fanSpe, greFanSpeMax.u)
    annotation (Line(points={{-160,0},{-122,0}},color={0,0,127}));
  connect(dTSup, greDTSupMax.u)
    annotation (Line(points={{-160,-40},{-122,-40}},color={0,0,127}));
  connect(TZon, greTZonMax.u)
    annotation (Line(points={{-160,80},{-122,80}},  color={0,0,127}));
  connect(TChiWatSup, greTChiWatSupMax.u)
    annotation (Line(points={{-160,-80},{-122,-80}},  color={0,0,127}));
  connect(greUCooCoiMax.y, andCooCoiFanSpe.u1)
    annotation (Line(points={{-98,40},{-90,40},{-90,30},{-82,30}}, color={255,0,255}));
  connect(greFanSpeMax.y, andCooCoiFanSpe.u2)
    annotation (Line(points={{-98,0},{-90,0},{-90,22},{-82,22}}, color={255,0,255}));
  connect(andCooCoiFanSpe.y, andAll.u1)
    annotation (Line(points={{-58,30},{-50,30},{-50,0},{-42,0}},color={255,0,255}));
  connect(greDTSupMax.y, andAll.u2)
    annotation (Line(points={{-98,-40},{-50,-40},{-50,-8},{-42,-8}},color={255,0,255}));
  connect(andAll.y, orCooLimZonTem.u1)
    annotation (Line(points={{-18,0},{18,0}},color={255,0,255}));
  connect(greTZonMax.y, orCooLimZonTem.u2)
    annotation (Line(points={{-98,80},{0,80},{0,-8},{18,-8}},
                                                          color={255,0,255}));
  connect(orCooLimZonTem.y, orDisQua.u1)
    annotation (Line(points={{42,0},{58,0}}, color={255,0,255}));
  connect(greTChiWatSupMax.y, orDisQua.u2)
    annotation (Line(points={{-98,-80},{50,-80},{50,-8},{58,-8}},
                                                            color={255,0,255}));
  connect(orDisQua.y, notDisQua.u)
    annotation (Line(points={{82,0},{98,0}}, color={255,0,255}));
  connect(notDisQua.y, yQua)
    annotation (Line(points={{122,0},{160,0}}, color={255,0,255}));

  annotation (defaultComponentName="qua",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}},
      grid={2,2}), graphics={Rectangle(
      extent={{-100,100},{100,-100}},
      lineColor={0,0,0},
      fillColor={255,255,255},
      fillPattern=FillPattern.Solid), Text(
      extent={{-100,140},{100,100}},
      textColor={0,0,255},
      textString="%name")}),
    Diagram(coordinateSystem(preserveAspectRatio=false, grid={2,2},
        extent={{-140,-100},{140,100}})),
    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Weiping Huang and Liam Cochrane:<br/>
Added the zone air temperature and the chiller supply water temperature
disqualification conditions.
</li>
<li>
October 22, 2026, by Weiping Huang and Liam Cochrane:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
Chiller load check for the chilled water temperature setpoint
reset demand flexibility strategy.
</p>
<p>
The check is performed separately for each of the
<code>nChi</code> chillers. Chiller <code>i</code> is
disqualified, i.e., <code>yQua[i] = false</code>, if any of
the following three groups of conditions is true.
</p>
<p>
First, the cooling load served by chiller <code>i</code> is
considered to be at its limit if all of the following
conditions are true:
</p>
<ul>
<li>
the cooling coil control signal <code>uCooCoi[i]</code> is
greater than <code>uCooCoiMax[i]</code>,
</li>
<li>
the supply air temperature deviation <code>dTSup[i]</code>
(supply air temperature minus its setpoint) is greater than
<code>dTSupMax[i]</code>, and
</li>
<li>
the fan speed <code>fanSpe[i]</code> is greater than
<code>fanSpeMax[i]</code>.
</li>
</ul>
<p>
Second, chiller <code>i</code> is disqualified if the zone air
temperature <code>TZon[i]</code> of the one zone that is
served by the air handling unit of chiller <code>i</code> is
greater than the maximum zone air temperature threshold
<code>TZonMax[i]</code>.
</p>
<p>
Third, chiller <code>i</code> is disqualified if the chiller
supply water temperature <code>TChiWatSup[i]</code> is greater
than the maximum chiller supply water temperature threshold
<code>TChiWatSupMax[i]</code>.
</p>
<p>
If none of the three groups of conditions is true, chiller
<code>i</code> is qualified and <code>yQua[i] = true</code>.
</p>
<p>
Each comparison uses a hysteresis to avoid rapid switching of
the output. The hysteresis widths <code>uCooCoiHys</code>,
<code>fanSpeHys</code>, <code>dTSupHys</code>,
<code>TZonHys</code>, and <code>TChiWatSupHys</code> are the
same for all chillers.
</p>
<p>
The sequence specifies the fan speed condition as greater than
or equal to the maximum. Because the comparison is strictly
greater than, the thresholds <code>fanSpeMax</code> and
<code>uCooCoiMax</code> should be set slightly below full output
so that a fan or coil operating at 100% is detected.
</p>
</html>"));
end Qualification;
