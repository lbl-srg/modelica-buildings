within Buildings.Electrical.Transmission.BaseClasses;
partial model PartialLine "Partial cable line dispersion model"
  extends Buildings.Electrical.Interfaces.PartialTwoPort;
  extends Buildings.Electrical.Transmission.BaseClasses.PartialBaseLine;
  Real VoltageLosses(unit = "1") = abs(PhaseSystem_p.systemVoltage(terminal_p.v) -
    PhaseSystem_n.systemVoltage(terminal_n.v))/
    Buildings.Utilities.Math.Functions.smoothMax(
      Buildings.Utilities.Math.Functions.smoothMax(
        abs(PhaseSystem_p.systemVoltage(terminal_p.v)),
        abs(PhaseSystem_n.systemVoltage(terminal_n.v)),
        0.01*max(V_nominal, 1.0)),
      1e-3*max(V_nominal, 1.0),
      1e-4*max(V_nominal, 1.0)) "Percentage of voltage losses across the line";
protected
  parameter Integer n_ = size(terminal_n.i, 1)
    "Dimension of terminal current vector";
  parameter Modelica.Units.SI.Current nominal_i_ =
    if V_nominal > 0 then P_nominal / V_nominal else 0
    "Nominal current flowing through the line";
  parameter Modelica.Units.SI.Voltage nominal_v_ = V_nominal
    "Nominal voltage of the line";

  annotation ( Icon(coordinateSystem(
          preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={
          Text(
            extent={{-150,-19},{150,-59}},
            textColor={0,0,0},
          textString="%name")}),
    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Used voltage magnitudes with a positive lower bound scaled by
<code>V_nominal</code> in the denominator of <code>VoltageLosses</code>,
guarded <code>nominal_i_</code> against zero <code>V_nominal</code>, and
assigned SI units.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
June 3, 2014, by Marco Bonvini:<br/>
Added User's guide.
</li>
</ul>
</html>", info="<html>
<p>
This partial model extends the model <a href=\"modelica://Buildings.Electrical.Transmission.BaseClasses.PartialBaseLine\">
Buildings.Electrical.Transmission.BaseClasses.PartialBaseLine</a>.
It adds two generalized electric connectors.
</p>
<h4>Note:</h4>
<p>
See <a href=\"modelica://Buildings.Electrical.Transmission.BaseClasses.PartialBaseLine\">
Buildings.Electrical.Transmission.BaseClasses.PartialBaseLine</a> for more information.
</p>
</html>"));
end PartialLine;
