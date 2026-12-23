within Buildings.Controls.OBC.DemandFlexibility.FanSpeedLimiting.Validation;
model MultipleFanVariant1And2
  "Validation model for the fan speed limiting controller with multiple fans in Variant 1 and Variant 2"
  parameter Integer nAHU(final min=1)=2
    "Number of air handling units";

  Buildings.Controls.OBC.CDL.Reals.Sources.Constant V_flow[nAHU](final k={2,2})
    "Volumetric air flow of the two air handling units, above the minimum threshold so this condition never disqualifies the units"
    annotation (Placement(transformation(extent={{-160,110},{-140,130}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant fanSpe[nAHU](final k={0.5,0.5})
    "Fan speed of the two air handling units, above the minimum threshold so this condition never disqualifies the units"
    annotation (Placement(transformation(extent={{-160,70},{-140,90}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.TimeTable TZon(
    final table=[0,297.15,297.15;
                 136000,300.15,297.15;
                 144300,297.15,297.15;
                 172800,297.15,297.15],
    final smoothness=Buildings.Controls.OBC.CDL.Types.Smoothness.ConstantSegments,
    final extrapolation=Buildings.Controls.OBC.CDL.Types.Extrapolation.HoldLastPoint)
    "Zone air temperature, disqualifying air handling unit 1 from 136000 s to 144300 s"
    annotation (Placement(transformation(extent={{-160,30},{-140,50}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant nSel(final k=1)
    "Number of air handling units to select for prioritization"
    annotation (Placement(transformation(extent={{-160,-90},{-140,-70}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable demFleMod(
    final table=[0,1; 50700,2; 65100,3; 72300,1],
    final period=86400)
    "Demand flexibility mode"
    annotation (Placement(transformation(extent={{-160,-10},{-140,10}})));
  Buildings.Controls.OBC.DemandFlexibility.FanSpeedLimiting.Subsequences.Qualification qua(
    final nAHU=nAHU,
    final fanSpeMin={0.3,0.3},
    final VMin_flow={1,1},
    final TZonMax={299.15,299.15},
    final fanSpeHys=0.01,
    final VHys_flow=0.1,
    final TZonHys=0.1)
    "Fan qualification check"
    annotation (Placement(transformation(extent={{-100,70},{-80,90}})));
  Buildings.Controls.OBC.DemandFlexibility.FanSpeedLimiting.Controller conVar1(
    final nAHU=nAHU,
    final zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_1,
    final priCri=Buildings.Controls.OBC.DemandFlexibility.FanSpeedLimiting.Types.PrioritizationCriteria.FanSize,
    final fanSiz={20,10},
    final setChaWaiTim=900,
    final delFanSpeLimShe=0.05,
    final delFanSpeLimReb=0.05,
    final fanSpeLimDef=fill(1, 2),
    final fanSpeLimTarShe={0.7,0.8})
    "Controller in Variant 1 (single-step fan speed limit change)"
    annotation (Placement(transformation(extent={{40,40},{60,68}})));
  Buildings.Controls.OBC.DemandFlexibility.FanSpeedLimiting.Controller conVar2(
    final nAHU=nAHU,
    final zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_2,
    final priCri=Buildings.Controls.OBC.DemandFlexibility.FanSpeedLimiting.Types.PrioritizationCriteria.FanSize,
    final fanSiz={20,10},
    final setChaWaiTim=900,
    final delFanSpeLimShe=0.05,
    final delFanSpeLimReb=0.05,
    final fanSpeLimDef=fill(1, 2),
    final fanSpeLimTarShe={0.7,0.8})
    "Controller in Variant 2 (multiple-step fan speed limit change)"
    annotation (Placement(transformation(extent={{40,-68},{60,-40}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay uniDelVar1[nAHU](
    each final samplePeriod=10,
    each final y_start=1)
    "Emulates external fan speed limit controllers for Variant 1"
    annotation (Placement(transformation(extent={{90,44},{110,64}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay uniDelVar2[nAHU](
    each final samplePeriod=10,
    each final y_start=1)
    "Emulates external fan speed limit controllers for Variant 2"
    annotation (Placement(transformation(extent={{90,-64},{110,-44}})));
equation
  connect(V_flow.y, qua.V_flow) annotation (Line(points={{-138,120},{-120,120},
          {-120,86},{-102,86}}, color={0,0,127}));
  connect(fanSpe.y, qua.fanSpe)
    annotation (Line(points={{-138,80},{-102,80}}, color={0,0,127}));
  connect(TZon.y, qua.TZon) annotation (Line(points={{-138,40},{-120,40},{-120,
          74},{-102,74}},       color={0,0,127}));
  connect(qua.yQua, conVar1.uQua) annotation (Line(points={{-78,80},{-60,80},{
          -60,64.5},{38,64.5}},
                             color={255,0,255}));
  connect(qua.yQua, conVar2.uQua) annotation (Line(points={{-78,80},{-60,80},{
          -60,-43.5},{38,-43.5}},
                               color={255,0,255}));
  connect(nSel.y, conVar1.nSel) annotation (Line(points={{-138,-80},{0,-80},{0,
          54},{38,54}},    color={255,127,0}));
  connect(nSel.y, conVar2.nSel) annotation (Line(points={{-138,-80},{0,-80},{0,
          -54},{38,-54}},    color={255,127,0}));
  connect(demFleMod.y[1], conVar1.demFleMod) annotation (Line(points={{-138,0},
          {-40,0},{-40,43.5},{38,43.5}}, color={255,127,0}));
  connect(demFleMod.y[1], conVar2.demFleMod) annotation (Line(points={{-138,0},
          {-40,0},{-40,-64.5},{38,-64.5}}, color={255,127,0}));
  connect(conVar1.fanSpeLimCom, uniDelVar1.u)
    annotation (Line(points={{62,54},{88,54}}, color={0,0,127}));
  connect(uniDelVar1.y, conVar1.fanSpeLimCur) annotation (Line(points={{112,54},
          {140,54},{140,20},{20,20},{20,47},{38,47}}, color={0,0,127}));
  connect(conVar2.fanSpeLimCom, uniDelVar2.u)
    annotation (Line(points={{62,-54},{88,-54}}, color={0,0,127}));
  connect(uniDelVar2.y, conVar2.fanSpeLimCur) annotation (Line(points={{112,-54},
          {140,-54},{140,-80},{20,-80},{20,-61},{38,-61}}, color={0,0,127}));

annotation (experiment(StopTime=172800, Interval=60, Tolerance=1e-06),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/DemandFlexibility/FanSpeedLimiting/Validation/MultipleFanVariant1And2.mos"
    "Simulate and plot"),
  Documentation(info="<html>
<p>
This example validates
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.FanSpeedLimiting.Controller\">
FanSpeedLimiting.Controller</a>
for two air handling units under Variant <i>1</i> (<code>conVar1</code>,
single-step fan speed limit change) and Variant <i>2</i>
(<code>conVar2</code>, multiple-step fan speed limit change of
<i>0.05</i>). The fan speed limit change waiting time is <i>900</i> s.
</p>
<p>
The default fan speed limit of both air handling units is <i>1</i>.
The load-shed target fan speed limit is <i>0.7</i> for air handling
unit <i>1</i> and <i>0.8</i> for air handling unit <i>2</i>. Each day,
the demand flexibility mode is load-shed from <i>50700</i> s to
<i>65100</i> s, load-rebound until <i>72300</i> s, and default
otherwise.
</p>
<p>
The fans are prioritized by fan size, with <code>fanSiz = {20, 10}</code>,
and only <code>nSel = 1</code> air handling unit is prioritized at a time.
Only air handling units that are enabled, i.e., that are qualified and
whose fan speed limit has not reached a lower bound or an upper bound, are
considered in the prioritization. Thus, air handling unit <i>1</i>, which
has the larger fan, is prioritized whenever it is enabled, and air handling
unit <i>2</i> is prioritized only when air handling unit <i>1</i> is
disqualified or has reached its bound. The output of the block
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.FanSpeedLimiting.Subsequences.Qualification\">
FanSpeedLimiting.Subsequences.Qualification</a>
is connected to the input <code>uQua</code>. Air handling unit <i>1</i>
is disqualified from <i>136000</i> s to <i>144300</i> s, because its
zone air temperature <code>TZon[1]</code> rises above the maximum zone
temperature. The volumetric air flow and the fan speed are constant and
above their minimum thresholds, so these two disqualification conditions
never trigger. A <code>UnitDelay</code> for each air handling unit
emulates an external fan speed limit controller that passes the
commanded fan speed limit back to <code>fanSpeLimCur</code> after
<i>10</i> s.
</p>
<p>
Expected results for Variant <i>1</i> (<code>uniDelVar1.y</code>):
</p>
<ul>
<li>
On day <i>1</i>, both air handling units are qualified. Air handling unit
<i>1</i> is prioritized first and changes to its target <i>0.7</i> at
<i>51310</i> s. As it has then reached its lower bound, air handling unit
<i>2</i> is prioritized and changes to its target <i>0.8</i> at
<i>52210</i> s. During rebound, air handling unit <i>1</i> returns to the
default <i>1</i> at <i>65710</i> s, followed by air handling unit <i>2</i>
at <i>66610</i> s.
</li>
<li>
On day <i>2</i>, air handling unit <i>1</i> is disqualified from
<i>136000</i> s to <i>144300</i> s, so air handling unit <i>2</i> is
prioritized first and changes to its target <i>0.8</i> at <i>137710</i> s.
After air handling unit <i>1</i> is re-qualified at <i>144300</i> s, it is
prioritized and changes to its target <i>0.7</i> at <i>144910</i> s. During
rebound, air handling unit <i>1</i> returns to the default at
<i>152110</i> s, followed by air handling unit <i>2</i> at
<i>153010</i> s.
</li>
</ul>
<p>
Expected results for Variant <i>2</i> (<code>uniDelVar2.y</code>):
</p>
<ul>
<li>
On day <i>1</i>, air handling unit <i>1</i> decreases by one step of
<i>0.05</i> every <i>900</i> s from <i>51310</i> s to <i>55810</i> s, where
it reaches its target <i>0.7</i>. Air handling unit <i>2</i> is then
prioritized and decreases by one step every <i>900</i> s from
<i>56710</i> s to <i>59410</i> s, where it reaches its target <i>0.8</i>.
During rebound, air handling unit <i>1</i> increases by one step every
<i>900</i> s from <i>65710</i> s to <i>70210</i> s, where it reaches the
default <i>1</i>. Air handling unit <i>2</i> then increases by one step at
<i>71110</i> s and <i>72010</i> s to <i>0.9</i>. The load-rebound mode ends
at <i>72300</i> s, before air handling unit <i>2</i> has completed its
rebound steps, so it changes directly to the default <i>1</i> at
<i>72910</i> s because of the default mode.
</li>
<li>
On day <i>2</i>, air handling unit <i>2</i> is prioritized first because air
handling unit <i>1</i> is disqualified. It decreases by one step every
<i>900</i> s from <i>137710</i> s to <i>140410</i> s, where it reaches its
target <i>0.8</i>. After air handling unit <i>1</i> is re-qualified at
<i>144300</i> s, it decreases by one step every <i>900</i> s from
<i>144910</i> s to <i>149410</i> s, where it reaches its target <i>0.7</i>.
During rebound, air handling unit <i>1</i> increases by one step every
<i>900</i> s from <i>152110</i> s to <i>156610</i> s, where it reaches the
default <i>1</i>. Air handling unit <i>2</i> then increases by one step at
<i>157510</i> s and <i>158410</i> s to <i>0.9</i>, and changes directly to
the default <i>1</i> at <i>159310</i> s, after the default mode starts at
<i>158700</i> s.
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang:<br/>
Updated the expected results for the controller change in which only the enabled
air handling units are considered in the prioritization.
</li>
<li>
December 9, 2026, by Weiping Huang and Liam Cochrane:<br/>
First implementation.
</li>
</ul>
</html>"),
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}},
    grid={2,2}),
    graphics={
      Ellipse(lineColor={75,138,73},
              fillColor={255,255,255},
              fillPattern=FillPattern.Solid,
              extent={{-100,-100},{100,100}}),
      Polygon(lineColor={0,0,255},
              fillColor={75,138,73},
              pattern=LinePattern.None,
              fillPattern=FillPattern.Solid,
              points={{-36,60},{64,0},{-36,-60},{-36,60}})}),
  Diagram(coordinateSystem(preserveAspectRatio=false, grid={2,2},
    extent={{-180,-140},{180,180}})));
end MultipleFanVariant1And2;
