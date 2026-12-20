within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoil.BaseClasses;
block WetCoilAirToAirCalculation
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

  parameter Real phiSecOut(
    final unit="1",
    min=0,
    max=1)=1
    "Relative humidity of the secondary outlet air in wet mode";

  parameter Modelica.Units.SI.Temperature TWatSpray=293.15
    "Temperature of the liquid water sprayed onto the coil";

  parameter Modelica.Units.SI.MassFraction XPriIn=0.01
    "Primary inlet water mass fraction per kilogram of total moist air";

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput wetMod
    "Whether the system is operating in the wet mode"
    annotation (Placement(transformation(origin={-140,60}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,60}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput VPri_flow(
    final unit="m3/s",
    final quantity = "VolumeFlowRate")
    "Primary air volume flow rate"
    annotation (Placement(transformation(origin={-140,-60}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,-60}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput VSec_flow(
    final unit="m3/s",
    final quantity = "VolumeFlowRate")
    "Secondary air volume flow rate"
    annotation (Placement(transformation(origin={-140,-100}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,-100}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulPriIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Dry bulb temperature of the primary inlet air"
    annotation (Placement(transformation(origin={-140,100}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,100}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulSecIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Dry bulb temperature of the secondary inlet air"
    annotation (Placement(transformation(origin={-140,20}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,20}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TWetBulSecIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Wet bulb temperature of the secondary inlet air"
    annotation (Placement(transformation(origin={-140,-20}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-140,-20}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulPriOut(
    displayUnit="degC",
    final unit="K",
    final quantity="ThermodynamicTemperature")
    "Dry bulb temperature of the outlet air"
    annotation (Placement(transformation(origin={140,0}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={140,0}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealOutput TDryBulSecOut(
    displayUnit="degC",
    final unit="K",
    final quantity="ThermodynamicTemperature",
    start=293.15,
    nominal=300)
    "Dry bulb temperature of the secondary outlet air"
    annotation (Placement(transformation(origin={140,60}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={140,60}, extent={{-20,-20},{20,20}})));

  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mEvaWat_flow(
    final unit="kg/s",
    final quantity="MassFlowRate")
    "Liquid-water mass flow rate evaporated into the secondary air"
    annotation (Placement(transformation(origin={140,-60}, extent={{-20,-20},{20,20}}),
      iconTransformation(origin={140,-60}, extent={{-20,-20},{20,20}})));

  Real eff(
    unit="1")
    "Actual efficiency of component";

protected
  Real maxEff(
    final unit="1")
    "Internal maximum efficiency selected by the operating mode";

  constant Modelica.Units.SI.Density rhoAir=Buildings.Media.Air.dStp
    "Assumed air density used to convert volume flow to mass flow";
  constant Modelica.Units.SI.AbsolutePressure pAir=101325
    "Assumed absolute pressure for secondary psychrometric relations";
  Modelica.Units.SI.MassFlowRate mPri_flow
    "Primary inlet total moist-air mass flow rate calculated from volume flow";
  Modelica.Units.SI.MassFlowRate mSec_flow
    "Secondary inlet total moist-air mass flow rate calculated from volume flow";
  Modelica.Units.SI.MassFlowRate mSecOut_flow
    "Secondary outlet total moist-air mass flow rate";
  Modelica.Units.SI.MassFraction XSecIn
    "Secondary inlet water mass fraction calculated from its dry- and wet-bulb temperatures";
  Modelica.Units.SI.MassFraction XSecOut(
    start=0.01,
    nominal=0.01)
    "Secondary outlet water mass fraction per kilogram of total moist air";
  Modelica.Units.SI.HeatFlowRate QPri_flow
    "Heat released by the primary air and transferred to the secondary side";
  Modelica.Units.SI.SpecificEnthalpy hSecIn
    "Secondary inlet moist-air specific enthalpy";
  Modelica.Units.SI.SpecificEnthalpy hSecOut
    "Secondary outlet moist-air specific enthalpy";
  Modelica.Units.SI.SpecificEnthalpy hWatSpray
    "Liquid spray-water specific enthalpy on the psychrometric reference basis";
  Buildings.Utilities.Psychrometrics.Xw_TDryBulTWetBul xSecIn(
    redeclare package Medium=Buildings.Media.Air)
    "Secondary inlet water mass fraction";

equation
  maxEff = if wetMod then maxEffWet else maxEffDry;
  eff = if abs(VSec_flow) <= 0.001 then 0
    else max((maxEff - effRedCof*abs(VPri_flow)/abs(VSec_flow)),0);
  TDryBulPriOut = TDryBulPriIn - eff*(TDryBulSecIn - TWetBulSecIn);

  mPri_flow = rhoAir*abs(VPri_flow);
  mSec_flow = rhoAir*abs(VSec_flow);
  XSecIn = xSecIn.X_w;
  TDryBulSecIn = xSecIn.TDryBul;
  TWetBulSecIn = xSecIn.TWetBul;
  pAir = xSecIn.p;

  QPri_flow = mPri_flow
    *((1 - XPriIn)*Buildings.Utilities.Psychrometrics.Constants.cpAir
    + XPriIn*Buildings.Utilities.Psychrometrics.Constants.cpSte)
    *(TDryBulPriIn - TDryBulPriOut);

  // Moist-air enthalpies use the total-air basis of Buildings.Media.Air.

  hSecIn = (TDryBulSecIn - Buildings.Utilities.Psychrometrics.Constants.T_ref)
    *((1 - XSecIn)*Buildings.Utilities.Psychrometrics.Constants.cpAir
    + XSecIn*Buildings.Utilities.Psychrometrics.Constants.cpSte)
    + XSecIn*Buildings.Utilities.Psychrometrics.Constants.h_fg;
  hSecOut = (TDryBulSecOut - Buildings.Utilities.Psychrometrics.Constants.T_ref)
    *((1 - XSecOut)*Buildings.Utilities.Psychrometrics.Constants.cpAir
    + XSecOut*Buildings.Utilities.Psychrometrics.Constants.cpSte)
    + XSecOut*Buildings.Utilities.Psychrometrics.Constants.h_fg;
  hWatSpray = Buildings.Utilities.Psychrometrics.Constants.cpWatLiq
    *(TWatSpray - Buildings.Utilities.Psychrometrics.Constants.T_ref);

  XSecOut = if not wetMod or abs(VSec_flow) <= 0.001 then XSecIn
    else Buildings.Utilities.Psychrometrics.Functions.X_pSatpphi(
      pSat=Buildings.Utilities.Psychrometrics.Functions.saturationPressure(TDryBulSecOut),
      p=pAir,
      phi=phiSecOut);
  mEvaWat_flow = if not wetMod or abs(VSec_flow) <= 0.001 then 0
    else mSec_flow*(XSecOut - XSecIn)/(1 - XSecOut);
  mSecOut_flow = mSec_flow + mEvaWat_flow;

  if abs(VSec_flow) <= 0.001 then
    TDryBulSecOut = TDryBulSecIn;
  else
    mSecOut_flow*hSecOut = mSec_flow*hSecIn + QPri_flow + mEvaWat_flow*hWatSpray;
  end if;

  assert(noEvent(mEvaWat_flow >= -1e-12),
    "Negative evaporation was calculated in " + getInstanceName()
    + ". Check the inlet conditions, phiSecOut and heat-transfer assumptions.",
    AssertionLevel.warning);

annotation (defaultComponentName="wetCoiAirToAirCal",
  Documentation(info="<html>
<p>
Block that calculates the primary- and secondary-air outlet dry-bulb temperatures
and the liquid-water mass flow rate evaporated into the secondary air of an indirect
wet-coil evaporative cooler. The primary-air calculation is based on the indirect wet
evaporative cooler model in the EnergyPlus 23.1 Engineering Reference. The secondary
and evaporation calculations use the additional balances documented below.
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
eff = if abs(VSec_flow) <= 0.001 then 0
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
If <code>abs(VSec_flow) &lt;= 0.001 m3/s</code>, the effectiveness is set directly to
zero, which avoids division by zero and represents disabled heat transfer due to negligible
secondary airflow. Consequently, <code>TDryBulPriOut=TDryBulPriIn</code>. For larger
secondary flows, the empirical effectiveness correlation above is used.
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
<h4>Total-air basis and primary-side heat transfer</h4>
<p>
All water mass fractions <code>X</code> are per kilogram of total moist air, and all
moist-air enthalpies are per kilogram of total moist air on the
<a href=\"modelica://Buildings.Media.Air\">Buildings.Media.Air</a> reference basis.
For water mass fraction <code>X</code>, the enthalpy is
</p>
<p align=\"center\" style=\"font-style:italic;\">
h = (T - T_ref)*((1 - X)*cpAir + X*cpSte) + X*h_fg
</p>
<p>
The primary-air humidity does not change. The heat transferred to the secondary side
is calculated directly from the primary moist-air heat capacity and temperature drop:
</p>
<p align=\"center\" style=\"font-style:italic;\">
QPri_flow = rhoAir*abs(VPri_flow)
  *((1 - XPriIn)*cpAir + XPriIn*cpSte)*(TDryBulPriIn - TDryBulPriOut)
</p>
<p>
The public parameter <code>XPriIn</code> specifies the primary inlet water mass
fraction used to calculate its moist-air heat capacity. It defaults to 0.01 and is
constant during a simulation.
</p>
<h4>Derived secondary quantities and flow assumptions</h4>
<p>
Both mass flow rates are calculated internally from the absolute volume flow rates using
<code>m = rhoAir*abs(V)</code>, where <code>rhoAir=1.2 kg/m3</code> is
<code>Buildings.Media.Air.dStp</code>. No mass-flow inputs are required. The secondary
inlet water mass fraction <code>XSecIn</code> is calculated from
<code>TDryBulSecIn</code> and <code>TWetBulSecIn</code> using
<a href=\"modelica://Buildings.Utilities.Psychrometrics.Xw_TDryBulTWetBul\">
Buildings.Utilities.Psychrometrics.Xw_TDryBulTWetBul</a> at the fixed absolute pressure
<code>pAir=101325 Pa</code>. That pressure is also used for the secondary outlet
humidity calculation.
</p>
<h4>Dry operation</h4>
<p>
When <code>wetMod=false</code>, <code>mEvaWat_flow=0</code> and
<code>XSecOut=XSecIn</code>. The total secondary mass flow is unchanged, and the
energy balance determines the secondary outlet temperature.
</p>
<h4>Wet operation and water evaporation</h4>
<p>
When <code>wetMod=true</code>, the parameter <code>phiSecOut</code> specifies the
secondary outlet relative humidity. Its default value is 1 (100%), but it can be set
below 1 when the outlet is not saturated. The secondary outlet water mass fraction is
calculated using
<a href=\"modelica://Buildings.Utilities.Psychrometrics.Functions.X_pSatpphi\">
Buildings.Utilities.Psychrometrics.Functions.X_pSatpphi</a> from
<code>TDryBulSecOut</code>, <code>pAir</code>, and <code>phiSecOut</code>.
</p>
<p>
The outlet total moist-air flow and evaporated liquid-water flow are
</p>
<p align=\"center\" style=\"font-style:italic;\">
mSecOut_flow = mSec_flow + mEvaWat_flow<br/>
mEvaWat_flow = mSec_flow*(XSecOut - XSecIn)/(1 - XSecOut)
</p>
<p>
The last equation conserves dry air and is required because the inlet mass flow is
specified per kilogram of total moist air, not per kilogram of dry air. The coupled
secondary energy balance is
</p>
<p align=\"center\" style=\"font-style:italic;\">
mSecOut_flow*hSecOut = mSec_flow*hSecIn + QPri_flow + mEvaWat_flow*hWatSpray
</p>
<p>
where
</p>
<p align=\"center\" style=\"font-style:italic;\">
hWatSpray = cpWatLiq*(TWatSpray - T_ref)
</p>
<p>
The parameter <code>TWatSpray</code> is the liquid spray-water temperature and defaults
to 293.15 K (20 degC). This makes the spray-water enthalpy contribution explicit while
avoiding a total spray-water-flow calculation. Unevaporated spray water is assumed to
make no net enthalpy contribution to the control volume. Coil and water-film heat storage,
fan and pump heat, casing heat loss, drift, blowdown, and makeup-water consumption are
not modeled.
</p>
<p>
The wet outlet humidity relation and the energy balance are solved simultaneously for
<code>TDryBulSecOut</code> and <code>XSecOut</code>. A negative evaporation result
indicates incompatible input conditions or modeling assumptions; it is not clipped to
zero because doing so would violate the mass and energy balances.
</p>
<h4>Secondary zero-flow policy and result scope</h4>
<p>
If <code>abs(VSec_flow) &lt;= 0.001 m3/s</code>, the effectiveness and
evaporated-water flow are zero, <code>TDryBulSecOut=TDryBulSecIn</code>, and the
primary outlet temperature equals its inlet. The nonlinear wet-mode relation and the
division by secondary volume flow are bypassed in this branch.
</p>
<p>
The outputs are calculations only. They do not calculate the total spray-water flow,
makeup-water consumption, or change a downstream secondary fluid state. Any component
that enforces these conditions on its secondary stream must do so separately.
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
Changed <code>XPriIn</code> from an input to a parameter with a default value of 0.01
and renamed the output <code>mWatEva_flow</code> to <code>mEvaWat_flow</code>.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Simplified the input interface. The mass flow rates are now derived from volume flow,
secondary inlet humidity is derived from dry- and wet-bulb temperatures, and secondary
psychrometric relations use fixed atmospheric pressure. Replaced the exact secondary
zero-flow test with the threshold <code>abs(VSec_flow) &lt;= 0.001 m3/s</code>.
</li>
<li>
December 19, 2026 by Weiping Huang:<br/>
Added secondary outlet dry-bulb temperature and evaporated-water-flow calculations.
Added the configurable wet outlet relative humidity and spray-water temperature and
documented the coupled secondary energy and water balances.
</li>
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
    textString="TDryBulPriOut"),
  Text(extent={{38,70},{118,50}},
    textColor={0,0,127},
    textString="TDryBulSecOut"),
  Text(extent={{48,-50},{118,-70}},
    textColor={0,0,127},
    textString="mEvaWat_flow")}),
    Diagram(coordinateSystem(extent={{-120,-120},{120,120}})));
end WetCoilAirToAirCalculation;
