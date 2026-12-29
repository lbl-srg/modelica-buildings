within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry;
record VertivLiebertAFCR134aFreecoolingFH4dash065
  "Data record for the indirect dry evaporative cooler Vertiv Liebert AFC R134a Freecooling FH4-065"
  extends Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry.Generic(
    padAre=26.97,
    mRecLoo_flow_nominal=2.522,
    dpRecLoo_nominal=325000,
    numFan=10,
    numRecPum=2,
    cycCon=7.5,
    dpAirMis_nominal=50,
    basBasAre=1.5,
    basHei=0.5,
    mMakUpWat_flow_nominal=0.5,
    redeclare parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils.VertivLiebertAFCR134aFreecoolingFH4dash065 perDryCoiHex,
    redeclare parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans.EbmPapstAxibladeW3G710dashNU31dash03 perFan,
    redeclare parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Munters.CELdek7090dash15slash150mm perPad,
    redeclare parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps.DabEuroinox40dash506 perRecPum);

  annotation (defaultComponentPrefixes="parameter",
    defaultComponentName="perIndDryEvaCoo",
    Documentation(revisions="<html>
<ul>
<li>
December 29, 2026, by Weiping Huang:<br/>
Documented the default target basin water level <code>levTar</code>.
</li>
<li>
December 17, 2026, by Weiping Huang:<br/>
Added equipment-specific default values, component performance records, and
documentation of their sources and assumptions.
</li>
<li>
December 15, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>",
      info="<html>
<p>
Record containing the design parameters of the Vertiv&trade; Liebert&reg; AFC
R134a Freecooling FH4-065 indirect dry evaporative cooler, which is specifically
used in data center evaporative cooling applications.
</p>
<h4>Where the default values come from</h4>
<p>
The defaults combine manufacturer data with visual estimates and engineering
selections. The following describes how values that are not directly tabulated
in the manufacturer's literature were found, calculated, or inferred.
</p>
<ul>
<li>
<code>padAre = 26.97 m<sup>2</sup></code>: The dimensions associated with the
adiabatic system on page 94 of the Liebert technical manual are a length of
<i>6.540 m</i> and an overall height of <i>2.515 m</i>. Because the exact pad
face dimensions are not specified, visual inspection of the equipment diagrams
was used to estimate that the pads occupy the full unit length and about
<i>82%</i> of its height. Accounting for pads on both sides of the unit gives
<i>A<sub>pad</sub> = 2 &times; 6.540 &times; (2.515 &times; 0.82) =
26.97 m<sup>2</sup></i>. This is a visual estimate, not a manufacturer-specified
pad area.
</li>
<li>
<code>numFan = 10</code>: The Vertiv product brochure lists a total of ten fans
for the Liebert AFC R134a Screw Freecooling FH4 model 065.
</li>
<li>
<code>numRecPum = 2</code> and <code>cycCon = 7.5</code>: The Liebert technical
manual specifies two recirculation pumps, one for each side of the unit, and a
motor nominal power of <i>1200 W</i> per pump. It gives a cycles-of-concentration
range of <i>6 to 9</i>, rather than a single setpoint. The midpoint
<i>(6 + 9)/2 = 7.5</i> is therefore used as a representative default; this is
an inferred value and can be adjusted to the site controller setting.
</li>
<li>
<code>perFan</code> and <code>dpAirMis_nominal = 50 Pa</code>:
A Vertiv replacement-part listing for an EC axial fan
identifies ebm-papst as the manufacturer and gives a power of <i>3.5 kW</i>.
However, the technical documents do not identify the exact fan model.
A separate search of the ebm-papst catalog for a fan intended for data-center
evaporative-cooling applications and close to this power range led to the
selection of the AxiBlade axial fan W3G 710-NU31-03. Its performance record is
used here as a representative engineering selection, not as confirmation of
the installed fan model.
On the other hand, matching the full fan curve of the ebm-papst axial fans
used on this unit to this fan power yields an approximate air-side pressure
drop for miscellaneous evaporative cooler components of about
<i>50 Pa</i> at the nominal air flow rate of <i>48.5 kg/s</i>.
This nominal air flow rate of <i>48.5 kg/s</i> comes from
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils.VertivLiebertAFCR134aFreecoolingFH4dash065\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils.VertivLiebertAFCR134aFreecoolingFH4dash065</a>.
</li>
<li>
<code>perPad</code>: Vertiv does not identify its rigid-media-pad
supplier, nor does it describe a specific depth of the rigid media pads.
Separate research indicates that Munters CELdek media is widely used
in data-center evaporative-cooling applications. Until better equipment-specific
data are available, this equipment record therefore use the Munters CELdek
7090-15/<i>150 mm</i> performance record. This is an engineering approximation,
not confirmation of the original pad supplier.
</li>
<li>
<code>perRecPum</code>, <code>mRecLoo_flow_nominal=2.522</code>, and
<code>dpRecLoo_nominal = 325000 Pa</code>: Vertiv states that each recirculation pump
has a nominal flow rate of <i>76 L/min</i>; thus, two recirculation pumps together
have a nominal flow rate of <i>152 L/min</i>, or <i>2.522 kg/s</i> if water density
is assumed to be <i>995.586 kg/m3</i>. Vertiv states only that each recirculation
pump has a motor nominal power of <i>1200 W</i>, without identifying its
manufacturer. Separate research found the DAB EUROINOX 40/506 as a
recirculation-suitable pump with similar power: its electric input power is <i>1300
W</i> and its mechanical output power is <i>1100 W</i>. It should therefore represent
the pump power of this cooler with good accuracy. The default recirculation-loop
pressure drop is selected to match the DAB EUROINOX 40/506 pressure-rise data in
<code>DabEuroinox40dash506</code>; it is not a pressure drop published by Vertiv.
</li>
<li>
<code>basBasAre = 1.5 m<sup>2</sup></code>,
<code>basHei = 0.5 m</code>, <code>levTar = 0.5*basHei</code>, and
<code>mMakUpWat_flow_nominal=0.5 kg/s</code>: These
values are based on empirical experience, not on technical documents for this
specific cooler. They are expected to have minimal impact on the accuracy of the
calculated water consumption and electric power consumption. They can be replaced if
equipment-specific data become available.
</li>
</ul>
<h4>Typical use</h4>
<p>
This record may be used to assign the design parameters of an indirect dry
evaporative cooler using a declaration such as:
</p>
<pre>
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry indDryEvaCoo(
    redeclare package Medium = Medium,
    dp1_nominal=6000,
    redeclare parameter
      Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry.VertivLiebertAFCR134aFreecoolingFH4dash065
      perIndDryEvaCoo);
</pre>
<p>
The record also contains replaceable data records for the finned dry coil heat
exchanger <code>perDryCoiHex</code>, the fans <code>perFan</code>, the rigid
media pads <code>perPad</code>, and the recirculation pumps
<code>perRecPum</code>. These can be redeclared with other data records, e.g.,
from
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils</a>,
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans</a>,
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data</a>, and
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps</a>, respectively.
</p>
<h4>References</h4>
<p>
<a href=\"https://www.vertiv.com/4935a5/globalassets/products/thermal-management/free-cooling-chillers/vertiv-liebert-afc-br-en-ka4l0ukafcze-rev3-062023-web.pdf\">
Vertiv, Liebert AFC thermal management brochure</a>.
Used for the ten-fan configuration of FH4 model 065.
</p>
<p>
<a href=\"https://www.vertiv.com/494e88/globalassets/shared/liebert-adiabatic-system-sl-71185.pdf\">
Vertiv, Liebert Adiabatic System technical manual</a>.
Used for the dimensions and diagrams underlying the pad-area estimate, the nominal
electric power and flow rate of the two recirculation pumps, and the
cycles-of-concentration range.
</p>
<p>
<a href=\"https://vertivdirect.com/products/330765p1\">
Vertiv Direct, EC fan replacement part 330765P1</a>.
Used as evidence of the ebm-papst fan manufacturer and the <i>3.5 kW</i> fan power.
</p>
<p>
<a href=\"https://ebmpapst.se/sv/dat/media_manager/pid/3342/product-documents/Data_sheet_US_-_W3G710NU3103_KM289792_.pdf\">
ebm-papst, AxiBlade EC axial fan W3G 710-NU31-03 data sheet</a>.
Source of the selected fan performance data.
</p>
<p>
<a href=\"https://www.facebook.com/BaltimoreAircoilCompany/videos/trilliumseries-adiabatic-cooler-at-the-2025-ahr-expo/601833062616667/\">
Baltimore Aircoil Company, TrilliumSeries Adiabatic Cooler product video</a>.
Used as evidence of the <i>6-inch</i> TrilliumSeries TRF pad depth; no equivalent
pad-depth evidence was found for the Vertiv Liebert AFC.
</p>
<p>
<a href=\"https://www.linkedin.com/posts/rogelio-villarreal_munters-datacenters-celdek-activity-7492685585682378753-PWdh\">
Munters, CELdek and GLASdek media for data-center cooling applications</a>.
Used to support the selection of CELdek as a representative data-center pad;
the detailed performance data and their source are documented in
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Munters.CELdek7090dash15slash150mm\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Munters.CELdek7090dash15slash150mm</a>.
</p>
<p>
<a href=\"https://dabpumps.us/sites/dabpumps.us/files/2021-08/EUROINOX%20Data%20sheets.pdf\">
DAB Pumps, EUROINOX data sheets</a>.
Source of the EUROINOX 40/506 electrical and pressure-rise data.
</p>
</html>"));
end VertivLiebertAFCR134aFreecoolingFH4dash065;
