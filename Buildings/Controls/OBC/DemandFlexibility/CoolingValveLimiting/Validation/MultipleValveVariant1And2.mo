within Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Validation;
model MultipleValveVariant1And2
  "Validation model for the cooling valve limiting controller with multiple air handling units in Variant 1 and Variant 2"
  parameter Integer nAHU(final min=1)=2
    "Number of air handling units";

  Buildings.Controls.OBC.CDL.Reals.Sources.TimeTable TZon(
    final table=[0,297.15,297.15;
                 136000,300.15,297.15;
                 144300,297.15,297.15;
                 172800,297.15,297.15],
    final smoothness=Buildings.Controls.OBC.CDL.Types.Smoothness.ConstantSegments,
    final extrapolation=Buildings.Controls.OBC.CDL.Types.Extrapolation.HoldLastPoint)
    "Zone air temperature, disqualifying air handling unit 1 from 136000 s to 144300 s"
    annotation (Placement(transformation(extent={{-160,110},{-140,130}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant RHum[nAHU](final k={0.5,0.5})
    "Relative humidity of the two zones, below the maximum threshold so this condition never disqualifies the units"
    annotation (Placement(transformation(extent={{-160,70},{-140,90}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant ahuFau[nAHU](final k={false,false})
    "Fault status of the two air handling units, not faulted so this condition never disqualifies the units"
    annotation (Placement(transformation(extent={{-160,30},{-140,50}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.Constant nSel(final k=1)
    "Number of air handling units to select for prioritization"
    annotation (Placement(transformation(extent={{-160,-90},{-140,-70}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable demFleMod(
    final table=[0,1; 50700,2; 65100,3; 72300,1],
    final period=86400)
    "Demand flexibility mode"
    annotation (Placement(transformation(extent={{-160,-10},{-140,10}})));
  Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Qualification qua(
    final nAHU=nAHU,
    final TZonMax={299.15,299.15},
    final RHumMax={0.65,0.65},
    final TZonHys=0.1,
    final RHumHys=0.02)
    "Air handling unit qualification check"
    annotation (Placement(transformation(extent={{-100,70},{-80,90}})));
  Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Controller conVar1(
    final nAHU=nAHU,
    final zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_1,
    final priCri=Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Types.PrioritizationCriteria.FanSize,
    final fanSiz={20,10},
    final setChaWaiTim=900,
    final delCooValLimShe=0.05,
    final delCooValLimReb=0.05,
    final cooValLimDef=fill(1, 2),
    final cooValLimTarShe={0.7,0.8})
    "Controller in Variant 1 (single-step valve position limit change)"
    annotation (Placement(transformation(extent={{40,44},{60,76}})));
  Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Controller conVar2(
    final nAHU=nAHU,
    final zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_2,
    final priCri=Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Types.PrioritizationCriteria.FanSize,
    final fanSiz={20,10},
    final setChaWaiTim=900,
    final delCooValLimShe=0.05,
    final delCooValLimReb=0.05,
    final cooValLimDef=fill(1, 2),
    final cooValLimTarShe={0.7,0.8})
    "Controller in Variant 2 (multiple-step valve position limit change)"
    annotation (Placement(transformation(extent={{40,-76},{60,-44}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay uniDelVar1[nAHU](
    each final samplePeriod=10,
    each final y_start=1)
    "Emulates external valve position limit controllers for Variant 1"
    annotation (Placement(transformation(extent={{80,50},{100,70}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay uniDelVar2[nAHU](
    each final samplePeriod=10,
    each final y_start=1)
    "Emulates external valve position limit controllers for Variant 2"
    annotation (Placement(transformation(extent={{80,-70},{100,-50}})));
equation
  connect(TZon.y, qua.TZon) annotation (Line(points={{-138,120},{-120,120},{-120,
          86},{-102,86}}, color={0,0,127}));
  connect(RHum.y, qua.RHum)
    annotation (Line(points={{-138,80},{-102,80}}, color={0,0,127}));
  connect(ahuFau.y, qua.uAhuFau) annotation (Line(points={{-138,40},{-120,40},{-120,
          74},{-102,74}}, color={255,0,255}));
  connect(qua.yQua, conVar1.uQua)
    annotation (Line(points={{-78,80},{-60,80},{-60,72},{38,72}},
      color={255,0,255}));
  connect(qua.yQua, conVar2.uQua)
    annotation (Line(points={{-78,80},{-60,80},{-60,-48},{38,-48}},
      color={255,0,255}));
  connect(nSel.y, conVar1.nSel)
    annotation (Line(points={{-138,-80},{20,-80},{20,60},{38,60}},
      color={255,127,0}));
  connect(nSel.y, conVar2.nSel)
    annotation (Line(points={{-138,-80},{20,-80},{20,-60},{38,-60}},
      color={255,127,0}));
  connect(demFleMod.y[1], conVar1.demFleMod)
    annotation (Line(points={{-138,0},{-40,0},{-40,48},{38,48}},
      color={255,127,0}));
  connect(demFleMod.y[1], conVar2.demFleMod)
    annotation (Line(points={{-138,0},{-40,0},{-40,-72},{38,-72}},
      color={255,127,0}));
  connect(conVar1.cooValLimCom, uniDelVar1.u)
    annotation (Line(points={{62,60},{78,60}}, color={0,0,127}));
  connect(uniDelVar1.y, conVar1.cooValLimCur)
    annotation (Line(points={{102,60},{120,60},{120,20},{30,20},{30,52},
          {38,52}},
      color={0,0,127}));
  connect(conVar2.cooValLimCom, uniDelVar2.u)
    annotation (Line(points={{62,-60},{78,-60}}, color={0,0,127}));
  connect(uniDelVar2.y, conVar2.cooValLimCur)
    annotation (Line(points={{102,-60},{120,-60},{120,-100},{30,-100},
          {30,-68},{38,-68}},
      color={0,0,127}));

annotation (experiment(StopTime=172800, Interval=60, Tolerance=1e-06),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/DemandFlexibility/CoolingValveLimiting/Validation/MultipleValveVariant1And2.mos"
    "Simulate and plot"),
  Documentation(info="<html>
<p>
This example validates
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Controller\">
CoolingValveLimiting.Controller</a>
for two air handling units under Variant <i>1</i> (<code>conVar1</code>,
single-step valve position limit change) and Variant <i>2</i>
(<code>conVar2</code>, multiple-step valve position limit change of
<i>0.05</i>). The valve position limit change waiting time is <i>900</i> s.
</p>
<p>
The default valve position limit of both air handling units is <i>1</i>.
The load-shed target valve position limit is <i>0.7</i> for air handling
unit <i>1</i> and <i>0.8</i> for air handling unit <i>2</i>. Each day,
the demand flexibility mode is load-shed from <i>50700</i> s to
<i>65100</i> s, load-rebound until <i>72300</i> s, and default
otherwise.
</p>
<p>
The air handling units are prioritized by fan size, with
<code>fanSiz = {20, 10}</code>, and only <code>nSel = 1</code> air handling unit is prioritized. Thus,
air handling unit <i>1</i>, which has the larger fan, is prioritized
whenever it is qualified, and air handling unit <i>2</i> is prioritized
only when air handling unit <i>1</i> is disqualified. The output of the
block
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Qualification\">
CoolingValveLimiting.Subsequences.Qualification</a>
is connected to the input <code>uQua</code>. Air handling unit <i>1</i>
is disqualified from <i>136000</i> s to <i>144300</i> s, because its
zone air temperature <code>TZon[1]</code> rises above the maximum zone
temperature. The relative humidity is constant and below its maximum
threshold, and no air handling unit is faulted, so these two
disqualification conditions never trigger. A <code>UnitDelay</code> for each air handling unit
emulates an external valve position limit controller that passes the
commanded valve position limit back to <code>cooValLimCur</code> after
<i>10</i> s.
</p>
<p>
Expected results for Variant <i>1</i> (<code>uniDelVar1.y</code>):
on day <i>1</i>, air handling unit <i>1</i>, which is qualified and
prioritized, changes to its target <i>0.7</i> at <i>51310</i> s and back
to the default <i>1</i> at <i>65710</i> s. Air handling unit <i>2</i>
stays at the default because it is qualified but not prioritized.
On day <i>2</i>, air handling unit <i>1</i> is disqualified from
<i>136000</i> s to <i>144300</i> s, so air handling unit <i>2</i> is
prioritized instead and changes to its target <i>0.8</i> at
<i>137710</i> s. After air handling unit <i>1</i> is re-qualified at
<i>144300</i> s, it is prioritized again and changes to its target
<i>0.7</i> at <i>144910</i> s, and returns to the default at
<i>152110</i> s. Air handling unit <i>2</i> remains at <i>0.8</i>
because it is no longer prioritized, until the default mode returns it
to <i>1</i> at <i>159310</i> s.
</p>
<p>
Expected results for Variant <i>2</i> (<code>uniDelVar2.y</code>):
on day <i>1</i>, air handling unit <i>1</i> decreases by one step of
<i>0.05</i> at <i>51310</i>, <i>52210</i>, <i>53110</i>, <i>54010</i>,
<i>54910</i>, and <i>55810</i> s, where it reaches its target <i>0.7</i>.
During rebound, it increases by one step at <i>65710</i>, <i>66610</i>,
<i>67510</i>, <i>68410</i>, <i>69310</i>, and <i>70210</i> s, where it
reaches the default <i>1</i>. On day <i>2</i>, air handling unit <i>2</i>
decreases by one step at <i>137710</i>, <i>138610</i>, <i>139510</i>, and
<i>140410</i> s, where it reaches its target <i>0.8</i>. Air handling
unit <i>1</i> decreases by one step at <i>144910</i>, <i>145810</i>,
<i>146710</i>, <i>147610</i>, <i>148510</i>, and <i>149410</i> s, where
it reaches its target <i>0.7</i>, and increases by one step at
<i>152110</i>, <i>153010</i>, <i>153910</i>, <i>154810</i>, <i>155710</i>,
and <i>156610</i> s, where it reaches the default <i>1</i>. Air handling
unit <i>2</i> remains at <i>0.8</i> because it is no longer prioritized
after <i>144300</i> s, until the default mode returns it to <i>1</i> in a
single step at <i>159310</i> s.
</p>
</html>", revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang and Liam Cochrane:<br/>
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
end MultipleValveVariant1And2;
