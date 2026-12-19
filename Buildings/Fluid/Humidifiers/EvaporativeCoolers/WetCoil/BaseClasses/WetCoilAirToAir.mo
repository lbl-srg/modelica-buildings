within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses;
block WetCoilAirToAir
  "Calculates the heat transfer in an indirect wet evaporative cooler"

  parameter Real maxEffDry(
    final unit="1")=0.65
    "Maximum efficiency of heat exchanger coil in dry mode";

  parameter Real maxEffWet(
    final unit="1")=0.8
    "Maximum efficiency of heat exchanger coil in wet mode";

  parameter Real effRedCof(
    final unit="1")=0.16
    "Effectiveness reduction coefficient for primary-to-secondary flow ratio";

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput wetMod
    "Whether the system is operating in the wet mode"
    annotation (Placement(transformation(origin={-120,60}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,60}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput VPri_flow(
    final unit="m3/s",
    final quantity = "VolumeFlowRate")
    "Primary air volume flow rate"
    annotation (Placement(transformation(origin={-120,-60}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,-60}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput VSec_flow(
    final unit="m3/s",
    final quantity = "VolumeFlowRate")
    "Secondary air volume flow rate"
    annotation (Placement(transformation(origin={-120,-100}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,-100}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulPriIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Dry bulb temperature of the primary inlet air"
    annotation (Placement(transformation(origin={-120,100}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,100}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulSecIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Dry bulb temperature of the secondary inlet air"
    annotation (Placement(transformation(origin={-120,20}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,20}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TWetBulSecIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Wet bulb temperature of the secondary inlet air"
    annotation (Placement(transformation(origin={-120,-20}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,-20}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulPriOut(
    displayUnit="degC",
    final unit="K",
    final quantity="ThermodynamicTemperature")
    "Dry bulb temperature of the outlet air"
    annotation (Placement(transformation(origin={120,0}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={140,0}, extent={{-20,-20},{20,20}})));

  Real eff(
    unit="1")
    "Actual efficiency of component";

protected
  Real maxEff(
    final unit="1")
    "Internal maximum efficiency selected by the operating mode";

equation
  maxEff = if wetMod then maxEffWet else maxEffDry;
  eff = if VSec_flow == 0 then 0
    else max((maxEff - effRedCof*abs(VPri_flow)/abs(VSec_flow)),0);
  TDryBulPriOut = TDryBulPriIn - eff*(TDryBulSecIn - TWetBulSecIn);

annotation (defaultComponentName="indWetCal",
  Documentation(info="<html>
<p>
Block that calculates the primary-air outlet dry-bulb temperature of an indirect
wet-coil evaporative cooler. The calculations are based on the indirect wet
evaporative cooler model in the EnergyPlus 23.1 Engineering Reference.
</p>
<p>
The Boolean input <code>wetMod</code> specifies whether the system operates in wet mode.
The protected internal quantity <code>maxEff</code> is selected according to
</p>
<p align=\"center\" style=\"font-style:italic;\">
maxEff = if wetMod then maxEffWet else maxEffDry
</p>
<p>
The public parameter <code>maxEffWet</code> has a default value of 0.8 and is used when
<code>wetMod=true</code>. The public parameter <code>maxEffDry</code> has a default value
of 0.65 and is used when <code>wetMod=false</code>. The internal <code>maxEff</code>
is not accessible for modification from outside the block.
</p>
<p>
The effective efficiency of the heat exchanger <code>eff</code> is calculated using 
the formula
</p>
<p align=\"center\" style=\"font-style:italic;\">
eff = if VSec_flow == 0 then 0
      else max((maxEff - effRedCof*abs(VPri_flow)/abs(VSec_flow)), 0)
</p>
<p>
where <code>VPri_flow</code> and <code>VSec_flow</code> are the volume flow 
rates of the primary and secondary fluid media respectively. The effectiveness-reduction
coefficient <code>effRedCof</code> has a default value of 0.16. This coefficient and the
mode-specific maximum efficiencies <code>maxEffWet</code> and <code>maxEffDry</code>
are empirical quantities that should be calibrated for the specific equipment and
applicable operating mode.
</p>
<p>
If <code>VSec_flow=0</code>, the effectiveness is set directly to zero, which avoids
division by zero and represents disabled heat transfer due to the absence of secondary
airflow. Consequently, <code>TDryBulPriOut=TDryBulPriIn</code>. For nonzero secondary
flow, the empirical effectiveness correlation above is used.
</p>
<p>
The outlet primary fluid drybulb temperature <code>TDryBulPriOut</code> is calculated 
using the energy-balance equation
</p>
<p align=\"center\" style=\"font-style:italic;\">
TDryBulPriOut = TDryBulPriIn - eff*(TDryBulSecIn - TWetBulSecIn)
</p>
<p>
where <code>TDryBulPriIn</code> is the inlet primary fluid drybulb temperature, 
<code>TDryBulSecIn</code> is the inlet secondary fluid drybulb temperature and 
<code>TWetBulSecIn</code> is the inlet secondary fluid wetbulb temperature.
</p>
<p>
For unchanged values of the other inputs, the equations have the following trends:
</p>
<ul>
<li>
Increasing primary flow increases <code>VPri_flow/VSec_flow</code>, reduces
<code>eff</code>, and reduces the primary-air temperature drop.
</li>
<li>
Increasing secondary flow reduces <code>VPri_flow/VSec_flow</code>, increases
<code>eff</code>, and increases the primary-air temperature drop.
</li>
<li>
A larger secondary wet-bulb depression
<code>TDryBulSecIn - TWetBulSecIn</code> produces more cooling for the same effectiveness.
</li>
</ul>
<h4>References</h4>
<p>
<a href=\"https://bigladdersoftware.com/epx/docs/23-1/engineering-reference/evaporative-coolers.html\">
EnergyPlus 23.1 Engineering Reference</a>, July 26, 2026.
</p>
</html>", revisions="<html>
<ul>
<li>
December 19, 2026 by Weiping Huang:<br/>
Handled zero secondary airflow by setting the effectiveness to zero, thereby avoiding
division by zero and leaving the primary-air temperature unchanged.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Added separate maximum efficiencies for wet and dry modes and the Boolean input
<code>wetMod</code>. Added default values for these efficiencies and for
<code>effRedCof</code>.
</li>
<li>
December 18, 2026 by Weiping Huang:<br/>
Improved documentation. Renamed the parameter <code>floRat</code> to
<code>effRedCof</code>.
</li>
<li>
September 29, 2023 by Karthikeya Devaprasad:<br/>
First implementation.
</li>
</ul>
</html>"), Icon(coordinateSystem(extent={{-120,-120},{120,120}}),
                graphics={Text(
        extent={{-150,160},{150,120}},
        textString="%name",
        textColor={0,0,255}),
  Rectangle(extent={{-120,120},{120,-120}},
      lineColor={0,0,0},
    fillColor={255,255,255},
    fillPattern=FillPattern.Solid),
  Line(
    points={{-96,94},{-60,90},{-20,70},{20,26}},
    color={0,0,0},
    smooth=Smooth.Bezier),
  Line(
    points={{-100,100},{-100,20}},
    color={0,0,0},
    smooth=Smooth.Bezier),
  Line(
    points={{-100,20},{40,20}},
    color={0,0,0},
    smooth=Smooth.Bezier),
  Polygon(
    points={{-48,4},{-50,-6},{-44,-10},{-36,-6},{-38,4},{-44,16},{-48,4}},
    lineColor={28,108,200},
    fillColor={28,108,200},
    fillPattern=FillPattern.Solid,
    smooth=Smooth.Bezier),
  Rectangle(
    extent={{-58,-10},{-48,-90}},
    fillColor={95,95,95},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None),
  Rectangle(
    extent={{-48,-10},{-38,-90}},
    fillColor={0,127,0},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None,
    lineColor={0,0,0}),
  Rectangle(
    extent={{-38,-10},{-28,-90}},
    fillColor={95,95,95},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None),
  Rectangle(
    extent={{-28,-10},{-18,-90}},
    fillColor={0,127,0},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None,
    lineColor={0,0,0}),
  Rectangle(
    extent={{-18,-10},{-8,-90}},
    fillColor={95,95,95},
    fillPattern=FillPattern.Solid,
    pattern=LinePattern.None),
  Polygon(
    points={{-28,-102},{-30,-112},{-24,-116},{-16,-112},{-18,-102},{-24,-90},
        {-28,-102}},
    lineColor={28,108,200},
    fillColor={28,108,200},
    fillPattern=FillPattern.Solid,
    smooth=Smooth.Bezier),
  Polygon(
    points={{-28,4},{-30,-6},{-24,-10},{-16,-6},{-18,4},{-24,16},{-28,4}},
    lineColor={28,108,200},
    fillColor={28,108,200},
    fillPattern=FillPattern.Solid,
    smooth=Smooth.Bezier),
  Polygon(
    points={{-48,-102},{-50,-112},{-44,-116},{-36,-112},{-38,-102},{-44,-90},
        {-48,-102}},
    lineColor={28,108,200},
    fillColor={28,108,200},
    fillPattern=FillPattern.Solid,
    smooth=Smooth.Bezier),
  Text(extent={{38,10},{118,-10}},
    textColor={0,0,127},
    textString="TDryBulPriOut")}),
    Diagram(coordinateSystem(extent={{-100,-120},{100,120}})));
end WetCoilAirToAir;
