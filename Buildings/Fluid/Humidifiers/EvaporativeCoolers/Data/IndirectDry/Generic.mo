within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectDry;
record Generic
  "Generic data record for an indirect dry evaporative cooler"
  extends Modelica.Icons.Record;

  parameter Modelica.Units.SI.Area padAre=14.74
    "Pad cross section area";
  parameter Modelica.Units.SI.MassFlowRate mRecLoo_flow_nominal=1.261
    "Recirculation loop water nominal mass flow rate for the pump group";
  parameter Modelica.Units.SI.Pressure dpRecLoo_nominal(displayUnit="Pa")=63200
    "Recirculation loop pressure drop at nominal water mass flow rate";
  parameter Integer numFan=4
    "Number of fans in the fan group";
  parameter Integer numRecPum=2
    "Number of recirculation pumps in the pump group";
  parameter Real cycCon=3
    "Cycle of concentration for blowdown";
  parameter Modelica.Units.SI.Pressure dpAirMis_nominal(displayUnit="Pa")=20
    "Nominal pressure drop of miscellaneous components within the air side of the
     evaporative cooler, excluding the pressure drop of the rigid media pads and
     the finned dry coils";
  parameter Modelica.Units.SI.Area basBasAre=1.5
    "Basin base area";
  parameter Modelica.Units.SI.Height basHei=0.5
    "Basin height";
  parameter Modelica.Units.SI.Height levTar(min=0, max=basHei)=0.5*basHei
    "Target water level in the water basin";
  parameter Modelica.Units.SI.Height levHys(min=0)=0.1*basHei
    "Water level hysteresis, applied both above and below the basin level target";
  parameter Modelica.Units.SI.MassFlowRate mMakUpWat_flow_nominal=0.5
    "Make up water mass flow nominal";
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils.BACTrilliumSeriesTRF1010dashC80Fdash17E perDryCoiHex
    constrainedby Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils.Generic
    "Record with performance data for the finned dry coil heat exchanger"
    annotation (choicesAllMatching=true);
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans.EbmPapstAxibladeW3G710dashNU31dash03 perFan
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Record with performance data for the fans"
    annotation (choicesAllMatching=true);
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Munters.CELdek7090dash15slash150mm perPad
    constrainedby Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic
    "Record with performance data for the rigid media pads"
    annotation (choicesAllMatching=true);
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps.DabFeka300 perRecPum
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Record with performance data for the recirculation pumps"
    annotation (choicesAllMatching=true);

  annotation (defaultComponentPrefixes="parameter",
    defaultComponentName="perIndDryEvaCoo",
    Documentation(revisions="<html>
<ul>
<li>
December 15, 2026, by Weiping Huang:<br/>
First implementation, including the target basin water level <code>levTar</code>.
</li>
</ul>
</html>",
      info="<html>
<p>
Record containing the design parameters of a generic indirect dry evaporative
cooler.
</p>
<h4>Typical use</h4>
<p>
This record may be used to assign the design parameters of an indirect dry
evaporative cooler using a declaration such as:
</p>
<pre>
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry indDryEvaCoo(
    redeclare package Medium = Medium,
    dp1_nominal=6000,
    perIndDryEvaCoo(
      padAre=14.74,
      mRecLoo_flow_nominal=1.261,
      dpRecLoo_nominal=63200,
      numFan=4,
      numRecPum=2,
      cycCon=3,
      dpAirMis_nominal=20,
      basBasAre=1.5,
      basHei=0.5,
      levTar=0.25,
      levHys=0.05,
      mMakUpWat_flow_nominal=0.5));
</pre>
<p>
The record also contains replaceable data records for the finned dry coil heat
exchanger <code>perDryCoiHex</code>, the fans <code>perFan</code>, the rigid
media pads <code>perPad</code>, and the recirculation pumps
<code>perRecPum</code>. These can be redeclared with other data records, e.g.,
from
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils</a>,
<a href=\"modelica://Buildings.Fluid.Movers.Data.Fans.Greenheck\">
Buildings.Fluid.Movers.Data.Fans.Greenheck</a>,
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data</a>, and
<a href=\"modelica://Buildings.Fluid.Movers.Data.Pumps.Wilo\">
Buildings.Fluid.Movers.Data.Pumps.Wilo</a>, respectively.
</p>
<p>
The fans <code>perFan</code> and their number <code>numFan</code> should match the nominal
air mass flow rate <code>perDryCoiHex.m2_flow_nominal</code>. The cooler model issues a
warning if they do not match.
</p>
</html>"));
end Generic;
