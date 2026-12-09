within Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Subsequences.Validation;
model Qualification
  "Validation model for the chiller qualification check"
  parameter Integer nChi(final min=1)=2
    "Number of chillers";

  Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Subsequences.Qualification
    qua(
    final nChi=nChi,
    final uCooCoiMax={0.95,0.95},
    final fanSpeMax={0.95,0.95},
    final dTSupMax={1,1},
    final TZonMax={297.15,297.15},
    final TChiWatSupMax={285.15,285.15},
    final uCooCoiHys=0.01,
    final fanSpeHys=0.01,
    final dTSupHys=0.1,
    final TZonHys=0.1,
    final TChiWatSupHys=0.1)
    "Chiller qualification check"
    annotation (Placement(transformation(extent={{40,-20},{80,20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Pulse uCooCoi[nChi](
    each final amplitude=0.1,
    each final width=0.5,
    each final period=86400,
    final shift={0,43200},
    each final offset=0.9)
    "Cooling coil control signal"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Pulse fanSpe[nChi](
    each final amplitude=0.1,
    each final width=0.5,
    each final period=43200,
    each final offset=0.9)
    "Fan speed"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Pulse dTSup[nChi](
    each final amplitude=2,
    each final width=0.5,
    each final period=21600,
    each final offset=0)
    "Supply air temperature minus its setpoint"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Pulse TZon[nChi](
    each final amplitude=1,
    each final width=0.5,
    each final period=86400,
    final shift={21600,64800},
    each final offset=296.65)
    "Zone air temperature of the zone served by the air handling unit of the chiller"
    annotation (Placement(transformation(extent={{-60,70},{-40,90}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Pulse TChiWatSup[nChi](
    each final amplitude=1,
    each final width=0.25,
    each final period=86400,
    final shift={43200,0},
    each final offset=284.65)
    "Chiller supply water temperature"
    annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));

equation
  connect(uCooCoi.y, qua.uCooCoi)
    annotation (Line(points={{-38,40},{0,40},{0,8},{36,8}},
      color={0,0,127}));
  connect(fanSpe.y, qua.fanSpe)
    annotation (Line(points={{-38,0},{36,0}}, color={0,0,127}));
  connect(dTSup.y, qua.dTSup)
    annotation (Line(points={{-38,-40},{0,-40},{0,-8},{36,-8}},
      color={0,0,127}));
  connect(TZon.y, qua.TZon)
    annotation (Line(points={{-38,80},{20,80},{20,16},{36,16}},
      color={0,0,127}));
  connect(TChiWatSup.y, qua.TChiWatSup)
    annotation (Line(points={{-38,-80},{20,-80},{20,-16},{36,-16}},
      color={0,0,127}));

annotation (experiment(StopTime=86400, Interval=1, Tolerance=1e-06),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/DemandFlexibility/ChillerSetpointReset/Subsequences/Validation/Qualification.mos"
    "Simulate and plot"),
  Documentation(info="<html>
<p>
This example validates the block
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Subsequences.Qualification\">
ChillerSetpointReset.Subsequences.Qualification</a>
for two chillers.
</p>
<p>
The cooling coil signals of the two chillers are high during
different halves of the day, while the fan speed and supply air
temperature deviation pulse with periods of 12 h and 6 h. The
zone air temperature pulses around its maximum threshold of
<i>297.15</i> K (<i>24</i>&deg;C) with a period of 24 h, and the
chiller supply water temperature pulses around its maximum
threshold of <i>285.15</i> K (<i>12</i>&deg;C) with a period
of 24 h.
</p>
<p>
A chiller is disqualified, i.e., <code>qua.yQua[i] = false</code>,
if it is at its cooling limit, or if its zone air temperature or
its supply water temperature is above its maximum threshold.
Specifically:
</p>
<ul>
<li>
Chiller 1 is at its cooling limit from 0 h to 3 h, its zone air
temperature exceeds the threshold from 6 h to 18 h, and its
supply water temperature exceeds the threshold from 12 h to
18 h. Hence, <code>qua.yQua[1] = false</code> from 0 h to 3 h
and from 6 h to 18 h, and <code>qua.yQua[1] = true</code>
otherwise.
</li>
<li>
Chiller 2 is at its cooling limit from 12 h to 15 h, its zone
air temperature exceeds the threshold from 18 h to 24 h and
from 0 h to 6 h, and its supply water temperature exceeds the
threshold from 0 h to 6 h. Hence,
<code>qua.yQua[2] = false</code> from 0 h to 6 h, from 12 h to
15 h, and from 18 h to 24 h, and <code>qua.yQua[2] = true</code>
otherwise.
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Weiping Huang and Liam Cochrane:<br/>
Added inputs and test signals for the zone air temperature and
the chiller supply water temperature disqualification conditions.
</li>
<li>
October 21, 2026, by Weiping Huang and Liam Cochrane:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),
        graphics={
        Ellipse(lineColor = {75,138,73},
                fillColor={255,255,255},
                fillPattern = FillPattern.Solid,
                extent = {{-100,-100},{100,100}}),
        Polygon(lineColor = {0,0,255},
                fillColor = {75,138,73},
                pattern = LinePattern.None,
                fillPattern = FillPattern.Solid,
                points = {{-36,60},{64,0},{-36,-60},{-36,60}})}),
    Diagram(coordinateSystem(preserveAspectRatio=false,
      extent={{-100,-100},{100,100}})));
end Qualification;
