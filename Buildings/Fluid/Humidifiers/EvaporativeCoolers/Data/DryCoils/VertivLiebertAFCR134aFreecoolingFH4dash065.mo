within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils;
record VertivLiebertAFCR134aFreecoolingFH4dash065
  "Data record for the finned dry coil from Vertiv_Liebert_AFC_R134a_Freecooling_FH4_065"
  extends Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils.Generic(
    T_a1_nominal=298.70,
    T_a2_nominal=283.25,
    m1_flow_nominal=30.91,
    m2_flow_nominal=48.5,
    Q_flow_nominal=669000,
    dp2_nominal=360);

  annotation (defaultComponentPrefixes="parameter",
    defaultComponentName="per",
    Documentation(revisions="<html>
<ul>
<li>
December 14, 2026, by Weiping Huang:<br/>
Added default parameter values and documentation of their sources.
</li>
<li>
December 14, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>",
      info="<html>
<p>
Record containing nominal parameters for the finned dry coil of the
Vertiv&trade; Liebert&reg; AFC R134a Screw Freecooling Version FH4
model 065 evaporative cooler.
</p>
<h4>Where the default values come from</h4>
<p>
The default values below are taken from, or calculated based on, the published
performance data of the Vertiv&trade; Liebert&reg; AFC in the product brochure.
</p>
<ul>
<li>
<code>Q_flow_nominal = 669000 W</code>:
The product brochure states a cooling capacity of <i>669 kW</i> for
model 065.
</li>
<li>
<code>m1_flow_nominal = 30.91 kg/s</code>:
The product brochure states a fluid flow of <i>107 m<sup>3</sup>/h</i>, and
the process fluid is ethylene glycol 30%. Using the density of ethylene glycol
30% at <i>25&deg;C</i>, which is about <i>1040 kg/m<sup>3</sup></i>, this
corresponds to a nominal process fluid mass flow rate of
<i>m&#775;<sub>1</sub> = 107/3600 &times; 1040 = 30.91 kg/s</i>.
</li>
<li>
<code>T_a1_nominal = 298.70 K (25.55&deg;C)</code>:
The product brochure states a fluid outlet temperature of <i>20&deg;C</i>.
Using <i>Q = m&#775; c<sub>p</sub> &Delta;T</i> with the cooling capacity
<i>Q = 669 kW</i>, the nominal process fluid mass flow rate
<i>m&#775;<sub>1</sub> = 30.91 kg/s</i>, and the specific heat capacity of
ethylene glycol 30%, which is about <i>3900 J/(kg &middot; K)</i>, the fluid
inlet temperature is calculated to be <i>25.55&deg;C</i>.
</li>
<li>
<code>T_a2_nominal = 283.25 K (10.10&deg;C)</code>:
The product brochure states that when the pad is not used, the nominal
entering air dry-bulb temperature (the outside air temperature at which full
free cooling is achieved) is <i>10.10&deg;C</i>.
</li>
<li>
<code>m2_flow_nominal = 48.5 kg/s</code>:
The product brochure does not directly provide the nominal air mass flow rate
for model 065. Assuming that models 065 and 075 have the same finned coil heat
exchanger (thus the same <i>UA</i>) and the same air flow rate, combining the
rating data of both models yields an estimated nominal air mass flow rate of
<i>48.5 kg/s</i>, which is taken for both models 065 and 075.
</li>
<li>
<code>dp2_nominal = 360 Pa</code>:
This value comes from a back-calculation of matching the fan curve to a known
value of the fan power. A Vertiv replacement-part listing for an EC axial fan
identifies ebm-papst as the manufacturer and gives a power of <i>3.5 kW</i>.
Matching the
full fan curve of the ebm-papst axial fans used on this unit to this fan power
yields an approximate finned coil heat exchanger air-side pressure drop of about
<i>360 Pa</i> at the nominal air flow rate <code>m2_flow_nominal = 48.5 kg/s</code>.
</li>
</ul>
<h4>Typical use</h4>
<p>
This record may be used to assign nominal performance data of a dry coil
using a declaration such as:
</p>
<pre>
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry indDryEvaCoo(
    redeclare package Medium = Medium,
    dp1_nominal=6000,
    perIndDryEvaCoo(
      perDryCoiHex(
        T_a1_nominal=298.70,
        T_a2_nominal=283.25,
        m1_flow_nominal=30.91,
        m2_flow_nominal=48.5,
        Q_flow_nominal=669000,
        dp2_nominal=360)));
</pre>
<p>
The nominal parameters are used to compute the heat exchanger effectiveness
and the nominal operating conditions of the coil.
</p>
<h4>References</h4>
<p>
<a href=\"https://www.vertiv.com/4935a5/globalassets/products/thermal-management/free-cooling-chillers/vertiv-liebert-afc-br-en-ka4l0ukafcze-rev3-062023-web.pdf\">
Vertiv, Liebert AFC thermal management brochure</a>, December 14, 2026.
</p>
<p>
<a href=\"https://vertivdirect.com/products/330765p1\">
Vertiv Direct, EC fan replacement part 330765P1</a>,
Used as evidence of the ebm-papst fan manufacturer and the <i>3.5 kW</i> fan power,
December 14, 2026.
</p>
</html>"));
end VertivLiebertAFCR134aFreecoolingFH4dash065;
