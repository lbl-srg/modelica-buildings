within Buildings.Fluid.HeatExchangers.Examples;
model WetCoilCounterFlowPIControlAutoTuningFailure
  "Model that demonstrates the use of a heat exchanger with condensation and with autotuning PI feedback control (intentionally designed to fail)"
  extends Modelica.Icons.Example;
  extends Buildings.Fluid.HeatExchangers.Examples.BaseClasses.PartialWetCoilCounterFlow(TSet(
        table=[0,288.15; 600,288.15; 600,298.15; 1200,298.15; 1500,283.15; 1600,
          283.15; 1600,288.15; 3000,288.15; 3000,298.15]));

  Buildings.Controls.OBC.Utilities.PIDWithAutotuning.FirstOrderAMIGO
    con(
    k_start = 0.25, Ti_start = 20,r=5,
    yHig=0.85,
    yLow= 0.3,
    deaBan=0.05,
    yRef=0.6,
    reverseActing=false)
    "Controller"
    annotation (Placement(transformation(extent={{0,90},{20,110}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant resSig(k=false)
    "Reset signal"
    annotation (Placement(transformation(extent={{-80,160},{-60,180}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse autTunSig(
    width=0.2,
    period=2000,
    shift=100)
    "Signal for enabling the autotuning"
    annotation (Placement(transformation(extent={{-80,130},{-60,150}})));
equation
  connect(resSig.y, con.triRes) annotation (Line(points={{-58,170},{-20,170},{-20,
          80},{4,80},{4,88}}, color={255,0,255}));
  connect(autTunSig.y, con.triTun) annotation (Line(points={{-58,140},{-28,140},
          {-28,76},{16,76},{16,88}}, color={255,0,255}));
  connect(TSet.y, con.u_s)
    annotation (Line(points={{-59,100},{-2,100}}, color={0,0,127}));
  connect(temSen.T, con.u_m)
    annotation (Line(points={{10,31},{10,88}}, color={0,0,127}));
  connect(con.y, val.y)
    annotation (Line(points={{22,100},{40,100},{40,72}}, color={0,0,127}));
  annotation (Diagram(coordinateSystem(preserveAspectRatio = true, extent = {{-100, -100}, {200, 200}})),
  experiment(Tolerance = 1e-6, StopTime = 3600),
  __Dymola_Commands(file = "modelica://Buildings/Resources/Scripts/Dymola/Fluid/HeatExchangers/Examples/WetCoilCounterFlowPIControlAutoTuningFailure.mos" "Simulate and plot"),
  Documentation(info = "<html>
<p>
This example is identical to
<a href=\"modelica://Buildings.Fluid.HeatExchangers.Examples.WetCoilCounterFlowPIControlAutoTuning\">
Buildings.Fluid.HeatExchangers.Examples.WetCoilCounterFlowPIControlAutoTuning</a> except that the
configuration is intentionally designed to cause a failure, used to test error-handling mechanisms.
</p>
<p>
The autotuning is triggered twice.
</p>
<ul>
<li>
The first tuning starts at <i>100</i> seconds and completes successfully,
with the tuned PI parameters taking effect at around <i>227</i> seconds.
</li>
<li>
The second tuning starts at <i>2100</i> seconds. Because the relay asymmetry level
is lower than the half-period ratio, the identification yields a negative time delay
and a negative proportional gain. Therefore, the autotuning fails and issues a warning,
and the PI gains remain unchanged from the previous tuning.
</li>
</ul>
</html>", revisions = "<html>
<ul>
<li>
December 2, 2026, by Michael Wetter:<br/>
Tuned parameters of autotuning controller and updated documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
October 21, 2025, by Sen Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end WetCoilCounterFlowPIControlAutoTuningFailure;