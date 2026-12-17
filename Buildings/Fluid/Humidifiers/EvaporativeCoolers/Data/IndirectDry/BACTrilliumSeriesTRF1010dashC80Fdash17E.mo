within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry;
record BACTrilliumSeriesTRF1010dashC80Fdash17E
  "Data record for the indirect dry evaporative cooler BAC TrilliumSeries TRF 1010-C80F-17E"
  extends Modelica.Icons.Record;

  parameter Modelica.Units.SI.Area padAre=14.74
    "Pad cross section area";
  parameter Modelica.Units.SI.Pressure dpRecLoo_nominal(displayUnit="Pa")=40000
    "Recirculation loop pressure drop";
  parameter Integer numFan=4
    "Number of fans";
  parameter Integer numRecPum=2
    "Number of recirculation pumps";
  parameter Real cycCon=3
    "Cycle of concentration for blowdown";
  parameter Modelica.Units.SI.Pressure dpAirMis_nominal(displayUnit="Pa")=50
    "Nominal pressure drop of miscellaneous components within the air side of the
     evaporative cooler, excluding the pressure drop of the rigid media pads and
     the finned dry coils";
  parameter Modelica.Units.SI.Area basBasAre=1.5
    "Basin base area";
  parameter Modelica.Units.SI.Height basHei=0.5
    "Basin height";
  parameter Modelica.Units.SI.MassFlowRate mMakUp_flow_nominal=0.5
    "Make up water mass flow nominal";

  replaceable parameter
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils.BACTrilliumSeriesTRF1010dashC80Fdash17E
    perDryCoiHex
    constrainedby
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils.Generic
    "Record with performance data for the finned dry coil heat exchanger"
    annotation (choicesAllMatching=true);
  replaceable parameter
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans.EbmPapstAxibladeW3G710dashNU31dash03
    perFan
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Record with performance data for the fans"
    annotation (choicesAllMatching=true);
  replaceable parameter
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPad.Data.Munters.CELdek7090dash15slash150mm
    perPad
    constrainedby
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPad.Data.Generic
    "Record with performance data for the rigid media pads"
    annotation (choicesAllMatching=true);
  replaceable parameter
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps.DabFeka300 perRecPum
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Record with performance data for the recirculation pumps"
    annotation (choicesAllMatching=true);

  annotation (
  defaultComponentPrefixes = "parameter",
  defaultComponentName = "perIndDryEvaCoo",
  Documentation(revisions="<html>
<ul>
<li>
December 17, 2026, by Cline:<br/>
Added equipment-specific default values, component performance records, and
documentation of their sources and assumptions.
</li>
<li>
December 15, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
Record containing the design parameters of the Baltimore Aircoil Company (BAC)
TrilliumSeries&reg; Adiabatic Cooler TRF 1010-C80F-17E indirect dry evaporative
cooler.
</p>
<h4>Where the default values come from</h4>
<p>
The defaults combine manufacturer data with visual estimates and engineering
selections. The following describes how values that are not directly tabulated
in the manufacturer's literature were found, calculated, or inferred.
</p>
<ul>
<li>
<code>padAre = 14.74 m<sup>2</sup></code>: The BAC web overview gives an overall
unit length of <i>3.595 m</i> and height of <i>2.972 m</i>, but does not give
the exact face dimensions of the rigid media pads. Visual inspection of the
equipment diagrams was therefore used to estimate that the pads occupy about
<i>92%</i> of the unit length and <i>75%</i> of its height. Accounting for pads
on both sides of the unit gives
<i>A<sub>pad</sub> = 2 &times; (3.595 &times; 0.92) &times;
(2.972 &times; 0.75) = 14.74 m<sup>2</sup></i>.
This is a visual estimate, not a manufacturer-specified pad area.
</li>
<li>
<code>numFan = 4</code>: The TRF brochure lists four fans and a total fan power
of <i>17 hp</i>, corresponding to <i>4.25 hp</i>, or approximately
<i>3169 W</i>, per fan.
</li>
<li>
<code>numRecPum = 2</code> and <code>cycCon = 3</code>: The brochure lists two
recirculation pumps, each rated at <i>1/3 hp</i>. The BAC maintenance manual
states that the standard controller setting for cycles of concentration is
<i>3</i>.
</li>
<li>
<code>perFan</code>: A BAC product image provides evidence that TrilliumSeries
TRF units use ebm-papst fans. However, BAC does not identify the exact fan
model; the available power information indicates only the approximate
<i>3 kW to 3.5 kW</i> range. A separate search of the ebm-papst catalog for a
fan intended for data-center evaporative-cooling applications and close to
this power range led to the selection of the AxiBlade axial fan
W3G 710-NU31-03. Its performance record is used here as a representative
engineering selection, not as confirmation of the installed fan model.
</li>
<li>
<code>perPad</code>: Neither BAC nor Vertiv identifies its rigid-media-pad
supplier. Separate research indicates that Munters CELdek media is widely used
in data-center evaporative-cooling applications. BAC material shows that the
TrilliumSeries TRF uses <i>6-inch</i> pads, but no evidence was found for a
specific pad depth in the Vertiv Liebert AFC. Until better equipment-specific
data are available, both equipment records therefore use the Munters CELdek
7090-15/<i>150 mm</i> performance record. This is an engineering approximation,
not confirmation of the original pad supplier.
</li>
<li>
<code>perRecPum</code> and <code>dpRecLoo_nominal = 40000 Pa</code>: BAC states
only that each recirculation pump has an output of <i>1/3 hp</i>, without
identifying its manufacturer. Separate research found the DAB FEKA 300 as a
recirculation-suitable pump with an electric input power of <i>440 W</i> and a
mechanical output of <i>1/3 hp</i>. It should therefore represent the pump
power of this cooler with good accuracy. The default recirculation-loop
pressure drop is selected to match the DAB FEKA 300 pressure-rise data in
<code>DabFeka300</code>; it is not a pressure drop published by BAC.
</li>
<li>
<code>dpAirMis_nominal = 50 Pa</code>, <code>basBasAre = 1.5 m<sup>2</sup></code>,
<code>basHei = 0.5 m</code>, and <code>mMakUp_flow_nominal=0.5 kg/s</code>: These values
are based on empirical experience, not on technical documents for this specific
cooler. They are expected to have minimal impact on the accuracy of the calculated
water consumption and electric power consumption. They can be replaced if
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
    dat(padAre=14.74,
        dpRecLoo_nominal=40000,
        numFan=4,
        numRecPum=2,
        cycCon=3,
        dpAirMis_nominal=50,
        basBasAre=1.5,
        basHei=0.5,
        mMakUp_flow_nominal=0.5));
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
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPad.Data\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPad.Data</a>, and
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps</a>, respectively.
</p>
<h4>References</h4>
<p>
<a href=\"https://www.baltimoreaircoil.eu/en/file-access-restriction/uploads%3Amedia%3Adocument%3ABAC_WebOverview_TRF%20cooler_EN.pdf\">
Baltimore Aircoil Company, TrilliumSeries Adiabatic Cooler TRF web overview</a>.
Used for the unit dimensions and diagrams underlying the pad-area estimate.
</p>
<p>
<a href=\"https://baltimoreaircoil.com/sites/default/files/2024-06/TRF_brochure_20240624.pdf\">
Baltimore Aircoil Company, TrilliumSeries Adiabatic Cooler TRF brochure</a>.
Used for the fan count, fan power, recirculation-pump count, and pump ratings.
</p>
<p>
<a href=\"https://www.baltimoreaircoil.be/en/file-access-restriction/uploads%3Amedia%3Adocument%3ABAC_Maintenance_TRF_EN.pdf\">
Baltimore Aircoil Company, Maintenance TrilliumSeries Adiabatic Cooler TRF</a>.
Used for the standard cycles-of-concentration setting.
</p>
<p>
<a href=\"https://baltimoreaircoil.com/products/dry-adiabatic/trilliumseries-adiabatic-cooler\">
Baltimore Aircoil Company, TrilliumSeries Adiabatic Cooler product page</a>.
Used as evidence of the ebm-papst fan manufacturer.
</p>
<p>
<a href=\"https://ebmpapst.se/sv/dat/media_manager/pid/3342/product-documents/Data_sheet_US_-_W3G710NU3103_KM289792_.pdf\">
ebm-papst, AxiBlade EC axial fan W3G 710-NU31-03 data sheet</a>.
Source of the selected fan performance data.
</p>
<p>
<a href=\"https://www.facebook.com/BaltimoreAircoilCompany/videos/trilliumseries-adiabatic-cooler-at-the-2025-ahr-expo/601833062616667/\">
Baltimore Aircoil Company, TrilliumSeries Adiabatic Cooler product video</a>.
Used as evidence of the <i>6-inch</i> TrilliumSeries TRF pad depth.
</p>
<p>
<a href=\"https://www.linkedin.com/posts/rogelio-villarreal_munters-datacenters-celdek-activity-7492685585682378753-PWdh\">
Munters, CELdek and GLASdek media for data-center cooling applications</a>.
Used to support the selection of CELdek as a representative data-center pad;
the detailed performance data and their source are documented in
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPad.Data.Munters.CELdek7090dash15slash150mm\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPad.Data.Munters.CELdek7090dash15slash150mm</a>.
</p>
<p>
<a href=\"https://webbsonline.com/media/ecom/prodpdf/60191732_NOVA-FEKA_TS_ENG-AMREG.pdf\">
DAB Pumps, NOVA-FEKA Submersible Pumps data sheet</a>.
Source of the FEKA 300 electrical and pressure-rise data.
</p>

</html>"));
end BACTrilliumSeriesTRF1010dashC80Fdash17E;
