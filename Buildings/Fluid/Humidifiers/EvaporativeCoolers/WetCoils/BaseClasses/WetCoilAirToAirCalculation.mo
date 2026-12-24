within Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses;
block WetCoilAirToAirCalculation
  "Calculates the heat transfer in an indirect wet evaporative cooler"

  parameter Real maxEffWet(
    final unit="1")=0.8
    "Maximum efficiency of heat exchanger coil in wet mode";

  parameter Real effRedCof(
    final unit="1")=0.16
    "Effectiveness reduction coefficient for primary-to-secondary flow ratio in wet mode";

  parameter Buildings.Fluid.Types.HeatExchangerConfiguration configuration
    "Heat exchanger configuration in dry mode"
    annotation(Evaluate=true, Dialog(group="Dry coil"));
  parameter Boolean use_Q_flow_nominal=true
    "Set to true to specify Q_flow_nominal and temperatures, or to false to specify effectiveness"
    annotation(Evaluate=true, Dialog(group="Dry coil"));
  parameter Modelica.Units.SI.VolumeFlowRate VPri_flow_nominal(min=0)
    "Nominal primary air volume flow rate for the dry coil"
    annotation(Dialog(group="Dry coil"));
  parameter Modelica.Units.SI.VolumeFlowRate VSec_flow_nominal(min=0)
    "Nominal secondary air volume flow rate for the dry coil"
    annotation(Dialog(group="Dry coil"));
  parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal(fixed=use_Q_flow_nominal)
    "Nominal dry-coil heat flow rate (positive from primary to secondary air)"
    annotation(Dialog(group="Dry coil", enable=use_Q_flow_nominal));
  parameter Modelica.Units.SI.Temperature T_a1_nominal(fixed=use_Q_flow_nominal)
    "Nominal primary inlet air temperature for the dry coil"
    annotation(Dialog(group="Dry coil", enable=use_Q_flow_nominal));
  parameter Modelica.Units.SI.Temperature T_a2_nominal(fixed=use_Q_flow_nominal)
    "Nominal secondary inlet air temperature for the dry coil"
    annotation(Dialog(group="Dry coil", enable=use_Q_flow_nominal));
  parameter Real eps_nominal(fixed=not use_Q_flow_nominal)
    "Nominal dry heat exchanger effectiveness"
    annotation(Dialog(group="Dry coil", enable=not use_Q_flow_nominal));
  parameter Real nPri(min=1e-6, max=1, unit="1")=0.8
    "Primary air exponent for dry-coil convective conductance"
    annotation(Dialog(tab="Heat transfer", group="Dry coil"));
  parameter Real nSec(min=1e-6, max=1, unit="1")=0.8
    "Secondary air exponent for dry-coil convective conductance"
    annotation(Dialog(tab="Heat transfer", group="Dry coil"));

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

  Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation
    dryCoiAirToAirCal(
      final configuration=configuration,
      final use_Q_flow_nominal=use_Q_flow_nominal,
      final VPri_flow_nominal=VPri_flow_nominal,
      final VSec_flow_nominal=VSec_flow_nominal,
      final Q_flow_nominal(fixed=true)=Q_flow_nominal,
      final T_a1_nominal(fixed=true)=T_a1_nominal,
      final T_a2_nominal(fixed=true)=T_a2_nominal,
      final eps_nominal(fixed=true)=eps_nominal,
      final nPri=nPri,
      final nSec=nSec)
    "Dry-coil calculation used when wetMod=false"
    annotation(Placement(transformation(extent={{-40,-40},{-20,-20}})));

  Real eff(
    unit="1")
    "Actual efficiency of component";

protected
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
  connect(TDryBulPriIn, dryCoiAirToAirCal.TDryBulPriIn);
  connect(TDryBulSecIn, dryCoiAirToAirCal.TDryBulSecIn);
  connect(VPri_flow, dryCoiAirToAirCal.VPri_flow);
  connect(VSec_flow, dryCoiAirToAirCal.VSec_flow);

  eff = if wetMod then
    (if abs(VSec_flow) <= 0.001 then 0 else
      max(maxEffWet - effRedCof*abs(VPri_flow)/abs(VSec_flow), 0))
    else dryCoiAirToAirCal.eff;
  TDryBulPriOut = if wetMod then
    TDryBulPriIn - eff*(TDryBulSecIn - TWetBulSecIn)
    else dryCoiAirToAirCal.TDryBulPriOut;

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

  if wetMod then
    if abs(VSec_flow) <= 0.001 then
      TDryBulSecOut = TDryBulSecIn;
    else
      mSecOut_flow*hSecOut = mSec_flow*hSecIn + QPri_flow + mEvaWat_flow*hWatSpray;
    end if;
  else
    TDryBulSecOut = dryCoiAirToAirCal.TDryBulSecOut;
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
The Boolean input <code>wetMod</code> selects the calculation method. In wet mode,
the empirical effectiveness correlation and the coupled secondary moisture and energy
balances below are used. In dry mode, an instance of
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation</a>
calculates the effectiveness and both outlet dry-bulb temperatures using the
effectiveness-NTU method.
</p>
<h4>Wet-mode empirical effectiveness</h4>
<p>
When <code>wetMod=true</code>, the effectiveness of the heat exchanger
<code>eff</code> is calculated using
</p>
<p align=\"center\" style=\"font-style:italic;\">
eff = if abs(VSec_flow) &lt;= 0.001 then 0
      else max(maxEffWet - effRedCof*abs(VPri_flow)/abs(VSec_flow), 0)
</p>
<p>
where <code>VPri_flow</code> and <code>VSec_flow</code> are the volume flow
rates of the primary and secondary air, respectively. The public parameter
<code>maxEffWet</code> has a default value of 0.8, and the effectiveness-reduction
coefficient <code>effRedCof</code> has a default value of 0.16. These empirical
quantities apply only to wet operation and should be calibrated for the specific equipment.
</p>
<p>
If <code>abs(VSec_flow) &lt;= 0.001 m3/s</code> in wet mode, the effectiveness is zero,
which avoids division by zero and represents disabled heat transfer due to negligible
secondary airflow. Consequently, <code>TDryBulPriOut=TDryBulPriIn</code>. For larger
secondary flows, the empirical effectiveness correlation above is used.
</p>
<p>
In wet mode, the primary outlet dry-bulb temperature is calculated using
</p>
<p align=\"center\" style=\"font-style:italic;\">
TDryBulPriOut = TDryBulPriIn - eff*(TDryBulSecIn - TWetBulSecIn)
</p>
<p>
where <code>TDryBulPriIn</code> is the primary inlet dry-bulb temperature,
<code>TDryBulSecIn</code> is the secondary inlet dry-bulb temperature, and
<code>TWetBulSecIn</code> is the secondary inlet wet-bulb temperature.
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
The primary-air humidity does not change. In wet mode, the heat transferred to the
secondary side is calculated directly from the primary moist-air heat capacity and
temperature drop:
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
<h4>Dry operation and effectiveness-NTU calculation</h4>
<p>
When <code>wetMod=false</code>, the inputs <code>TDryBulPriIn</code>,
<code>TDryBulSecIn</code>, <code>VPri_flow</code>, and <code>VSec_flow</code>
are connected to the identically named inputs of <code>dryCoiAirToAirCal</code>.
The public <code>eff</code>, <code>TDryBulPriOut</code>, and
<code>TDryBulSecOut</code> then take their values directly from that block.
Consequently, dry operation does not use <code>maxEffWet</code>,
<code>effRedCof</code>, or <code>TWetBulSecIn</code> in its heat-transfer calculation.
</p>
<p>
The parameters <code>configuration</code>, <code>VPri_flow_nominal</code>,
<code>VSec_flow_nominal</code>, <code>nPri</code>, and <code>nSec</code> are forwarded
to the dry block. If <code>use_Q_flow_nominal=true</code>, nominal performance is specified
by <code>Q_flow_nominal</code>, <code>T_a1_nominal</code>, and
<code>T_a2_nominal</code>. Otherwise, it is specified directly by
<code>eps_nominal</code>. The nominal dry effectiveness is not treated as a maximum;
the dry block determines off-design effectiveness from its UA and capacity-flow relations.
See the dry block documentation for its equations, supported heat-exchanger configurations,
and negligible-flow regularization.
</p>
<p>
In dry mode, <code>mEvaWat_flow=0</code> and <code>XSecOut=XSecIn</code>.
The wet-mode secondary energy and outlet-humidity balance is bypassed because
<code>TDryBulSecOut</code> is supplied by the dry block.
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
If <code>abs(VSec_flow) &lt;= 0.001 m3/s</code> in wet mode, the effectiveness and
evaporated-water flow are zero, <code>TDryBulSecOut=TDryBulSecIn</code>, and the
primary outlet temperature equals its inlet. The nonlinear wet-mode relation and the
division by secondary volume flow are bypassed in this branch. In dry mode, the
negligible-flow policy of <code>dryCoiAirToAirCal</code> applies instead.
</p>
<p>
The outputs are calculations only. They do not calculate the total spray-water flow,
makeup-water consumption, or change a downstream secondary fluid state. Any component
that enforces these conditions on its secondary stream must do so separately.
</p>
<p>
For unchanged values of the other inputs in wet mode, the empirical equations have the
following trends:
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
December 22, 2026 by Weiping Huang:<br/>
Replaced the dry-mode empirical effectiveness correlation with an instance of
<code>DryCoilAirToAirCalculation</code>. Removed <code>maxEffDry</code> and
<code>maxEff</code>, and added the nominal dry-coil performance parameters.
</li>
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
