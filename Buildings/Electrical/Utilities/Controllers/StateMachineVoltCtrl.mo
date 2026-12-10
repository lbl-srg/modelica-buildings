within Buildings.Electrical.Utilities.Controllers;
model StateMachineVoltCtrl
  "Simple voltage controller that disconnects a load on overvoltage"
  parameter Modelica.Units.SI.Voltage V_nominal(min=Modelica.Constants.eps)
    "Nominal voltage of the node to be controlled";
  parameter Real vThresh(min=0.0, max=1.0) = 0.1
    "Threshold that activates voltage ctrl (ratio of nominal voltage)";
  parameter Modelica.Units.SI.Time tDelay(min=Modelica.Constants.eps) = 300
    "Time to wait before plugging the load back";
  Modelica.Blocks.Interfaces.RealInput V(unit="V")
    "Voltage of the node to be controlled";
  output Real y
    "Output signal that represents whether the load should be connected to the grid or not";
protected
  discrete Boolean connected
    "Boolean variable that indicates when the load is connected";
  discrete Modelica.Units.SI.Time tSwitch
    "Time instant when the last event occurred";
initial algorithm
  // Initialize load connection state and last event time
  connected := V <= V_nominal*(1 + vThresh);
  tSwitch := time;
equation

  // Output for every state, connected or not
  if connected then
    y = 1.0;
  else
    y = 0.0;
  end if;

algorithm

  // Detect an overshoot in the voltage
  when
      (connected and (V > V_nominal*(1+vThresh))) then
    tSwitch := time;
    connected := false;
  end when;

  // Transition between not connected and connected again after the delay time has been elapsed
  when
      (not connected and time >= tSwitch + tDelay) then
    connected := true;
  end when;

  annotation (Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Initialized <code>connected</code> against the overvoltage threshold, set
initial <code>tSwitch</code> to <code>time</code>, added SI units on
<code>V</code> and <code>tSwitch</code>, and added positive lower bounds on
<code>V_nominal</code> and <code>tDelay</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
Aug 28, 2014, by Marco Bonvini:<br/>
Added documentation.
</li>
</ul>
</html>", info="<html>
<p>
Function that implements a state machine that detects voltage
deviations. If the voltage input <code>V</code> exceeds the
nominal value <code>V_nominal</code> by more than <i>1+V<sub>tr</sub></i>
then the control signal <code>y</code> becones zero for
a period equal to <code>tDelay</code>.
</p>
<p>
A signal <code>y = 0</code> can be used to turn off a load.
</p>
</html>"));
end StateMachineVoltCtrl;