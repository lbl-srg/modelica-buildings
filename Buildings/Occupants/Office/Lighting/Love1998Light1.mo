within Buildings.Occupants.Office.Lighting;
model Love1998Light1 "A model to predict occupants' lighting behavior with illuminance"
  extends Modelica.Blocks.Icons.DiscreteBlock;
  parameter Real B = 5.85 "Intercept for logistic regression";
  parameter Real M = -11.9 "Slope for logistic regression";
  parameter Integer localSeed = 2002
    "Local seed to be used to generate the initial state of the random number generator";
  parameter Integer globalSeed = 30129
    "Global seed to be combined with the local seed";
  parameter Modelica.Units.SI.Time samplePeriod=120 "Sample period";

  Modelica.Blocks.Interfaces.RealInput ill "Daylight illuminance level on the deskin units of lux" annotation (
       Placement(transformation(extent={{-140,-80},{-100,-40}}),
      iconTransformation(extent={{-140,-80},{-100,-40}})));
  Modelica.Blocks.Interfaces.BooleanInput occ
    "Indoor occupancy, true for occupied"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}})));
  Modelica.Blocks.Interfaces.BooleanOutput on "State of lighting"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

  Real p(
    final unit="1",
    final min=0,
    final max=1) "Probability of switch on the lighting";

protected
  parameter Modelica.Units.SI.Time t0(final fixed=false)
    "First sample time instant";
  output Boolean sampleTrigger "True, if sample time instant";
  Integer state[Modelica.Math.Random.Generators.Xorshift1024star.nState]
    "State of the random number generator";
  discrete Real ran(min=0, max=1) "Random number";
  Boolean wasOcc "Occupancy state at previous event";

initial equation
  t0 = time;
  state = Modelica.Math.Random.Generators.Xorshift1024star.initialState(
    localSeed = localSeed,
    globalSeed = globalSeed);

  on = false;
  ran = 0.5;
  wasOcc = false;

equation
  p = if noEvent(ill <= Modelica.Constants.small) then
    (if M < 0 then 1 elseif M > 0 then 0
      else 1/(1 + Modelica.Math.exp(min(500, -B))))
    else 1/(1 + Modelica.Math.exp(
      min(500, -(B + M*Modelica.Math.log10(max(Modelica.Constants.small, ill))))));
  sampleTrigger = sample(t0, samplePeriod);
  when {occ, not occ, sampleTrigger} then
    wasOcc = occ;
    (ran, state) = Modelica.Math.Random.Generators.Xorshift1024star.random(pre(state));
    if not occ then
      on = false;
    elseif not pre(wasOcc) then
      on = ran < p;
    else
      on = pre(on);
    end if;
  end when;
  annotation (Icon(graphics={
            Rectangle(extent={{-60,40},{60,-40}}, lineColor={28,108,200}), Text(
            extent={{-40,20},{40,-20}},
            textColor={28,108,200},
            textStyle={TextStyle.Bold},
            textString="Light_Illu")}),
defaultComponentName="lig",
Documentation(info="<html>
<p>
Model predicting the state of the lighting with the daylight illuminance level on the desk
and occupancy.
</p>
<h4>Dynamics</h4>
<p>
In this model, the switching on action only happens upon arrival.
</p>
<p>
The probability to switch on the lights upon arrival would depend on the daylight illuminance
level on the desk.
</p>
<h4>References</h4>
<p>
The model is documented in the paper &quot;Love, J.A., 1998. Manual switching patterns in
private offices. International journal of lighting research and technology, 30(1), pp.45-50.&quot;
</p>
<p>
The model parameters are regressed from observing the behavior of a 30 years old female without
spectacles, who was located in a private office in Calgary, Canada.
</p>
<p>
The parameters recorded in the paper seem to be problematic and unable to reproduce the probability
function illustrated in the paper.
</p>
</html>",
revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Corrected logistic probability expression for <code>p</code>, guarded <code>log10</code> against non-positive <code>ill</code>, and fixed arrival and departure event logic.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
December 6, 2024, by Michael Wetter:<br/>
Refactored implementation of random number calculations, transfering the local state of
the random number generator from one call to the next.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4069\">#4069</a>.
</li>
<li>
July 27, 2018, by Zhe Wang:<br/>
First implementation.
</li>
</ul>
</html>"));
end Love1998Light1;
