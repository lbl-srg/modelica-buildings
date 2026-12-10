within Buildings.Media.Conversions.Validation;
model PressureDrop_massFlowRate
  "Validation model for Buildings.Media.Conversions.FlowResistance.pressureDrop_massFlowRate"
  extends Modelica.Icons.Example;

  package FloRes = Buildings.Media.Conversions.FlowResistanceFlowWork(
    TOri=T,
    TNew=T,
    redeclare package MediumOri = Modelica.Media.Water.WaterIF97OnePhase_ph,
    redeclare package MediumNew =
        Buildings.Media.Antifreeze.PropyleneGlycolWater (
          property_T=T,
          X_a=Buildings.Media.Antifreeze.Functions.PropyleneGlycolWater.volumeToMassFraction(
            T=T,
            phi=0.25)));

  constant Modelica.Units.SI.Temperature T=293.15
    "Temperature at which the properties of the media are evaluated";

  parameter Real n=1.688
    "Flow coefficient n, n=1 for laminar, n=1.688 for turbulent flow";

  Real ratio_m_flow(min=0, unit="1") = 0.5 + conv*time
    "Ratio of mass flow rates, varies from 0.5 to 1.5 as time goes from 0 to 1";

  Real dpRat_m_flow(min=0, unit="1") = FloRes.pressureDrop_massFlowRate(
    ratio_m_flow=ratio_m_flow,
    n=n)
    "Pressure drop ratio for turbulent flow";

  Real ratio_V_flow(min=0, unit="1") = 0.5 + conv*time
    "Ratio of volume flow rates, varies from 0.5 to 1.5 as time goes from 0 to 1";

  Real dpRat_V_flow(min=0, unit="1") = FloRes.pressureDrop_volumeFlowRate(
    ratio_V_flow=ratio_V_flow,
    n=n)
    "Pressure drop ratio for turbulent flow";

  parameter Real dpRat_equalHeatFlowRate(min=0, unit="1") =
    FloRes.pressureDrop_equalHeatFlowRate(
      n=n)
    "Pressure drop ratio for equal heat flow rate at turbulent flow";

  parameter Real dWFloRat_equalHeatFlowRate(min=0, unit="1") =
    FloRes.flowWork_equalHeatFlowRate(
      n=n)
    "Flow work ratio for equal heat flow rate at turbulent flow";

protected
  constant Real conv(unit="1/s") = 1
    "Conversion factor to satisfy unit check";

  annotation (
    experiment(
      Tolerance=1e-06,
      StopTime=1.5),
    __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Media/Conversions/Validation/PressureDrop_massFlowRate.mos"
      "Simulate and plot"),
    Documentation(info="<html>
<p>
Validation model for
<a href=\"modelica://Buildings.Media.Conversions.FlowResistanceFlowWork.pressureDrop_massFlowRate\">
Buildings.Media.Conversions.FlowResistanceFlowWork.pressureDrop_massFlowRate</a>.
</p>
<p>
The model computes the ratio of pressure drops <code>dpRat_m_flow</code>
when the working fluid is changed from water to a 25% volume fraction
propylene glycol-water mixture, both evaluated at 20&deg;C.
The mass flow rate ratio <code>ratio_m_flow</code> varies linearly from
0.5 to 1.5 over the simulation period of 1 second.
The pressure drop ratio is computed for turbulent flow, i.e., <code>n=2</code>.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Added unit conversion factor <code>conv</code> for <code>ratio_m_flow</code> and <code>ratio_V_flow</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
May 11, 2026, by Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));
end PressureDrop_massFlowRate;
