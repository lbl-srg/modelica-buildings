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
    TDryBulPriIn - eff*(TDryBulPriIn - TWetBulSecIn)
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

  // The secondary air cannot leave drier than it enters.
  XSecOut = if not wetMod or abs(VSec_flow) <= 0.001 then XSecIn
    else max(XSecIn, Buildings.Utilities.Psychrometrics.Functions.X_pSatpphi(
      pSat=Buildings.Utilities.Psychrometrics.Functions.saturationPressure(TDryBulSecOut),
      p=pAir,
      phi=phiSecOut));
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

annotation (defaultComponentName="wetCoiAirToAirCal",
  Documentation(info="<html>
<p>
Block that calculates the primary- and secondary-air outlet dry-bulb temperatures and the
evaporated water flow rate of an indirect evaporative cooler with a wet coil. The input
<code>wetMod</code> selects between the dry-mode and wet-mode calculations below.
</p>
<h4>Dry mode</h4>
<p>
If <code>wetMod=false</code>, the block
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.WetCoils.BaseClasses.DryCoilAirToAirCalculation</a>
calculates the effectiveness and both outlet temperatures with the effectiveness-NTU method.
See its documentation for the equations, the nominal performance parameters and the
treatment of negligible flow. No water evaporates, and hence <code>mEvaWat_flow=0</code>.
</p>
<h4>Wet mode: effectiveness and primary outlet temperature</h4>
<p>
If <code>wetMod=true</code>, the effectiveness and the primary outlet temperature are
</p>
<p align=\"center\" style=\"font-style:italic;\">
eff = max(maxEffWet - effRedCof*abs(VPri_flow)/abs(VSec_flow), 0)<br/>
TDryBulPriOut = TDryBulPriIn - eff*(TDryBulPriIn - TWetBulSecIn)
</p>
<p>
The coefficients <code>maxEffWet</code> and <code>effRedCof</code> are empirical and should be
calibrated for the specific equipment. If <code>abs(VSec_flow) &lt;= 0.001 m3/s</code>,
the effectiveness and the evaporation are set to zero, and both outlet temperatures equal
their inlet temperatures.
</p>
<p>
The effectiveness correlation is from the EnergyPlus 23.1 Engineering Reference. If
<code>TDryBulPriIn</code> is below <code>TWetBulSecIn</code>, the primary air is heated.
</p>
<h4>Wet mode: secondary outlet state and evaporation</h4>
<p>
The secondary outlet state follows from the heat <code>QPri_flow</code> released by the
primary air and the water and energy balances, which are solved simultaneously:
</p>
<p align=\"center\" style=\"font-style:italic;\">
XSecOut = max(XSecIn, X(TDryBulSecOut, phiSecOut))<br/>
mEvaWat_flow = mSec_flow*(XSecOut - XSecIn)/(1 - XSecOut)<br/>
(mSec_flow + mEvaWat_flow)*hSecOut = mSec_flow*hSecIn + QPri_flow + mEvaWat_flow*hWatSpray
</p>
<p>
where <code>X(TDryBulSecOut, phiSecOut)</code> is the water mass fraction at the outlet
temperature and the relative humidity <code>phiSecOut</code>, and <code>hWatSpray</code> is the
enthalpy of liquid water at <code>TWatSpray</code>. Water mass fractions and enthalpies are per
kilogram of total moist air. The denominator <code>1 - XSecOut</code> is therefore needed
to conserve dry air.
</p>
<p>
<b>The parameter <code>phiSecOut</code> is a modeling assumption.</b> It is not derived from a
rigorous heat transfer, mass transfer or psychrometric analysis. The default value of
<i>1</i> assumes that the secondary air leaves saturated. The secondary outlet temperature
and the evaporated water flow rate depend on this assumption, whereas the primary outlet
temperature does not.
</p>
<p>
Because spray water cannot dehumidify the secondary air, <code>XSecOut</code> is not allowed to
fall below <code>XSecIn</code>. This limit applies if the secondary inlet air is too humid
to reach <code>phiSecOut</code> by evaporation. The evaporation is then zero, the outlet
relative humidity differs from <code>phiSecOut</code>, and the energy balance still
determines <code>TDryBulSecOut</code>.
</p>
<h4>Wet mode: other assumptions</h4>
<ul>
<li>
Mass flow rates are calculated with a constant air density of <i>1.2</i> kg/m<sup>3</sup>, and
humidities with a constant pressure of <i>101325</i> Pa.
</li>
<li>
The primary-air humidity <code>XPriIn</code> is constant. Condensation of water vapor
from the primary air is not modeled.
</li>
<li>
Spray water that does not evaporate has no net effect on the energy balance. Heat storage,
fan and pump heat, and heat loss to the ambient are neglected.
</li>
</ul>
<h4>Limitations</h4>
<p>
The block does not calculate the total spray, drift, blowdown or makeup water flow rates, and
it does not impose the secondary outlet state on a fluid stream.
</p>
<h4>References</h4>
<p>
<a href=\"https://bigladdersoftware.com/epx/docs/23-1/engineering-reference/evaporative-coolers.html\">
EnergyPlus 23.1 Engineering Reference</a>, July 26, 2026.
</p>
</html>", revisions="<html>
<ul>
<li>
December 22, 2026 by Weiping Huang:<br/>
Added wet-mode input <code>wetMod</code>, dry-mode calculation, secondary-side balances,
zero-flow handling and secondary outlet humidity limit. Renamed <code>floRat</code> to
<code>effRedCof</code>. Corrected wet-mode primary outlet temperature for different
inlet temperatures.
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
