within Buildings.UsersGuide.ReleaseNotes;
class Version_15_0_0 "Version 15.0.0"
  extends Modelica.Icons.ReleaseNotes;
    annotation (Documentation(info="<html>
<div class=\"release-summary\">
<p>
Version 15.0.0 is ... xxx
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
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.ThreePhasesUnbalanced.Sources.GroundingTransformer
    </td>
    <td valign=\"top\">Added a three-phase zig-zag grounding transformer model
                       with optional neutral-to-ground resistance.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2217\">IBPSA, issue 2217</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.CDU_epsNTU_externalControl
    </td>
    <td valign=\"top\">Added an example of a CDU for which the pump speed and the valve position are provided by an external controller.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4905\">Buildings, #4905</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.BaseClasses.FlowModels</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_dp_inv<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_dp_inv_der<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_dp_inv_der2<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_m_flow_inv<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_m_flow_inv_der<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_m_flow_inv_der2<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLaw_dp_inv<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLaw_dp_inv_der<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLaw_dp_inv_der2<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLaw_m_flow_inv<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLaw_m_flow_inv_der<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLaw_m_flow_inv_der2
    </td>
    <td valign=\"top\">Added exact inverse functions and their first and second order derivatives.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4798\">Buildings, #4798</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Templates</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Templates.Plants.Chillers
    </td>
    <td valign=\"top\">Added chiller plant templates.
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
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.ASHRAE.G36</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.CondenserWater.Controller
    </td>
    <td valign=\"top\">Added missing chiller number assignment.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4934\">Buildings, #4934</a>.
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
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Logical</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Logical.Change<br/>
                       Buildings.Controls.OBC.CDL.Logical.Edge<br/>
                       Buildings.Controls.OBC.CDL.Logical.Pre<br/>
                       Buildings.Controls.OBC.CDL.Logical.TrueFalseHold
    </td>
    <td valign=\"top\">Removed <code>fixed</code> and <code>start</code> attributes from input <code>u</code>
                       and used a local protected variable <code>not_u</code> to avoid an overdetermined
                       initialization system in Optimica when connected to blocks that also initialize
                       <code>pre(...)</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Logical.TrueDelay
    </td>
    <td valign=\"top\">Removed redundant initial equation <code>pre(u) = false</code> on input <code>u</code>
                       to avoid an overdetermined initialization system in Optimica when connected to blocks
                       that also initialize <code>pre(...)</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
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
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Reals.Sources</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Reals.Sources.CalendarTime
    </td>
    <td valign=\"top\">Increased <code>lastYear</code> and updated the supported year range in the
                       documentation to 2050.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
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
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.OnePhase.Conversion</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.OnePhase.Conversion.ACACConverter<br/>
                       Buildings.Electrical.AC.OnePhase.Conversion.ACACTransformer<br/>
                       Buildings.Electrical.AC.OnePhase.Conversion.ACACTransformerFull<br/>
                       Buildings.Electrical.AC.OnePhase.Conversion.ACDCConverter
    </td>
    <td valign=\"top\">Removed <code>stateSelect</code> attribute on algebraic terminal currents to
                       improve index reduction and initialization.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2217\">IBPSA, issue 2217</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortMatrixRL<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortMatrixRLC<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortMatrixRLC_N<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortMatrixRL_N
    </td>
    <td valign=\"top\">Removed <code>stateSelect</code> attribute on algebraic line currents and
                       voltages to improve index reduction and initialization.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2217\">IBPSA, issue 2217</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.ThreePhasesUnbalanced.Loads.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.ThreePhasesUnbalanced.Loads.BaseClasses.BaseLoadCtrl
    </td>
    <td valign=\"top\">Set balanced three-phase start values for the load voltages
                       <code>load1.v</code>, <code>load2.v</code>, and <code>load3.v</code>
                       for wye and delta connections to improve nonlinear initialization.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2217\">IBPSA, issue 2217</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.BalancedStepDown.DD<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.BalancedStepDown.YD<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.BalancedStepUp.DD<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.BalancedStepUp.YD<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.UnbalancedStepDown.DD<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.UnbalancedStepDown.YD<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.UnbalancedStepUp.DD<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Validation.IEEETests.Test4NodesFeeder.UnbalancedStepUp.YD
    </td>
    <td valign=\"top\">Added a secondary grounding transformer to establish a ground reference
                       on the delta-connected transformer secondary.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2217\">IBPSA, issue 2217</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.DC.Sources</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.DC.Sources.WindTurbine
    </td>
    <td valign=\"top\">Changed the base class from
                       <code>Buildings.Electrical.Interfaces.PartialWindTurbine</code> to
                       <code>Buildings.Electrical.BaseClasses.WindTurbine.PartialWindTurbine</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4892\">Buildings, #4892</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.Transmission.Functions</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.Transmission.Functions.selectCable_low
    </td>
    <td valign=\"top\">Added the optional input <code>material</code> to support automatic
                       selection of low-voltage aluminum cables. The default value <code>Cu</code>
                       preserves the existing behavior.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.Transmission.LowVoltageCables</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.Transmission.LowVoltageCables.PvcAl120<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl120_ECM<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl150<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl16<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl16_ECM<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl25<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl25_ECM<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl35<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl35_ECM<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl50<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl70<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl70_ECM<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl75<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl95
    </td>
    <td valign=\"top\">Added ampacity values <code>Amp</code> based on IEC 60364-5-52
                       Table B.52.4, Method C.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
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
<tr><td colspan=\"2\"><b>Buildings.Fluid.AirFilters.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.AirFilters.BaseClasses.FlowCoefficientCorrection
    </td>
    <td valign=\"top\">Removed the upper bound <code>max=1</code> on <code>rat</code> and relaxed the
                       assertion on <code>b</code> to <code>b &gt;= 1</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.BaseClasses.FlowModels</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_dp<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.basicFlowFunction_m_flow<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLaw_dp<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLaw_m_flow
    </td>
    <td valign=\"top\">Updated the <code>inverse</code> annotation to use the exact inverse functions,
                       and set <code>Inline=false</code> on the power law functions so that OpenModelica
                       applies the <code>inverse</code> annotation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4798\">Buildings, #4798</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DXSystems.Cooling.BaseClasses.Functions</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.Functions.speedShift
    </td>
    <td valign=\"top\">Added optional input <code>includeOrigin</code> so that intensive quantities
                       such as <code>EIR</code> and <code>UAcp</code> are not interpolated toward
                       zero at zero compressor speed.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DXSystems.Cooling.WaterSource</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.WaterSource.VariableSpeed
    </td>
    <td valign=\"top\">Set default value <code>minSpeRat=datCoi.minSpeRat</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.BaseClasses.PartialCDU
    </td>
    <td valign=\"top\">Added the options <code>use_yPum_in</code> and <code>use_yVal_in</code> to drive the
                       pump speed and the valve position from an input instead of the internal controllers.
                       The default values keep the existing behavior.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4905\">Buildings, #4905</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Air</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Air.Rack_P
    </td>
    <td valign=\"top\">Added minimum fan speed parameter <code>yMin</code> for outlet temperature control.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.FanControllers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.FanControllers.OutletTemperature
    </td>
    <td valign=\"top\">Exposed parameters <code>yMin</code> and <code>xi_start</code> for the PI controller.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Hybrid.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Hybrid.BaseClasses.Air<br/>
                       Buildings.Fluid.DataCenters.Racks.Hybrid.BaseClasses.AirLiquid
    </td>
    <td valign=\"top\">Exposed minimum fan speed parameter <code>yMin</code> for outlet temperature control.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Liquid.Data</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Liquid.Data.Generic<br/>
                       Buildings.Fluid.DataCenters.Racks.Liquid.Data.OCP_1kW_OAM_PG25<br/>
                       Buildings.Fluid.DataCenters.Racks.Liquid.Data.OCP_1kW_OAM_Water
    </td>
    <td valign=\"top\">Added optional parameter <code>PColPla_nominal</code> to specify the nominal heat
                       flow rate of a single cold plate, and set <code>PColPla_nominal=1000</code> in the
                       1 kW Open Accelerator Module data records.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.TOUGH.BaseClasses.GroundResponse
    </td>
    <td valign=\"top\">Improved the python interface code to avoid permission error.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4783\">issue 4783</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.BaseClasses.HeatTransfer</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.BaseClasses.HeatTransfer.Cylindrical
    </td>
    <td valign=\"top\">Revised the radial discretization to use the Eskilson grid regardless of the
                       material heat capacity, added parameter <code>tMinEsk</code>, and added
                       assertions on parameter positivity, grid monotonicity, and steady-state
                       thermal resistance.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.BaseClasses.MassExchange
    </td>
    <td valign=\"top\">Added optional pressure input <code>p</code> controlled by
                       <code>use_p_in</code> so that the saturation humidity ratio can use actual air
                       pressure.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses.Characteristics</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses.Characteristics.fan<br/>
                       Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses.Characteristics.normalizedPower
    </td>
    <td valign=\"top\">Removed the upper bound <code>max=1</code> on <code>r_P</code> to allow fan
                       speeds and relative power above nominal.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.Examples.DryCoilCounterFlowPControl<br/>
                       Buildings.Fluid.HeatExchangers.Examples.DryCoilDiscretizedPControl<br/>
                       Buildings.Fluid.HeatExchangers.Examples.DryCoilEffectivenessNTUPControl<br/>
                       Buildings.Fluid.HeatExchangers.Examples.PlateHeatExchangerEffectivenessNTUPControl<br/>
                       Buildings.Fluid.HeatExchangers.Examples.WaterHeater_u<br/>
                       Buildings.Fluid.HeatExchangers.Examples.WetCoilCounterFlowPControl<br/>
                       Buildings.Fluid.HeatExchangers.Examples.WetCoilCounterFlowPIControlAutoTuning<br/>
                       Buildings.Fluid.HeatExchangers.Examples.WetCoilCounterFlowPIControlAutoTuningFailure<br/>
                       Buildings.Fluid.HeatExchangers.Examples.WetCoilDiscretizedPControl
    </td>
    <td valign=\"top\">Replaced deprecated controllers with
                       <code>Buildings.Controls.OBC.CDL.Reals.PID</code> and tuned control
                       parameters.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.Examples.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.Examples.BaseClasses.Heater
    </td>
    <td valign=\"top\">Replaced controller with <code>Buildings.Controls.OBC.CDL.Reals.PID</code> and
                       tuned the integral time.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.Data.EquationFitReversible.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.Data.EquationFitReversible.BaseClasses.HeatingCoolingData
    </td>
    <td valign=\"top\">Added default value of <i>283.15</i>&nbsp;K to <code>TRefLoa</code> and <code>TRefSou</code>,
                       and clarified their meaning in the documentation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses.EvaporatorCondenserWithCapacity
    </td>
    <td valign=\"top\">Disabled heat capacitor <code>heaCap</code> when <code>C &lt;= C_small</code>
                       or in steady-state mode and replaced it with an equivalent series thermal
                       conductance.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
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
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples.BaseClasses.Load
    </td>
    <td valign=\"top\">Disabled flow reversal on the air side of the coil and set the outlet air boundary
                       to the entering air composition, to avoid a solver failure at initialization.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4952\">Buildings, #4952</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Interfaces</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Interfaces.ConservationEquation
    </td>
    <td valign=\"top\">Corrected the species mass balance by adding the term
                       <code>-medium.Xi*der(m)</code> to account for the change in total fluid mass.
                       For typical HVAC applications, the change in results is small.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2168\">IBPSA, #2168</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Sensors</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.MassFraction<br/>
                       Buildings.Fluid.Sensors.MassFractionTwoPort
    </td>
    <td valign=\"top\">Extended species lookup across <code>1:Medium.nX</code> so that dependent
                       substances such as dry air can be measured when <code>Medium.reducedX</code>
                       is true.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.PPM
    </td>
    <td valign=\"top\">Removed <code>max=1</code> and <code>quantity=\"MassFraction\"</code> from the
                       molar mass ratio <code>MMBul/MM</code> so that trace gases lighter than air
                       are supported.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.SolarCollectors.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.SolarCollectors.BaseClasses.IAM
    </td>
    <td valign=\"top\">Removed the upper bound <code>max=1</code> on <code>incAngModDat</code> to
                       support evacuated tubular collectors with incidence angle modifiers greater
                       than unity.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Storage</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Storage.ExpansionVessel
    </td>
    <td valign=\"top\">Computed vessel pressure from the isothermal ideal gas law to allow
                       multiple vessels per loop. Added parameters <code>VTot</code> and
                       <code>pMax</code> and outputs <code>VLiq</code>, <code>m</code>, and
                       <code>T</code>. Fixed enthalpy initialization and trace substance
                       balance.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2220\">IBPSA, issue 2220</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Templates.Components.Loads</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Templates.Components.Loads.Load
    </td>
    <td valign=\"top\">Disabled flow reversal on the air side of the coil and set the outlet air boundary
                       to the entering air composition, to avoid a solver failure at initialization.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4952\">Buildings, #4952</a>.
    </td>
</tr>
</table>
<!-- Non-backward compatible changes to existing components -->
<p>
The following <b style=\"color:blue\">existing components</b>
have been <b style=\"color:blue\">improved</b> in a
<b style=\"color:blue\">non-backward compatible</b> way:
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr><td colspan=\"2\"><b>Buildings.Electrical.Interfaces</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.Interfaces.PartialWindTurbine<br/>
                       Buildings.Electrical.Interfaces.PartialWindTurbineBase
    </td>
    <td valign=\"top\">Removed the duplicate partial wind turbine classes in favor of
                       <code>Buildings.Electrical.BaseClasses.WindTurbine.PartialWindTurbine</code>
                       and <code>Buildings.Electrical.BaseClasses.WindTurbine.PartialWindTurbineBase</code>.
                       This change is not backward compatible, and a conversion script is provided.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4892\">Buildings, #4892</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.PhaseSystems</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.PhaseSystems.ThreePhase_d<br/>
                       Buildings.Electrical.PhaseSystems.ThreePhase_dq<br/>
                       Buildings.Electrical.PhaseSystems.ThreePhase_dq0
    </td>
    <td valign=\"top\">Aligned <code>phaseVoltages</code>, <code>systemVoltage</code>, and
                       <code>activePower</code> with the power-invariant Park transformation
                       convention, and passed the full three-element voltage vector to
                       <code>j</code> in <code>ThreePhase_dq0.phasePowers_vi</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4891\">Buildings, #4891</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Actuators.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Actuators.BaseClasses.PartialDamperExponential
    </td>
    <td valign=\"top\">Set <code>final n=2</code> on the inherited flow exponent <code>n</code> so
                       that non-quadratic exponents cannot be specified and ignored by the
                       exponential damper equations.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
 <tr><td colspan=\"2\"><b>Buildings.Fluid.Boilers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Boilers.BoilerPolynomial<br/>
                       Buildings.Fluid.Boilers.BoilerTable
    </td>
    <td valign=\"top\">Corrected calculation of heat loss.
                       This change requires the <code>heatPort</code> to be connected; otherwise
                       the translation stops with an error message. Besides this change,
                       the model is backward compatible.<br/>
                       This is for <a href=\"https://www.github.com/lbl-srg/modelica-buildings/issues/4475\">issue #4475</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.CDUs.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.BaseClasses.PartialCDU
    </td>
    <td valign=\"top\">Removed the unused parameters <code>computeFlowResistancePla</code> and
                       <code>computeFlowResistanceRac</code>.
                       This change is not backward compatible, and a conversion script is provided.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.CDU_epsNTU
    </td>
    <td valign=\"top\">Removed the inherited unused parameters <code>computeFlowResistancePla</code> and
                       <code>computeFlowResistanceRac</code>.
                       This change is not backward compatible, and a conversion script is provided.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Hybrid.Data.AirRearDoorHexActive</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Hybrid.Data.AirRearDoorHexActive.Generic
    </td>
    <td valign=\"top\">Corrected <code>constrainedby</code> clause for <code>reaDooHex</code>
                       from <code>Data.Passive.Generic</code> to <code>Data.Active.Generic</code>
                       so that access to <code>PFan_nominal</code> and <code>eta_nominal</code>
                       is covered by the constraining type.
                       Models that redeclared <code>reaDooHex</code> with a type extending only
                       <code>Passive.Generic</code> need to update the redeclaration.
                       This is for
                       <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4926\">Buildings, #4926</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.RearDoorHeatExchangers.Data.Active</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.RearDoorHeatExchangers.Data.Active.Generic
    </td>
    <td valign=\"top\">Removed the inherited unused parameters <code>cpCoo_nominal</code> and
                       <code>cpAir_nominal</code>.
                       This change is not backward compatible, and a conversion script is provided.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.RearDoorHeatExchangers.Data.Passive</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.RearDoorHeatExchangers.Data.Passive.Generic
    </td>
    <td valign=\"top\">Removed the unused parameters <code>cpCoo_nominal</code> and
                       <code>cpAir_nominal</code>.
                       This change is not backward compatible, and a conversion script is provided.
    </td>
</tr>
</table>
<!-- Errors that have been fixed -->
<p>
The following <b style=\"color:red\">critical errors</b> have been fixed (i.e., errors
that can lead to wrong simulation results):
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Discrete</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Discrete.FirstOrderHold
    </td>
    <td valign=\"top\">Corrected detection of <code>firstTrigger</code> when the simulation start
                       time is not an integer multiple of <code>samplePeriod</code>, initialized
                       <code>pre_uSample</code> on the first sample, and updated the documentation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Integers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Integers.Stage
    </td>
    <td valign=\"top\">Corrected <code>upperThreshold</code>, <code>lowerThreshold</code>,
                       <code>checkUpper</code>, and <code>checkLower</code> to prevent lockup
                       and spurious hold-timer resets at boundary stages.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Integers.Sources</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable
    </td>
    <td valign=\"top\">Corrected the last time stamp assertion to check <code>timeStamps[end]</code>
                       instead of <code>table[1,end]</code>, and aligned <code>getIndex</code> with
                       <code>t0</code> and periodic boundaries.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Logical</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Logical.Proof
    </td>
    <td valign=\"top\">Changed <code>cheDif</code> from logical <code>Or</code> to logical
                       <code>And</code>, enforced <code>max(feedbackDelay, debounce)</code> with
                       <code>delayOnInit=true</code> on the feedback delay timers, updated latch
                       clearing logic for fault transitions, and revised the documentation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Logical.Timer
    </td>
    <td valign=\"top\">Initialized <code>pre(passed)</code> to require <code>u</code> to be
                       <code>true</code> when <code>t &le; 0</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Logical.TimerAccumulating
    </td>
    <td valign=\"top\">Required <code>u</code> to be <code>true</code> for <code>passed</code> at
                       initialization and reset when <code>t &le; 0</code>, and replaced
                       <code>pre(y)</code> with discrete-time variables in <code>yAcc</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Psychrometrics</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Psychrometrics.DewPoint_TDryBulPhi
    </td>
    <td valign=\"top\">Regularized water vapor pressure <code>p_w</code> using <code>smoothMax</code>
                       to prevent a domain error at <code>phi = 0</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Reals</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Reals.Derivative
    </td>
    <td valign=\"top\">Used <code>T_nonZero</code> instead of <code>T</code> in the initial equation
                       for state <code>x</code>, set <code>min=0</code> on input <code>T</code>, and
                       increased the lower bound of <code>T_nonZero</code> to <code>1e-9</code>&nbsp;s
                       to avoid floating-point cancellation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Reals.Ramp
    </td>
    <td valign=\"top\">Removed <code>reinit</code> of <code>y_internal</code> when <code>active</code>
                       becomes <code>true</code> so simultaneous input steps are rate-limited.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Utilities</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Utilities.SunRiseSet
    </td>
    <td valign=\"top\">Anchored solar declination and event search in <code>computeSunRise</code> and
                       <code>computeSunSet</code> to local solar midnight and solar noon with strict
                       future-time filtering.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.OnePhase.Lines</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.OnePhase.Lines.Line
    </td>
    <td valign=\"top\">Passed the single-conductor resistance <code>R</code> and inductance
                       <code>L</code> directly to <code>line</code> instead of dividing by three.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4891\">Buildings, #4891</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.Line<br/>
                       Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.Line_N
    </td>
    <td valign=\"top\">Passed the single-conductor resistance <code>R</code> and inductance
                       <code>L</code> directly to each phase and neutral conductor instead
                       of dividing by three.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4891\">Buildings, #4891</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.ThreePhasesUnbalanced.Lines.TwoPortInductance_N
    </td>
    <td valign=\"top\">Assigned <code>Ln</code> instead of <code>L/3</code> to the neutral
                       conductor inductance <code>phase4</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4890\">Buildings, #4890</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.Transmission.Functions</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.Transmission.Functions.selectCable_med
    </td>
    <td valign=\"top\">Selected the largest cable <code>Al1500</code> instead of the smallest
                       cable <code>Al10</code> when the nominal current exceeds
                       <code>Al1500.Amp</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.Transmission.LowVoltageCables</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.Transmission.LowVoltageCables.PvcAl16
    </td>
    <td valign=\"top\">Set the characteristic resistance <code>RCha</code> to the IEC 60228
                       value at 20 &deg;C of <i>1.91 &times; 10<sup>-3</sup></i> &Omega;/m
                       instead of the ECM value.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Actuators.Dampers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Actuators.Dampers.MixingBoxMinimumFlow
    </td>
    <td valign=\"top\">Propagated <code>yOutMin_start</code> to <code>actPosOutMin.y_start</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.AirFilters</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.AirFilters.Empirical
    </td>
    <td valign=\"top\">Propagated <code>allowFlowReversal</code> to <code>masTra</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.AirFilters.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.AirFilters.BaseClasses.MassTransfer
    </td>
    <td valign=\"top\">Corrected transposed loop bounds in indicator matrix <code>s</code>,
                       multiplied captured contaminant rate <code>mCon_flow</code> by the air mass
                       flow rate, indexed medium concentration by medium index <code>i</code>, and
                       corrected the reverse-flow outlet concentration.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.AirFilters.BaseClasses.PressureDropWithVaryingFlowCoefficient
    </td>
    <td valign=\"top\">Replaced <code>rho_default</code> with <code>rho</code> in the mass flow rate
                       equations so that the actual medium density is used when
                       <code>useDefaultProperties=false</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.CHPs</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.ThermalElectricalFollowing
    </td>
    <td valign=\"top\">Connected unclamped power demand <code>swi.y</code> to <code>hys.u</code> so
                       that the plant can shut off when demand drops to zero, connected
                       <code>fil.PEle</code> to <code>opeMod.PEle</code>, and passed fluid mass
                       fractions in <code>TWatIn</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.CHPs.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.BaseClasses.Controller
    </td>
    <td valign=\"top\">Prevented deadlock in <code>cooDow</code> when
                       <code>coolDownOptional=false</code> and <code>goSig</code> becomes true before
                       cool-down completes.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.BaseClasses.EnergyConversion
    </td>
    <td valign=\"top\">Set combustion air mass flow rate <code>mAir_flow</code> to zero when the
                       engine is not in warm-up or normal mode.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.BaseClasses.EnergyConversionWarmUp
    </td>
    <td valign=\"top\">Computed warm-up electrical power using the non-negative engine temperature
                       rise above room temperature capped at <code>PEleMax</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.BaseClasses.WarmUpLeaving
    </td>
    <td valign=\"top\">Gated the temperature-based warm-up exit signal and power hysteresis by
                       <code>actWarUp</code> so that subsequent warm-up cycles are not skipped.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.CHPs.OrganicRankine</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.OrganicRankine.ConstantEvaporation
    </td>
    <td valign=\"top\">Removed the duplicate <code>mWor_flow_min</code> offset from the default
                       binding of <code>mWor_flow_hysteresis</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.OrganicRankine.Cycle
    </td>
    <td valign=\"top\">Removed the duplicate <code>mWor_flow_min</code> offset from the default value
                       of <code>mWor_flow_hysteresis</code> and added <code>start=false</code> to
                       <code>on_actual</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.CHPs.OrganicRankine.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.OrganicRankine.BaseClasses.FixedEvaporating
    </td>
    <td valign=\"top\">Changed the conditional branch guard from <code>ena</code> to
                       <code>on_actual</code> to avoid singular zero-flow temperature equations when
                       <code>ena=true</code> and the mass flow rate is zero.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.CHPs.OrganicRankine.BaseClasses.InterpolateStates
    </td>
    <td valign=\"top\">Corrected the wet-cycle expander inlet enthalpy calculation to use the
                       expander isentropic efficiency definition, eliminating the discontinuity at
                       <code>h_reg=0</code> and spurious superheat in dry cycles.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Chillers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.Carnot_TEva
    </td>
    <td valign=\"top\">Propagated condenser and evaporator flow exponents <code>n1</code> and
                       <code>n2</code> to <code>con</code> and <code>eva</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Chillers.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.BaseClasses.PartialCarnot_y
    </td>
    <td valign=\"top\">Propagated condenser and evaporator flow exponents <code>n1</code> and
                       <code>n2</code> to <code>con</code> and <code>eva</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.BaseClasses.PartialElectric
    </td>
    <td valign=\"top\">Passed entering fluid mass fractions to <code>TEvaEnt</code> and
                       <code>hSet</code>, and gated the chiller thermal load to zero when the
                       heat-sink or heat-source mass flow rate is zero.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Chillers.ModularReversible</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.ModularReversible.CarnotWithLosses
    </td>
    <td valign=\"top\">Swapped nominal approach temperatures <code>TAppCon_nominal</code> and
                       <code>TAppEva_nominal</code> in <code>RefrigerantCycleChillerHeating</code>
                       for reversed heating-mode operation, included the
                       <code>1/(2*Modelica.Constants.pi)</code> factor in
                       <code>refIneFreConst</code>, and propagated <code>nthOrd</code> and
                       <code>initType</code> to <code>VariableOrder</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.ModularReversible.LargeScaleWaterToWater
    </td>
    <td valign=\"top\">Propagated <code>mCon_flow_nominal</code> and <code>mEva_flow_nominal</code>
                       to <code>TableData2D</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.ModularReversible.Modular
    </td>
    <td valign=\"top\">Swapped specific heat capacities <code>cpCon</code> and <code>cpEva</code> in
                       <code>RefrigerantCycleChillerHeating</code> to match the reversed fluid
                       streams during heating mode.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Chillers.ModularReversible.Controls.Safety</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.ModularReversible.Controls.Safety.OperationalEnvelope
    </td>
    <td valign=\"top\">Swapped Boolean flags <code>use_TEvaOutHea</code> and
                       <code>use_TConOutHea</code> in the heating-mode envelope check so that each
                       flag controls its corresponding heat exchanger.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Chillers.ModularReversible.Data.TableData2D.EN14511</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.ModularReversible.Data.TableData2D.EN14511.SingleSplitRXM20R
    </td>
    <td valign=\"top\">Added the missing <i>293.15</i>&nbsp;K and <i>305.15</i>&nbsp;K header columns
                       to make the 2D table matrices rectangular and corrected the sign of the
                       <i>-1910</i>&nbsp;W cooling capacity entry.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Chillers.ModularReversible.Data.TableData2D.EN14511.Vitocal251A08
    </td>
    <td valign=\"top\">Corrected the nominal condenser air mass flow rate
                       <code>mCon_flow_nominal</code> to multiply volumetric air flow rate by air
                       density instead of dividing by it.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DXSystems.Cooling.AirSource</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.AirSource.VariableSpeed
    </td>
    <td valign=\"top\">Set default value <code>minSpeRat=datCoi.minSpeRat</code> and bounded
                       hysteresis thresholds above zero so that the coil switches off at zero speed.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DXSystems.Cooling.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.CapacityWaterCooled
    </td>
    <td valign=\"top\">Checked <code>EIRFunFFCon</code> instead of <code>EIRFunFF</code> during
                       initialization and evaluated <code>corFacCon</code> from unclamped condenser
                       flow.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.DXCooling
    </td>
    <td valign=\"top\">Evaluated dry coil capacity and EIR curves at the incipient condensation
                       wet-bulb temperature corresponding to <code>TEvaIn</code> and
                       <code>wetCoi.XADP</code> instead of the dry-bulb temperature.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.Evaporation
    </td>
    <td valign=\"top\">Computed the nominal entering dry-bulb temperature from
                       <code>nomVal.TEvaIn_nominal</code> and <code>nomVal.phiIn_nominal</code>, and
                       corrected the exponent of <code>nomVal.m_flow_nominal</code> in
                       <code>K2</code> from <i>-0.2</i> to <i>0.2</i>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.PartialCapacity
    </td>
    <td valign=\"top\">Removed the <code>max=0</code> attribute on <code>Q_flow</code> for
                       compatibility with heating coils and evaluated <code>corFac</code> using the
                       actual mass flow fraction so that capacity reaches zero at zero flow.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.PartialCoilCondition<br/>
                       Buildings.Fluid.DXSystems.Cooling.BaseClasses.PartialSurfaceCondition<br/>
                       Buildings.Fluid.DXSystems.Cooling.BaseClasses.SpeedShift
    </td>
    <td valign=\"top\">Omitted the origin when interpolating <code>EIR</code> and <code>UAcp</code>
                       across compressor speeds, set output <code>y=0</code> when
                       <code>stage == 0</code> for variable-speed coils, and removed the unphysical
                       upper bound on <code>delta_h</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.PartialDXCoolingCoil
    </td>
    <td valign=\"top\">Connected control volume temperature <code>TVol.T</code> instead of inlet
                       temperature <code>T.y</code> to <code>watVapEva.TEvaOut</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.PartialWaterCooledDXCoil
    </td>
    <td valign=\"top\">Passed <code>inStream(portCon_a.Xi_outflow)</code> when computing
                       <code>TConEnt</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.BaseClasses.UACp
    </td>
    <td valign=\"top\">Computed the nominal entering dry-bulb temperature from the nominal wet-bulb
                       temperature <code>per.TEvaIn_nominal</code> and relative humidity
                       <code>per.phiIn_nominal</code> instead of treating
                       <code>per.TEvaIn_nominal</code> as a dry-bulb temperature.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DXSystems.Heating.AirSource.Data.Generic.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Heating.AirSource.Data.Generic.BaseClasses.NominalValues
    </td>
    <td valign=\"top\">Updated default values of <code>TEvaIn_nominal</code> and
                       <code>TConIn_nominal</code> to standard AHRI heating rating conditions instead
                       of cooling rating conditions.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DXSystems.Heating.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Heating.BaseClasses.CoilDefrostTimeCalculations
    </td>
    <td valign=\"top\">Converted the saturated coil humidity mass fraction from a total-air basis to
                       a dry-air basis when computing <code>delta_XCoilOut</code> and added
                       atmospheric pressure parameter <code>pAtm</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Heating.BaseClasses.DefrostCapacity
    </td>
    <td valign=\"top\">Used rated heating capacity instead of operating capacity in reverse-cycle
                       defrost correlations for <code>QDef_flow</code> and <code>PDef</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Heating.BaseClasses.PartialDXHeatingCoil
    </td>
    <td valign=\"top\">Corrected the multi-stage capacity assertion sign for positive heating
                       capacities and replaced the invalid initial parameter assignment
                       <code>pAtm := port_a.p</code> with
                       <code>datCoi.sta[nSta].nomVal.p_nominal</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Data.Fuels</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Data.Fuels.NaturalGasHigherHeatingValue<br/>
                       Buildings.Fluid.Data.Fuels.NaturalGasLowerHeatingValue
    </td>
    <td valign=\"top\">Corrected <code>mCO2</code> from the volumetric value <i>2.23</i> to the
                       mass-based value <i>2.75</i>&nbsp;kg/kg.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.VertivLiebertXDU1350
    </td>
    <td valign=\"top\">Corrected the nominal mass flow rates (<code>mRac_flow_nominal</code> and <code>mPla_flow_nominal</code>),
                       the nominal external pump head and pump head curve (<code>dpPumpExt_nominal</code> and <code>pumpExtHead</code>),
                       and the rack-side filter design pressure drop (<code>dpFilRac_nominal</code>)
                       to match the manufacturer data sheet.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4872\">Buildings, #4872</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.CDUs.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.BaseClasses.PartialCDU
    </td>
    <td valign=\"top\">Propagated <code>mPla_flow_small</code> and <code>mRac_flow_small</code> to <code>hex</code>,
                       propagated <code>from_dpRac</code>, <code>linearizeFlowResistanceRac</code>, and
                       <code>dat.deltaMRac</code> to <code>fil</code>, aligned controller initial integrator states
                       with <code>yVal_start</code> and <code>yPum_start</code>, set <code>senTemRacSup.tau=0</code>,
                       and enforced strict monotonicity in <code>pumpDP_isMonotonicDecreasing</code>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.Generic_2MW
    </td>
    <td valign=\"top\">Corrected the sign of <code>Q_flow_nominal</code>, added default values for
                       nominal parameters and media, and updated <code>pumpExtHead</code> so that the
                       total pump head curve decreases monotonically with flow rate.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4926\">Buildings, #4926</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.Generic_epsNTU<br/>
                       Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.GoogleProjectDeschutes_2MW<br/>
                       Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.VertivLiebertXDU1350
    </td>
    <td valign=\"top\">Evaluated plant-side fluid properties at <code>TPlaIn_nominal</code> instead of
                       <code>TRacOut_nominal</code> in <code>Generic_epsNTU</code>, and updated nominal temperatures,
                       mass flow rates, primary and secondary heat exchanger and filter pressure drops,
                       external pump head curves, and pump efficiencies in <code>GoogleProjectDeschutes_2MW</code>
                       and <code>VertivLiebertXDU1350</code> to match the published specifications.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4926\">Buildings, #4926</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.density_TX_a<br/>
                       Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.dynamicViscosity_TX_a<br/>
                       Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.prandtlNumber_TX_a<br/>
                       Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.specificHeatCapacityCp_TX_a<br/>
                       Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.thermalConductivity_TX_a
    </td>
    <td valign=\"top\">Ignored the glycol mass fraction <code>X_a</code> when <code>medium</code> is set to water.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.BaseClasses.Fan
    </td>
    <td valign=\"top\">Set <code>per.peak.eta=eta_nominal</code> so that <code>eta_nominal</code> sets the peak
                       combined fan and motor efficiency instead of defaulting to <i>0.7</i>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Hybrid</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Hybrid.AirLiquidRearDoorHexActive<br/>
                       Buildings.Fluid.DataCenters.Racks.Hybrid.AirRearDoorHexActive
    </td>
    <td valign=\"top\">Propagated <code>dat.reaDooHex.PFan_nominal</code> and <code>dat.reaDooHex.eta_nominal</code>
                       to <code>reaDooHex</code>, and exposed <code>energyDynamicsReaDooHex</code>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Hybrid.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Hybrid.BaseClasses.AirLiquid
    </td>
    <td valign=\"top\">Computed <code>nColPla</code> using <code>dat.liq.PColPla_nominal</code> when positive and
                       <code>MediumLiq</code> density instead of a hardcoded water density.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Liquid</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Liquid.ColdPlateR_P
    </td>
    <td valign=\"top\">Propagated <code>linearized</code> and <code>dat.deltaM</code> to <code>preDro</code>,
                       and computed <code>nColPla</code> from <code>dat.PColPla_nominal</code> when positive.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Liquid.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Liquid.BaseClasses.CaseTemperature
    </td>
    <td valign=\"top\">Scaled <code>deltaX</code> in <code>smoothMax</code> by <code>V_flow_small</code> instead of
                       <code>delta</code> to avoid distorting the thermal resistance <code>R</code> at operating flow
                       rates and to avoid a division-by-zero singularity near zero flow, and corrected
                       <code>relErrR</code> to compute the relative error instead of the ratio.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.RearDoorHeatExchangers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.RearDoorHeatExchangers.Active
    </td>
    <td valign=\"top\">Set <code>senTAirReaDooHexOut.tau=0</code> to avoid an unintended dynamic state in
                       steady-state mode.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.RearDoorHeatExchangers.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.RearDoorHeatExchangers.BaseClasses.PartialRearDoorHeatExchanger
    </td>
    <td valign=\"top\">Set <code>senTAirReaDooHexIn.tau=0</code> to avoid an unintended dynamic state in
                       steady-state mode, and added mass flow rate bounds on the fluid ports when flow reversal
                       is disabled.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.FMI.Adaptors</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FMI.Adaptors.Inlet
    </td>
    <td valign=\"top\">Passed <code>Medium.X_default</code> instead of <code>zeros(Medium.nX)</code>
                       to <code>Medium.specificEnthalpy_pTX</code> when <code>Medium.nXi == 0</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FMI.Adaptors.ThermalZone
    </td>
    <td valign=\"top\">Indexed <code>ports[i]</code> instead of hardcoding <code>ports[1]</code> in
                       <code>XiSup</code> and <code>CSup</code> so that each port receives its own
                       supply species and trace-substance concentrations.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.FMI.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FMI.BaseClasses.hOut_toT
    </td>
    <td valign=\"top\">Constructed the full composition vector <code>X</code> from
                       <code>Xi_internal</code> when <code>Medium.reducedX</code> is true before
                       calling <code>Medium.temperature_phX</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.FixedResistances</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.CheckValve
    </td>
    <td valign=\"top\">Subtracted the fixed series pressure drop from <code>dp</code> before
                       comparing against <code>dpValve_closing</code> when
                       <code>dpFixed_nominal &gt; 0</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.PlugFlowPipe
    </td>
    <td valign=\"top\">Propagated flow exponent <code>n</code> when redeclaring hydraulic resistance
                       <code>res</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.PressureDrop<br/>
                       Buildings.Fluid.BaseClasses.FlowModels.powerLawData
    </td>
    <td valign=\"top\">Corrected the pressure difference where the flow becomes turbulent
                       for flow exponents <code>1 &lt; n &lt; 2</code>.
                       <code>powerLaw_dp</code>, which is used with <code>from_dp=true</code>
                       and as the inverse of <code>powerLaw_m_flow</code>, applied the regularization for
                       <code>abs(m_flow) &lt; k^(1-1/n)*m_flow_turbulent</code>
                       rather than for <code>abs(m_flow) &lt; m_flow_turbulent</code>.<br/>
                       This is for <a href=\"https://www.github.com/lbl-srg/modelica-buildings/issues/4800\">issue #4800</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.FixedResistances.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.BaseClasses.Pipe
    </td>
    <td valign=\"top\">Propagated <code>deltaM</code> to <code>preDro</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.BaseClasses.PlugFlow
    </td>
    <td valign=\"top\">Initialized <code>spatialDistribution</code> for <code>Xi</code> with
                       <code>Medium.X_default[i]</code> instead of hardcoded <i>0.01</i>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.BaseClasses.PlugFlowPipe
    </td>
    <td valign=\"top\">Initialized inlet mixing volume <code>vol_a</code> to <code>T_start_in</code>
                       instead of <code>T_start_out</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.FixedResistances.BuriedPipes</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.BuriedPipes.PipeGroundCoupling
    </td>
    <td valign=\"top\">Divided the cylinder segment length by <code>nSeg</code> in
                       <code>groActLay</code> and corrected the dialog enable annotation on
                       <code>steadyStateInitial</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Aquifer</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Aquifer.MultiWell
    </td>
    <td valign=\"top\">Passed wellbore diameter <code>2*rWB</code> instead of radius <code>rWB</code>
                       to <code>pressureLoss_m_flow</code>, corrected the doublet factor in
                       <code>dpAquifer_nominal</code>, guarded radial grid spacing for uniform
                       spacing, and used <code>Modelica.Constants.pi</code> instead of <i>3.14</i> in
                       shell capacities and water volumes.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.BaseClasses.PartialBorefield
    </td>
    <td valign=\"top\">Added borehole burial depth <code>borFieDat.conDat.dBor</code> to segment
                       depth <code>z</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.OneUTube<br/>
                       Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.TwoUTube
    </td>
    <td valign=\"top\">Guarded the nominal pressure drop with <code>computeFlowResistance</code> so
                       that setting <code>computeFlowResistance=false</code> disables hydraulic
                       friction.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.BaseClasses.InternalHEXTwoUTube
    </td>
    <td valign=\"top\">Evaluated pipe 4 convective thermal resistance <code>RVol4</code> using
                       <code>m4_flow</code> instead of <code>m1_flow</code> and enforced the
                       non-overlap shank-spacing assertion <code>xC &gt; sqrt(2)*rTub</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.BaseClasses.Functions</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.BaseClasses.Functions.internalResistancesTwoUTube
    </td>
    <td valign=\"top\">Corrected double U-tube internal thermal resistance <code>Ra</code> to use
                       opposite-pipe resistance <code>R[1, 2]</code> with symmetry factor <i>1/2</i>,
                       and subtracted convective pipe resistance <code>RConv</code> when computing
                       <code>Rar1</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.BaseClasses.Functions.multipoleFluidTemperature<br/>
                       Buildings.Fluid.Geothermal.Borefields.BaseClasses.Boreholes.BaseClasses.Functions.multipoleThermalResistances
    </td>
    <td valign=\"top\">Used absolute differences in the multipole convergence norm and subtracted
                       borehole wall temperature <code>TBor</code> when computing thermal resistances
                       <code>R</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.BaseClasses.HeatTransfer.LoadAggregation</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.BaseClasses.HeatTransfer.LoadAggregation.temperatureResponseMatrix
    </td>
    <td valign=\"top\">Included soil thermal conductivity <code>kSoi</code> in the cached matrix hash
                       key so that cached step responses are invalidated when <code>kSoi</code>
                       changes at constant thermal diffusivity <code>aSoi</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.BaseClasses.HeatTransfer.ThermalResponseFactors</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.BaseClasses.HeatTransfer.ThermalResponseFactors.cylindricalHeatSource
    </td>
    <td valign=\"top\">Replaced the fixed upper integration cutoff with a transformed full-range
                       quadrature and asymptotic tail correction to eliminate short-time truncation
                       error and negative <code>G</code> values.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.Data.Soil</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.Data.Soil.Template
    </td>
    <td valign=\"top\">Applied the <code>steadyState</code> flag to set effective soil volumetric
                       heat capacity to zero in steady-state mode.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.TOUGH.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.TOUGH.BaseClasses.PartialBorefield
    </td>
    <td valign=\"top\">Added burial depth <code>borFieDat.conDat.dBor</code> to segment depth
                       <code>z</code>, oriented <code>masFloDiv</code> in the design flow direction,
                       and propagated <code>allowFlowReversal</code> to <code>masFloDiv</code> and
                       <code>masFloMul</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.TOUGH.BaseClasses.Real_Real
    </td>
    <td valign=\"top\">Checked <code>time &gt; startTime</code> instead of <code>time &gt; 0</code>
                       when computing interval integrals and averages.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Borefields.TOUGH.BaseClasses.Boreholes</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Borefields.TOUGH.BaseClasses.Boreholes.OneUTube
    </td>
    <td valign=\"top\">Set <code>dp1_nominal</code> to zero when <code>computeFlowResistance</code>
                       is false.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Boreholes</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Boreholes.UTube
    </td>
    <td valign=\"top\">Computed default <code>TFil_start</code> from <code>TFil0_start</code> and
                       propagated <code>TFil_start</code> and <code>n</code> to <code>borHol</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Geothermal.Boreholes.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Boreholes.BaseClasses.BoreholeSegment
    </td>
    <td valign=\"top\">Propagated flow exponent <code>n</code> to <code>pipFil</code> and gated
                       <code>dp1_nominal</code> by <code>computeFlowResistance</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Boreholes.BaseClasses.HexInternalElement
    </td>
    <td valign=\"top\">Corrected swapped fluid volume parameters on <code>vol1</code> and
                       <code>vol2</code>, passed parameter <code>kSoi</code> to
                       <code>singleUTubeResistances</code>, and removed grout heat capacitors in
                       steady-state mode.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Boreholes.BaseClasses.powerSeries
    </td>
    <td valign=\"top\">Computed power series terms iteratively in floating-point arithmetic to avoid
                       integer factorial overflow for <code>N &gt;= 13</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Geothermal.Boreholes.BaseClasses.singleUTubeResistances
    </td>
    <td valign=\"top\">Multiplied <code>RCondPipe</code> by <code>hSeg</code> so that
                       <code>beta</code> is dimensionless, used outer pipe radius
                       <code>rTub + eTub</code> in <code>Ra_LS</code> and <code>Ra</code>, and
                       corrected the first-order multipole numerator in <code>Ra</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.DryCoilCounterFlow
    </td>
    <td valign=\"top\">Divided <code>tau2</code> by <code>nEle</code>, removed duplicate division of
                       <code>tau_m</code> by <code>nEle</code>, propagated flow resistance parameters
                       to <code>ele</code>, and used <code>allowFlowReversal2</code> in
                       <code>THA2</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.DryCoilDiscretized
    </td>
    <td valign=\"top\">Removed duplicate division of <code>m1_flow_nominal</code> and
                       <code>m2_flow_nominal</code> on <code>hexReg</code>, divided <code>tau1</code>
                       and <code>tau2</code> by <code>nReg</code>, routed air registers in
                       counterflow order, supported odd <code>nReg</code>, used
                       <code>allowFlowReversal2</code> in <code>THA2</code>, and changed
                       <code>airSideTemperatureDependent</code> to a parameter.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.WetCoilEffectivenessNTU
    </td>
    <td valign=\"top\">Tested signed mass flow rates instead of heat capacity rates when switching
                       between counterflow and parallel-flow regimes, propagated hydraulic resistance
                       parameters to <code>heaCoo</code> and <code>heaCooHum_u</code>, and redeclared
                       media and flow configuration consistently on <code>UAFroRated</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.ActiveBeams.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.ActiveBeams.BaseClasses.Convector
    </td>
    <td valign=\"top\">Updated entering water temperature sensor <code>senTem</code> to account for
                       reverse water flow and added a sign-consistency assertion between
                       <code>per.dT_nominal</code> and <code>per.Q_flow_nominal</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.BaseClasses.CoilRegister
    </td>
    <td valign=\"top\">Applied <code>dp1_nominal</code> only to the first pipe segment along each
                       parallel pipe instead of every segment in series, and added parameters
                       <code>m1_flow_small</code> and <code>m2_flow_small</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.BaseClasses.DuctManifoldFixedResistance<br/>
                       Buildings.Fluid.HeatExchangers.BaseClasses.PipeManifoldFixedResistance
    </td>
    <td valign=\"top\">Computed the transition mass flow fraction from <code>dh</code> and
                       <code>ReC</code> when <code>use_dh=true</code> and propagated
                       <code>allowFlowReversal</code> to <code>fixRes</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.BaseClasses.HANaturalCylinder
    </td>
    <td valign=\"top\">Used <code>abs(Ra)</code> so that downward natural convection
                       (<code>TSur &lt; TFlu</code>) is computed correctly.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.BaseClasses.HexElementLatent
    </td>
    <td valign=\"top\">Connected control volume pressure <code>vol2.p</code> to
                       <code>masExc.p</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.BaseClasses.WetCoilDryWetRegime
    </td>
    <td valign=\"top\">Removed the duplicate <code>Qfac</code> factor in <code>mCon_flow</code> so
                       that condensation scales linearly with <code>Qfac</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.CoolingTowers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.CoolingTowers.DryCooler<br/>
                       Buildings.Fluid.HeatExchangers.CoolingTowers.Merkel
    </td>
    <td valign=\"top\">Evaluated specific heat capacity in <code>m_flow_nominal</code> at
                       <code>dat.TCooIn_nominal</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.CoolingTowers.FixedApproach
    </td>
    <td valign=\"top\">Used inlet fluid composition in <code>QWat_flow</code> and gated heat transfer
                       against reverse flow.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.CoolingTowers.YorkCalc
    </td>
    <td valign=\"top\">Evaluated nominal specific heat capacity at <code>dat.TCooIn_nominal</code>,
                       used inlet fluid composition in <code>QWat_flow</code>, gated
                       <code>QWat_flow</code> against reverse flow, and changed <code>FRWat</code>
                       and <code>FRAir</code> from <code>MassFraction</code> to <code>Real</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses.DryCooler<br/>
                       Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses.DryCoolerUA
    </td>
    <td valign=\"top\">Spliced air mass flow rate between forced-convection and free-convection flow
                       around <code>yMin</code> and avoided double-scaling <code>UA</code> by
                       <code>dat.fraFreCon</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.RadiantSlabs</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.RadiantSlabs.ParallelCircuitsSlab
    </td>
    <td valign=\"top\">Propagated <code>n</code> to <code>sla</code>, propagated
                       <code>allowFlowReversal</code> to <code>masFloMul_a</code> and
                       <code>masFloMul_b</code>, and oriented <code>masFloMul_a</code> in the design
                       flow direction with <code>k=1/nCir</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.Radiators</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.Radiators.RadiatorEN442_2
    </td>
    <td valign=\"top\">Added parentheses around temperature differences in <code>UAEle</code> so that
                       conductance remains positive in cooling mode, and removed the erroneous
                       binding of radiator thermal exponent <code>n</code> to hydraulic resistance
                       exponent <code>res.n</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.Carnot_TCon
    </td>
    <td valign=\"top\">Propagated flow exponents <code>n1</code> and <code>n2</code> to condenser
                       <code>con</code> and evaporator <code>eva</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.EquationFitReversible
    </td>
    <td valign=\"top\">Set <code>Q_flow_set</code> to zero at zero or reverse load flow.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.BaseClasses.EquationFitReversible
    </td>
    <td valign=\"top\">Bounded <code>QRel_flow</code> and <code>PRel</code> above zero, preserved the sign of
                       <code>QLoa_flow</code> in each operating mode, and gated capacity to zero when either
                       fluid stream has zero or reverse flow.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.BaseClasses.PartialWaterToWater
    </td>
    <td valign=\"top\">Propagated flow exponents <code>n1</code> and <code>n2</code> to condenser
                       <code>con</code> and evaporator <code>eva</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.Compressors.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.Compressors.BaseClasses.TemperatureProtection
    </td>
    <td valign=\"top\">Set <code>pre_y_start=true</code> on the protection hysteresis blocks so that
                       valid startup temperatures within the hysteresis band <code>dTHys</code> do
                       not lock out the compressor.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.Data.EquationFitReversible</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.Data.EquationFitReversible.Trane_Axiom_EXW240
    </td>
    <td valign=\"top\">Corrected normalization reference temperatures <code>TRefLoa</code> and <code>TRefSou</code>
                       to <i>283.15</i>&nbsp;K to match the Tang (2005) equation-fit coefficients.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.CarnotWithLosses
    </td>
    <td valign=\"top\">Included the <code>1/(2*Modelica.Constants.pi)</code> factor in cutoff
                       frequency <code>refIneFreConst</code> and swapped nominal approach
                       temperatures <code>TAppCon_nominal</code> and <code>TAppEva_nominal</code> in
                       <code>RefrigerantCycleHeatPumpCooling</code> for reversed cooling-mode
                       operation.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.Modular
    </td>
    <td valign=\"top\">Swapped specific heat capacities <code>cpCon</code> and <code>cpEva</code> in
                       <code>RefrigerantCycleHeatPumpCooling</code> to match the reversed fluid
                       streams during cooling mode.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses.PartialReversibleRefrigerantMachine
    </td>
    <td valign=\"top\">Propagated parameter <code>linearized</code> to
                       <code>con.linearizeFlowResistance</code> and
                       <code>eva.linearizeFlowResistance</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.Controls.Safety</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.Controls.Safety.OperationalEnvelope
    </td>
    <td valign=\"top\">Connected <code>bouMapCoo.TAmbSid</code> and <code>bouMapCoo.TUseSid</code> to
                       the condenser and evaporator temperature measurements to match the reversed
                       heat exchangers in cooling mode.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2D.EN14511</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2D.EN14511.SingleSplitRXM20R
    </td>
    <td valign=\"top\">Set <code>use_TConOutForOpeEnv=false</code> so that indoor return air
                       temperature instead of supply discharge air temperature is compared against
                       the <i>30</i>&nbsp;&deg;C indoor limit.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2D.EN14511.Vitocal251A08
    </td>
    <td valign=\"top\">Corrected nominal evaporator air mass flow rate <code>mEva_flow_nominal</code>
                       to multiply volumetric flow rate by air density instead of dividing by it, and
                       corrected the maximum supply temperature in <code>tabUppBou</code> from
                       <i>363.15</i>&nbsp;K to <i>343.15</i>&nbsp;K.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2D.EN14511.WAMAK_WaterToWater_220kW
    </td>
    <td valign=\"top\">Added the <code>[318.15, 353.15]</code> endpoint to <code>tabUppBou</code> so
                       that the evaporator inlet envelope extends to <i>45</i>&nbsp;&deg;C.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDep
    </td>
    <td valign=\"top\">Bounded <code>QSet_flow</code> at zero from above for heat recovery chillers
                       in heating mode so that low heating loads below <code>P_min</code> do not
                       increase <code>PLR1</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDepSHC
    </td>
    <td valign=\"top\">Evaluated <code>PHeaInt</code> and <code>PCooInt</code> when
                       <code>nUniShc &gt; 0</code>, weighted SHC module power by
                       <code>nUniShc - 1 + ratCycShc</code> so that only a single module cycles into
                       single mode, and included standby power <code>P_min</code> when compressors
                       cycle off.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.Inertias</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.Inertias.VariableOrder
    </td>
    <td valign=\"top\">Propagated parameter <code>yRefIne_start</code> to
                       <code>criDam.y_start</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Humidifiers</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Humidifiers.SprayAirWasher_X<br/>
                       Buildings.Fluid.Humidifiers.SteamHumidifier_X
    </td>
    <td valign=\"top\">Used <code>Medium.setState_phX</code> when computing leaving temperature
                       <code>TLea</code>, constrained <code>Medium</code> in
                       <code>SteamHumidifier_X</code> to <code>PartialCondensingGases</code>, and
                       corrected the formula for <code>tau_eff</code> in the documentation.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.ActiveNetworks</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Decoupling
    </td>
    <td valign=\"top\">Corrected <code>junBypRet.portFlowDirection_3</code> to <code>Entering</code>
                       when <code>allowFlowReversal=false</code>, centered the self-acting
                       P-controller proportional band around <code>dpBal3_nominal</code>, and
                       disabled quadratic resistance lumping when <code>n &lt;&gt; 2</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Diversion<br/>
                       Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Throttle
    </td>
    <td valign=\"top\">Disabled lumping of series fixed resistances into
                       <code>val.dpFixed_nominal</code> when <code>n &lt;&gt; 2</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.ActiveNetworks.InjectionThreeWay<br/>
                       Buildings.Fluid.HydronicConfigurations.ActiveNetworks.InjectionTwoWay
    </td>
    <td valign=\"top\">Corrected bypass junction <code>portFlowDirection_3</code> to
                       <code>Entering</code> when <code>allowFlowReversal=false</code>, and disabled
                       quadratic resistance lumping in <code>InjectionTwoWay</code> when
                       <code>n &lt;&gt; 2</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.ActiveNetworks.InjectionTwoWayCheckValve
    </td>
    <td valign=\"top\">Retained default <code>allowFlowReversal=true</code> on check valve
                       <code>res3</code> and relaxed bypass junction <code>port_3</code> flow bounds
                       to accommodate reverse check-valve leakage when closed.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.BaseClasses.SingleMixing
    </td>
    <td valign=\"top\">Disabled lumping of <code>res1</code> and <code>res3</code> into
                       <code>val.dpFixed_nominal</code> when <code>n &lt;&gt; 2</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.Components</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.Components.Pump
    </td>
    <td valign=\"top\">Propagated <code>dp_nominal</code> to <code>pumDp</code> and
                       <code>pumFlo</code>, and propagated <code>allowFlowReversal</code> to all
                       fluid subcomponents.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.Interfaces</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.Interfaces.PartialHydronicConfiguration
    </td>
    <td valign=\"top\">Disabled quadratic resistance lumping into valves when
                       <code>n &lt;&gt; 2</code>, added default values for <code>dp1_nominal</code>
                       and <code>dp2_nominal</code>, and removed unused outflow stream states.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.PassiveNetworks</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.PassiveNetworks.DualMixing
    </td>
    <td valign=\"top\">Corrected <code>junBypSup.portFlowDirection_3</code> to <code>Entering</code>
                       when <code>allowFlowReversal=false</code> and set individual branch nominal
                       flow rates on <code>junBypSup</code> and <code>junBypRet</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Interfaces</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Interfaces.ConservationEquation
    </td>
    <td valign=\"top\">Used <code>_simplify_mWat_flow</code> instead of
                       <code>simplify_mWat_flow</code> in the total mass balance so that moisture
                       mass addition is conserved when <code>Medium.nX == 1</code> and
                       <code>use_mWat_flow=true</code>, and added pressure output <code>pOut</code>
                       for closed volumes.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Interfaces.EightPortHeatMassExchanger
    </td>
    <td valign=\"top\">Corrected the reversed port connections on <code>vol2</code> and propagated
                       <code>allowFlowReversal1</code> through <code>allowFlowReversal4</code> to
                       <code>vol1</code> through <code>vol4</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Interfaces.PrescribedOutlet
    </td>
    <td valign=\"top\">Corrected the <code>SteadyState</code> condition when computing dynamic
                       flow-scaling gain <code>k</code> and corrected the formula for
                       <code>tau_eff</code> in the documentation.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Interfaces.StaticFourPortHeatMassExchanger
    </td>
    <td valign=\"top\">Propagated flow exponents <code>n1</code> and <code>n2</code> to
                       <code>bal1</code> and <code>bal2</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.MixingVolumes.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.MixingVolumes.BaseClasses.PartialMixingVolume
    </td>
    <td valign=\"top\">Connected closed-volume (<code>nPorts == 0</code>) fluid pressure
                       <code>p</code> to <code>dynBal.pOut</code> instead of hardcoding
                       <code>p_start</code>, and restricted the flow-reversal assertion on
                       <code>ports[1].m_flow</code> to two-port volumes.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Movers.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Movers.BaseClasses.FlowMachineInterface
    </td>
    <td valign=\"top\">Implemented affinity-law density scaling <code>rho/rho_default</code> for the
                       pressure rise and shaft power curves, computed electrical and hydraulic power
                       via regularized motor efficiency <code>etaMot</code> so that electrical power
                       remains positive at shutoff and free delivery, and extended internal
                       resistance compensation consistently to <code>V_flow_max</code> when
                       <code>nOri == 2</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Movers.BaseClasses.PartialFlowMachine
    </td>
    <td valign=\"top\">Propagated <code>WMot_nominal</code> and <code>etaMot_max</code> to
                       <code>eff.per</code> and normalized the start value of <code>eff.r_V</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Movers.BaseClasses.Characteristics</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Movers.BaseClasses.Characteristics.pressure
    </td>
    <td valign=\"top\">Corrected the sign on <code>V_flow</code> and speed scaling in the
                       <code>r_N &lt; 0</code> branch so that hydraulic impedance remains passive.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Movers.BaseClasses.Euler</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Movers.BaseClasses.Euler.getPeak
    </td>
    <td valign=\"top\">Normalized the Vandermonde regression abscissa, supported <code>n == 4</code>
                       data points, and ensured that <code>peak</code> selects the global maximum
                       over the valid flow interval.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Movers.Data.Pumps.Wilo</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Movers.Data.Pumps.Wilo.VeroLine50slash150dash4slash2<br/>
                       Buildings.Fluid.Movers.Data.Pumps.Wilo.VeroLine80slash115dash2comma2slash2
    </td>
    <td valign=\"top\">Set <code>motorCooledByFluid=false</code> for these external air-cooled
                       dry-rotor inline pumps.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Sensors</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.HeatMeter
    </td>
    <td valign=\"top\">Replaced undeclared <code>Medium.cp_const</code> with
                       <code>Medium.specificHeatCapacityCp</code> evaluated at the default medium
                       state.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.LatentEnthalpyFlowRate<br/>
                       Buildings.Fluid.Sensors.SensibleEnthalpyFlowRate
    </td>
    <td valign=\"top\">Included the dry-air mass fraction factor
                       <code>1 - Medium.X_default[i_x]</code> in <code>h_out_start</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.PPMTwoPort
    </td>
    <td valign=\"top\">Converted between trace-substance mass fraction <code>C</code> and volume
                       concentration <code>ppm</code> in initialization and <code>nominal</code>
                       attributes.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.RelativeHumidity<br/>
                       Buildings.Fluid.Sensors.RelativeHumidityTwoPort
    </td>
    <td valign=\"top\">Constructed the full composition vector <code>X</code> from <code>Xi</code>
                       when <code>Medium.reducedX</code> is true before calling
                       <code>Medium.temperature_phX</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.SolarCollectors.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.SolarCollectors.BaseClasses.ASHRAESolarGain
    </td>
    <td valign=\"top\">Weighted the net incidence angle modifier using shaded beam irradiance
                       <code>(1 - shaCoe)*HDirTil</code> instead of unshaded <code>HDirTil</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.SolarCollectors.BaseClasses.EN12975HeatLoss
    </td>
    <td valign=\"top\">Used <code>abs(TFlu[i] - TEnv)</code> in the quadratic heat-loss term so that
                       thermal conductance remains positive when <code>TEnv &gt; TFlu[i]</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.SolarCollectors.Data.GlazedFlatPlate</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.SolarCollectors.Data.GlazedFlatPlate.FP_ThermaLiteHS20
    </td>
    <td valign=\"top\">Corrected <code>mperA_flow_nominal</code> from <code>0.35/1.97</code> to
                       <code>0.035/1.97</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.SolarCollectors.Data.GlazedFlatPlate.FP_VerificationModel
    </td>
    <td valign=\"top\">Corrected diffuse incidence angle modifier <code>IAMDiff</code> from
                       <i>0.133</i> to <i>0.867</i>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.SolarCollectors.Data.Tubular</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.SolarCollectors.Data.Tubular.T_AMKCollectraAGOWR20
    </td>
    <td valign=\"top\">Replaced unphysical extrapolated high-angle incidence angle modifier entries
                       in <code>IAMDat</code> so that optical efficiency satisfies the First Law of
                       Thermodynamics.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Sources</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sources.Outside_Cp
    </td>
    <td valign=\"top\">Used outdoor air composition <code>X_in_internal</code> instead of
                       <code>Medium.X_default</code> when computing wind-pressure air density.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sources.Outside_CpData
    </td>
    <td valign=\"top\">Included the final data point at index <code>n</code> in
                       <code>incAngExt</code> and <code>CpExt</code> when constructing the periodic
                       cubic spline.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Sources.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sources.BaseClasses.Outside
    </td>
    <td valign=\"top\">Connected <code>x_pTphi.p_in</code> to atmospheric pressure
                       <code>weaBus.pAtm</code> instead of wind-modified facade pressure
                       <code>p_in_internal</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sources.BaseClasses.PartialSource_Xi_C
    </td>
    <td valign=\"top\">Added the missing <code>connect(medium.Xi, Xi_in_internal)</code> equation
                       when <code>verifyInputs</code> is true.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Storage</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Storage.StratifiedEnhancedInternalHex
    </td>
    <td valign=\"top\">Computed coil length <code>lHex</code> from the physical port height
                       difference <code>dHHex</code> instead of the tank segment count
                       <code>nSeg</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Storage.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Storage.BaseClasses.IndirectTankHeatExchanger
    </td>
    <td valign=\"top\">Parameterized tank-side natural convection model <code>hANatCyl</code> with
                       <code>MediumTan</code> instead of <code>MediumHex</code>, applied
                       <code>computeFlowResistance</code> and <code>deltaM</code> to
                       <code>res</code>, and corrected the nominal conductance ratio factor in
                       <code>TSur_nominal</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Storage.Ice</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Storage.Ice.ControlledTank
    </td>
    <td valign=\"top\">Bounded the discharging outlet temperature limit by <code>TIn.y</code> in
                       <code>limQ_flow</code> so that melting ice cannot heat warm fluid or freeze
                       new ice when <code>TSet &gt; TIn.y</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Storage.Ice.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Storage.Ice.BaseClasses.StateOfCharge
    </td>
    <td valign=\"top\">Corrected initial conditions and boundary transition guards in
                       <code>when</code> equations to prevent lockup at <code>SOC_start=0</code> or
                       <code>SOC_start=1</code> and state drift outside <code>[0, 1]</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Storage.Ice.BaseClasses.Tank
    </td>
    <td valign=\"top\">Gated the discharging heat flow rate on <code>canMelt.y</code> so that heat
                       transfer is zero inside the freezing-point deadband.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Utilities.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Utilities.BaseClasses.der_extendedPolynomial
    </td>
    <td valign=\"top\">Multiplied the polynomial slope by <code>der_x</code> to satisfy the chain
                       rule.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.ZoneEquipment</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.ZoneEquipment.FourPipe
    </td>
    <td valign=\"top\">Redeclared water port media to <code>MediumCHW</code> and
                       <code>MediumHW</code> and bound disabled heating coil parameters in
                       <code>initial equation</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Media.Refrigerants.R410A</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Media.Refrigerants.R410A.dSpecificVolumeVap_pT
    </td>
    <td valign=\"top\">Corrected the sign of the temperature derivative.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2211\">IBPSA, issue 2211</a>.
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
</table>
<!-- Uncritical errors -->
<p>
The following <b style=\"color:red\">uncritical errors</b> have been fixed (i.e., errors
that do <b style=\"color:red\">not</b> lead to wrong simulation results, e.g.,
units are wrong or errors in documentation):
</p>
<table class=\"releaseTable\" summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Psychrometrics</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Psychrometrics.WetBulb_TDryBulPhi
    </td>
    <td valign=\"top\">Added unit conversion constants <code>uniConK</code> and <code>uniConInvK</code>
                       and set <code>unit=\"1\"</code> on <code>rh_per</code> for dimensional
                       consistency in <code>TWetBul</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Controls.OBC.CDL.Reals</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Reals.IntegratorWithReset
    </td>
    <td valign=\"top\">Corrected the integral equation and reset description for <code>k</code> and
                       <code>y_reset_in</code> in the documentation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Reals.MovingAverage
    </td>
    <td valign=\"top\">Updated the documentation equation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Controls.OBC.CDL.Reals.PID<br/>
                       Buildings.Controls.OBC.CDL.Reals.PIDWithReset
    </td>
    <td valign=\"top\">Corrected the output limiter equation, derivative approximation equation, and
                       tuning guidance for <code>Ti</code> in the documentation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.Interfaces</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.Interfaces.PowerOutput
    </td>
    <td valign=\"top\">Changed the type of <code>apparent</code> from
                       <code>Modelica.Units.SI.ReactivePower</code> to
                       <code>Modelica.Units.SI.ApparentPower</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4893\">Buildings, #4893</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.OnePhase.Interfaces</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.OnePhase.Interfaces.Terminal_n
    </td>
    <td valign=\"top\">Corrected <code>defaultComponentName</code> from <code>term_p</code>
                       to <code>term_n</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4893\">Buildings, #4893</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.AC.ThreePhasesBalanced.Interfaces</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.AC.ThreePhasesBalanced.Interfaces.Terminal_n
    </td>
    <td valign=\"top\">Corrected <code>defaultComponentName</code> from <code>term_p</code>
                       to <code>term_n</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4893\">Buildings, #4893</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.DC.Lines</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.DC.Lines.Line
    </td>
    <td valign=\"top\">Clarified the single-conductor resistance convention in the
                       documentation.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4891\">Buildings, #4891</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.Transmission.Functions</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.Transmission.Functions.R_AC_correction
    </td>
    <td valign=\"top\">Evaluated the copper correction table when <code>material</code> is
                       neither <code>Al</code> nor <code>Cu</code> so that the fallback
                       behavior matches the warning message.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Electrical.Transmission.LowVoltageCables</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Electrical.Transmission.LowVoltageCables.PvcAl16<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl25<br/>
                       Buildings.Electrical.Transmission.LowVoltageCables.PvcAl35
    </td>
    <td valign=\"top\">Removed the erroneous <code>ECM type</code> label from the
                       documentation of non-ECM cable records.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DXSystems.Cooling.WaterSource.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DXSystems.Cooling.WaterSource.Examples.MultiStage<br/>
                       Buildings.Fluid.DXSystems.Cooling.WaterSource.Examples.SingleSpeed<br/>
                       Buildings.Fluid.DXSystems.Cooling.WaterSource.Examples.VariableSpeed
    </td>
    <td valign=\"top\">Corrected <code>TEvaIn_nominal</code> from the rated dry-bulb temperature
                       <i>26.67</i>&nbsp;&deg;C to the rated wet-bulb temperature
                       <i>19.44</i>&nbsp;&deg;C.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters
    </td>
    <td valign=\"top\">Fixed typos and grammatical errors in documentation and parameter descriptions.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Examples.CDU_epsNTU
    </td>
    <td valign=\"top\">Aligned <code>dpSet</code> with <code>dpRac_nominal</code>, updated <code>MediumRac</code>
                       reference temperatures, and updated <code>datCDU.pumpExtHead</code>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Air.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Air.Examples.Rack_P
    </td>
    <td valign=\"top\">Set boundary air temperature <code>sou.T</code> to <code>dat.TIn_nominal</code>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Liquid.BaseClasses.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Liquid.BaseClasses.Examples.CaseTemperature
    </td>
    <td valign=\"top\">Scaled <code>casTem.V_flow_nominal</code> by <code>nPar</code>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.DataCenters.Racks.Liquid.Data</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.DataCenters.Racks.Liquid.Data.OCP_1kW_OAM_Water
    </td>
    <td valign=\"top\">Corrected <code>defaultComponentName</code> from <code>datTheRes</code> to <code>dat</code>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Examples.ResistanceVolumeFlowReversal
    </td>
    <td valign=\"top\">Added a Kelvin temperature pulse source <code>pulseT</code> for
                       <code>hea.TSet</code> instead of connecting the dimensionless pump flow
                       signal.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Examples.Performance</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Examples.Performance.Example1v2<br/>
                       Buildings.Fluid.Examples.Performance.Example3<br/>
                       Buildings.Fluid.Examples.Performance.Example4
    </td>
    <td valign=\"top\">Scaled parallel delay nominal mass flow rates by branch count in
                       <code>Example1v2</code>, corrected the <code>mergeDp.k</code> condition in
                       <code>Example3</code>, and included the condensed water enthalpy flow rate in
                       <code>Example4</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.FMI.ExportContainers.Examples.FMUs</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FMI.ExportContainers.Examples.FMUs.Fan<br/>
                       Buildings.Fluid.FMI.ExportContainers.Examples.FMUs.FlowSplitter_u<br/>
                       Buildings.Fluid.FMI.ExportContainers.Examples.FMUs.Heater_T<br/>
                       Buildings.Fluid.FMI.ExportContainers.Examples.FMUs.MixingVolume
    </td>
    <td valign=\"top\">Propagated <code>dp_nominal</code> in <code>Fan</code>, corrected the
                       <code>allowFlowReversal</code> modifier in <code>FlowSplitter_u</code>,
                       propagated <code>QMin_flow</code> using <code>PrescribedOutlet</code> in
                       <code>Heater_T</code>, and propagated <code>use_p_in</code> in
                       <code>MixingVolume</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.FixedResistances</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.PlugFlowPipeDiscretized
    </td>
    <td valign=\"top\">Propagated <code>m_flow_start</code> to pipe segments <code>pipSeg</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.FixedResistances.BuriedPipes.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.FixedResistances.BuriedPipes.Examples.PipeGroundCoupling<br/>
                       Buildings.Fluid.FixedResistances.BuriedPipes.Examples.TwoBuriedPipes<br/>
                       Buildings.Fluid.FixedResistances.BuriedPipes.Examples.TwoPipesConduit
    </td>
    <td valign=\"top\">Used external pipe and conduit radii instead of diameters in the
                       ground-coupling components.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.CoolingTowers.BaseClasses.Merkel
    </td>
    <td valign=\"top\">Changed <code>FRWat</code> and <code>FRAir</code> from
                       <code>MassFraction</code> to <code>Real</code> and corrected the assertion
                       message formula.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.CoolingTowers.Correlations.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.CoolingTowers.Correlations.BaseClasses.Bounds
    </td>
    <td valign=\"top\">Changed range and approach temperature bounds from <code>Temperature</code> to
                       <code>TemperatureDifference</code> and corrected description strings.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatExchangers.RadiantSlabs.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatExchangers.RadiantSlabs.Examples.StepResponseEpsilonNTU
    </td>
    <td valign=\"top\">Set <code>heatTransfer</code> to <code>EpsilonNTU</code> to match the example
                       configuration.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.TableData2DLoadDep
    </td>
    <td valign=\"top\">Added an assertion checking that <code>datCoo.devIde</code> equals
                       <code>datHea.devIde</code> in reversible mode unless
                       <code>allowDifferentDeviceIdentifiers</code> is true.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses.RefrigerantCycleConditional
    </td>
    <td valign=\"top\">Added optional parameter <code>devIdeCoo</code> so that reversible device
                       identifier checks compare cooling and heating identifiers.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.ModularReversible.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.Examples.Modular_OneRoomRadiator
    </td>
    <td valign=\"top\">Swapped nominal mass flow rates <code>mCon_flow_nominal</code> and
                       <code>mEva_flow_nominal</code> passed to
                       <code>RefrigerantCycleHeatPumpCooling</code> to match reversed cooling-mode
                       operation.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.ModularReversible.Examples.TableData2DLoadDepSHC1Only
    </td>
    <td valign=\"top\">Replaced duplicate <code>valHwIso.dpFixed_nominal</code> with
                       <code>valHwIso.dpValve_nominal</code> in <code>pumHwPri.dat.dp_nominal</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HeatPumps.Validation</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HeatPumps.Validation.EquationFitReversible_EnergyPlus
    </td>
    <td valign=\"top\">Corrected swapped column indices and signs in <code>QSou_flow_EP</code> and <code>QLoa_flow_EP</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples.InjectionTwoWayConstant<br/>
                       Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples.ThrottleOpenLoop
    </td>
    <td valign=\"top\">Changed <code>phiAirEnt_nominal</code> from <code>MassFraction</code> to
                       <code>Real</code> in <code>InjectionTwoWayConstant</code> and computed
                       <code>con.dpBal1_nominal</code> from the controlled remote differential
                       pressure in <code>ThrottleOpenLoop</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples.BaseClasses</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples.BaseClasses.Load<br/>
                       Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples.BaseClasses.PartialDecoupling<br/>
                       Buildings.Fluid.HydronicConfigurations.ActiveNetworks.Examples.BaseClasses.PartialLoadValveControl
    </td>
    <td valign=\"top\">Evaluated nominal air and change-over heat capacities at their corresponding
                       temperatures in <code>Load</code>, corrected <code>resEnd1.dp_nominal</code>
                       in <code>PartialDecoupling</code>, assigned <code>loa.dpLiq_nominal</code>
                       when resistance lumping is disabled in <code>PartialLoadValveControl</code>,
                       and changed <code>phiAirEnt_nominal</code> from <code>MassFraction</code> to
                       <code>Real</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.HydronicConfigurations.PassiveNetworks.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.HydronicConfigurations.PassiveNetworks.Examples.DualMixing
    </td>
    <td valign=\"top\">Changed <code>phiAirEnt_nominal</code> from <code>MassFraction</code> to
                       <code>Real</code>.<br/>
                       This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.MixingVolumes.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.MixingVolumes.Examples.MixingVolumeMoistAir
    </td>
    <td valign=\"top\">Corrected the sign on <code>add</code> to subtract outlet from inlet latent
                       enthalpy flow rate and set <code>m_flow=m_flow_nominal</code> on
                       <code>sou</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Movers.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Movers.Examples.StaticReset
    </td>
    <td valign=\"top\">Multiplied volumetric flow rate <code>V_flow_nominal</code> by air density
                       instead of dividing when computing the nominal mass flow rate.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Sensors</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.SpecificEnthalpyTwoPort<br/>
                       Buildings.Fluid.Sensors.TraceSubstancesTwoPort
    </td>
    <td valign=\"top\">Removed the extraneous <code>m_flow_nominal</code> factor from the
                       <code>nominal</code> attributes of <code>h_out</code> and <code>C</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Sensors.Conversions.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.Conversions.Examples.To_VolumeFraction
    </td>
    <td valign=\"top\">Reduced <code>senTraSubPeo.m_flow_nominal</code> to match the mass flow rate
                       of the <code>souCO2</code> injection branch.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.Sensors.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.Sensors.Examples.PPM
    </td>
    <td valign=\"top\">Divided volume mass by <code>senPPMTwoPort.tau</code> instead of multiplying
                       when computing <code>m_flow_nominal</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
    </td>
</tr>
<tr><td colspan=\"2\"><b>Buildings.Fluid.SolarCollectors.Examples</b>
    </td>
</tr>
<tr><td valign=\"top\">Buildings.Fluid.SolarCollectors.Examples.FlatPlateWithTank
    </td>
    <td valign=\"top\">Aligned pump controller <code>pumCon</code> collector data with
                       <code>solCol</code>.<br/>
                       This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2208\">IBPSA, issue 2208</a>.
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
end Version_15_0_0;
