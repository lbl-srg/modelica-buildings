within Buildings.UsersGuide.ReleaseNotes;
class Version_13_0_2 "Version 13.0.2"
  extends Modelica.Icons.ReleaseNotes;
    annotation (Documentation(info="<html>
<div class=\"release-summary\">
<p>
Version 13.0.2 is ... xxx
</p>
</div>
<!-- New libraries -->
<p>
The following <b style=\"color:blue\">new libraries</b> have been added:
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">xxx
    </td>
    <td valign=\"top\">xxx.
    </td>
    </tr>
</table>
<!-- New components for existing libraries -->
<p>
The following <b style=\"color:blue\">new components</b> have been added
to <b style=\"color:blue\">existing</b> libraries:
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr><td colspan=\"2\"><b>Buildings.Fluid.BaseClasses.FlowModels</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_dp_inv<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_dp_inv_der<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_dp_inv_der2<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_m_flow_inv<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_m_flow_inv_der<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_m_flow_inv_der2
    </td>
    <td valign=\"top\">Added exact inverse functions and their first and second order derivatives.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4798\">Buildings, #4798</a>.
    </td>
</tr>
</table>
<!-- Backward compatible changes -->
<p>
The following <b style=\"color:blue\">existing components</b>
have been <b style=\"color:blue\">improved</b> in a
<b style=\"color:blue\">backward compatible</b> way:
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr><td colspan=\"2\"><b>Buildings.Airflow.Multizone</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Airflow.Multizone.Examples.PressurizationData
    </td>
    <td valign=\"top\">Corrected mass flow rate calculation.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2212\">IBPSA, #2212</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Examples.VAVReheat</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Examples.VAVReheat.BaseClasses.Guideline36
    </td>
    <td valign=\"top\">Used parameters for the zone temperature setpoints assignment.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4939\">Buildings, #4939</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Examples.VAVReheat.BaseClasses.ASHRAE2006
    </td>
    <td valign=\"top\">Corrected wrong value assignment of <code>ratVMinVAV_flow</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4863\">Buildings, #4863</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.ASHRAE.G36</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Controller<br/>
                       Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Controller<br/>
                       Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.ModeAndSetPoints<br/>
                       Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctColdDuctMin.Controller<br/>
                       Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConInletSensor.Controller<br/>
                       Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanCVF.Subsequences.DamperValves<br/>
                       Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanVVF.Subsequences.DamperValves
    </td>
    <td valign=\"top\">Added missing and corrected wrong parameter and connector attributes.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4844\">Buildings, #4844</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.DHC.ETS</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.DHC.ETS.Combined.Subsystems.BaseClasses.PartialHeatPump
    </td>
    <td valign=\"top\">Corrected medium specification in the condenser water pump.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4845\">Buildings. #4845</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Logical</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Logical.TrueFalseHold
    </td>
    <td valign=\"top\">Refactored the relational expression in the <code>elsewhen</code> condition into a
                       Boolean variable declared outside the <code>when</code> clause so that the event-generating
                       condition and the <code>if</code> condition inside the <code>when</code> body are guaranteed
                       to evaluate identically.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4836\">Buildings, #4836</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.BaseClasses.FlowModels</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_dp<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_m_flow
    </td>
    <td valign=\"top\">Updated the <code>inverse</code> annotation to use the exact inverse functions,
                       and set <code>Inline=false</code> on the power law functions so that OpenModelica
                       applies the <code>inverse</code> annotation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4798\">Buildings, #4798</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Aquifer</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Aquifer.MultiWell<br/>
                       Buildings.Fluid.Geothermal.Aquifer.Data.Rock<br/>
                       Buildings.Fluid.Geothermal.Aquifer.Data.Template
    </td>
    <td valign=\"top\">Improved documentation of pressure drop calculation.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2179\">IBPSA, issue 2179</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDepSHC
    </td>
    <td valign=\"top\">Refactored the relational expression in the <code>when</code> condition into a
                       Boolean variable declared outside the <code>when</code> clause so that the event-generating
                       condition and the <code>if</code> condition inside the <code>when</code> body are guaranteed
                       to evaluate identically.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4836\">Buildings, #4836</a>.
    </td>
</tr>
</table>
<!-- Non-backward compatible changes to existing components -->
<!-- Errors that have been fixed -->
<p>
The following <b style=\"color:red\">critical errors</b> have been fixed (i.e., errors
that can lead to wrong simulation results):
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr><td colspan=\"2\"><b>Buildings.Fluid.Boilers</b>
   </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Boilers.BoilerPolynomial<br/>
                       Buildings.Fluid.Boilers.BoilerTable
    </td>
    <td valign=\"top\">Corrected calculation of heat loss.<br/>
                       This is for <a href=\"https://www.github.com/lbl-srg/modelica-buildings/issues/4475\">issue #4475</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Media.Antifreeze.Functions.Validation</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Media.Antifreeze.Functions.Validation.PropyleneGlycolWater
    </td>
    <td valign=\"top\">Corrected the Prandtl number computation to use
    <code>PropyleneGlycolWater.prandtlNumber_TX_a</code> instead of
    <code>EthyleneGlycolWater.prandtlNumber_TX_a</code>.<br/>
    This is for
    <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4772\">Buildings, issue 4772</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.ThermalZones.Detailed.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.ThermalZones.Detailed.BaseClasses.SolarRadiationExchange
    </td>
    <td valign=\"top\">Corrected the sign of the room-side solar radiation
                       (<code>JOutConExtWin</code> and <code>HOutConExtWin</code>)
                       sent to the window model so that the window absorbs room-side
                       solar radiation rather than losing heat. The impact on heating and cooling
                       demand is small as this only affects the solar radiation that is reflected by the room
                       back to the window.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4871\">Buildings, #4871</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.ThermalZones.ReducedOrder.Validation.VDI6007</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.ThermalZones.ReducedOrder.Validation.VDI6007.TestCase9
    </td>
    <td valign=\"top\">Corrected the time of the second point of the long-wave sky radiation table
                       from <code>0.36</code> s to <code>3600</code> s, so that the first hour
                       has a constant value as all other hours.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2181\">IBPSA, issue 2181</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Utilities.Clustering</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Utilities.Clustering.KMeans
    </td>
    <td valign=\"top\">Corrected computation of distance to use <code>new_centroids</code> instead of <code>centroids</code>
                       which is not yet initialized when used.
                       Added absolute tolerance and fixed initial selection of centroids to avoid repeated centroids.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2175\">IBPSA, issue 2175</a>.
    </td>
</tr>
</table>
<!-- Uncritical errors -->
<p>
The following <b style=\"color:red\">uncritical errors</b> have been fixed (i.e., errors
that do <b style=\"color:red\">not</b> lead to wrong simulation results, e.g.,
units are wrong or errors in documentation):
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr><td colspan=\"2\"><b>xxx</b>
    </td>
</tr>
<tr><td valign=\"top\">xxx
    </td>
    <td valign=\"top\">xxx.
    </td>
</tr>
</table>
<p>
Note:
</p>
<ul>
<li>
xxx
</li>
</ul>
</html>"));
end Version_13_0_2;
