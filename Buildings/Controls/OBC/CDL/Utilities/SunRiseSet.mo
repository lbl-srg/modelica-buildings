within Buildings.Controls.OBC.CDL.Utilities;
block SunRiseSet
  "Next sunrise and sunset time"
  parameter Real lat(
    final quantity="Angle",
    final unit="rad",
    displayUnit="deg")
    "Latitude";
  parameter Real lon(
    final quantity="Angle",
    final unit="rad",
    displayUnit="deg")
    "Longitude";
  parameter Real timZon(
    final quantity="Time",
    final unit="s",
    displayUnit="h")
    "Time zone";
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput nextSunRise(
    final quantity="Time",
    final unit="s",
    displayUnit="h")
    "Time of next sunrise"
    annotation (Placement(transformation(extent={{100,40},{140,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput nextSunSet(
    final quantity="Time",
    final unit="s",
    displayUnit="h")
    "Time of next sunset"
    annotation (Placement(transformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput sunUp
    "Output with true if the sun is up"
    annotation (Placement(transformation(extent={{100,-80},{140,-40}})));

protected
  constant Real k1=sin(
    23.45*2*Modelica.Constants.pi/360)
    "Intermediate constant";
  constant Real k2=2*Modelica.Constants.pi/365.25
    "Intermediate constant";
  constant Real invPi(
    final unit="1/rad")=1/Modelica.Constants.pi
    "Inverse of pi for angle normalization";
  constant Real radToSec(
    final unit="s/rad")=43200/Modelica.Constants.pi
    "Conversion factor from solar hour angle in radians to seconds";
  parameter Real timDifLocCiv(
    final quantity="Time",
    final unit="s",
    fixed=false)
    "Time difference between local and civil time";

  function solarCosHourAngle
    "Calculate cosine of sunset hour angle and solar time correction at time t"
    input Real t(
      final quantity="Time",
      final unit="s")
      "Timestamp at which solar position is evaluated";
    input Real timDifLocCiv(
      final quantity="Time",
      final unit="s")
      "Time difference between local and civil time";
    input Real lat(
      final quantity="Angle",
      final unit="rad",
      displayUnit="deg")
      "Latitude";
    output Real cosHou
      "Unclamped value of -tan(lat)*tan(decAng)";
    output Real timCor(
      final quantity="Time",
      final unit="s")
      "Time correction";

  protected
    Real Bt
      "Intermediate variable to calculate equation of time";
    Real eqnTim(
      final quantity="Time",
      final unit="s")
      "Equation of time";
    Real decAng(
      final quantity="Angle",
      final unit="rad",
      displayUnit="deg")
      "Declination angle";

  algorithm
    Bt := Modelica.Constants.pi*((t+86400)/86400-81)/182;
    eqnTim := 60*(9.87*Modelica.Math.sin(
      2*Bt)-7.53*Modelica.Math.cos(Bt)-1.5*Modelica.Math.sin(Bt));
    timCor := eqnTim+timDifLocCiv;
    decAng := Modelica.Math.asin(
      -k1*Modelica.Math.cos(
        (t/86400+10)*k2));
    cosHou := -Modelica.Math.tan(lat)*Modelica.Math.tan(decAng);
  end solarCosHourAngle;

  function computeSunRise
    "Output the next sunrise time"
    input Real t(
      final quantity="Time",
      final unit="s")
      "Current simulation time";
    input Real timDifLocCiv(
      final quantity="Time",
      final unit="s")
      "Time difference between local and civil time";
    input Real lat(
      final quantity="Angle",
      final unit="rad",
      displayUnit="deg")
      "Latitude";
    input Real tMin(
      final quantity="Time",
      final unit="s")
      "Minimum time threshold that next sunrise must exceed";
    output Real nextSunRise(
      final quantity="Time",
      final unit="s");

  protected
    Integer iDay
      "Solar day index";
    Integer nIter
      "Iteration counter";
    Boolean found
      "Flag, set to true when the next sunrise is found";
    Real tMid(
      final quantity="Time",
      final unit="s")
      "Approximate local solar midnight at start of solar day";
    Real tNoon(
      final quantity="Time",
      final unit="s")
      "Approximate local solar noon of solar day";
    Real tEst(
      final quantity="Time",
      final unit="s")
      "Estimated sunrise timestamp";
    Real cosHouMid
      "Cosine of hour angle at solar midnight";
    Real cosHouNoon
      "Cosine of hour angle at solar noon";
    Real cosHouEst
      "Cosine of hour angle at estimated sunrise";
    Real s0
      "Estimated fraction of morning half-day at sunrise";
    Real houAng(
      final quantity="Angle",
      final unit="rad",
      displayUnit="deg")
      "Solar hour angle";
    Real timCor(
      final quantity="Time",
      final unit="s")
      "Time correction";

  algorithm
    iDay := integer(floor((t+timDifLocCiv)/86400))-1;
    nIter := 0;
    found := false;
    nextSunRise := t+86400;
    while (not found) and (nIter < 400) loop
      tMid := iDay*86400-timDifLocCiv;
      tNoon := (iDay+0.5)*86400-timDifLocCiv;
      (cosHouMid,timCor) := solarCosHourAngle(
        t=tMid,
        timDifLocCiv=timDifLocCiv,
        lat=lat);
      (cosHouNoon,timCor) := solarCosHourAngle(
        t=tNoon,
        timDifLocCiv=timDifLocCiv,
        lat=lat);
      if (cosHouMid > -1+1e-10) and (cosHouNoon < 1-1e-10) then
        if cosHouMid >= 1 then
          s0 := 1;
        elseif cosHouNoon <= -1 then
          s0 := 0;
        else
          s0 := 1-invPi*Modelica.Math.acos(0.5*(cosHouMid+cosHouNoon));
        end if;
        tEst := tMid+s0*43200;
        (cosHouEst,timCor) := solarCosHourAngle(
          t=tEst,
          timDifLocCiv=timDifLocCiv,
          lat=lat);
        houAng := Modelica.Math.acos(min(1-1e-12, max(-1+1e-12, cosHouEst)));
        nextSunRise := (iDay+0.5)*86400-houAng*radToSec-timCor;
        found := nextSunRise > tMin;
      end if;
      iDay := iDay+1;
      nIter := nIter+1;
    end while;
  end computeSunRise;

  function computeSunSet
    "Output the next sunset time"
    input Real t(
      final quantity="Time",
      final unit="s")
      "Current simulation time";
    input Real timDifLocCiv(
      final quantity="Time",
      final unit="s")
      "Time difference between local and civil time";
    input Real lat(
      final quantity="Angle",
      final unit="rad",
      displayUnit="deg")
      "Latitude";
    input Real tMin(
      final quantity="Time",
      final unit="s")
      "Minimum time threshold that next sunset must exceed";
    output Real nextSunSet(
      final quantity="Time",
      final unit="s");

  protected
    Integer iDay
      "Solar day index";
    Integer nIter
      "Iteration counter";
    Boolean found
      "Flag, set to true when the next sunset is found";
    Real tNoon(
      final quantity="Time",
      final unit="s")
      "Approximate local solar noon of solar day";
    Real tMidNext(
      final quantity="Time",
      final unit="s")
      "Approximate local solar midnight at end of solar day";
    Real tEst(
      final quantity="Time",
      final unit="s")
      "Estimated sunset timestamp";
    Real cosHouNoon
      "Cosine of hour angle at solar noon";
    Real cosHouMidNext
      "Cosine of hour angle at next solar midnight";
    Real cosHouEst
      "Cosine of hour angle at estimated sunset";
    Real s0
      "Estimated fraction of afternoon half-day at sunset";
    Real houAng(
      final quantity="Angle",
      final unit="rad",
      displayUnit="deg")
      "Solar hour angle";
    Real timCor(
      final quantity="Time",
      final unit="s")
      "Time correction";

  algorithm
    iDay := integer(floor((t+timDifLocCiv)/86400))-1;
    nIter := 0;
    found := false;
    nextSunSet := t+86400;
    while (not found) and (nIter < 400) loop
      tNoon := (iDay+0.5)*86400-timDifLocCiv;
      tMidNext := (iDay+1)*86400-timDifLocCiv;
      (cosHouNoon,timCor) := solarCosHourAngle(
        t=tNoon,
        timDifLocCiv=timDifLocCiv,
        lat=lat);
      (cosHouMidNext,timCor) := solarCosHourAngle(
        t=tMidNext,
        timDifLocCiv=timDifLocCiv,
        lat=lat);
      if (cosHouNoon < 1-1e-10) and (cosHouMidNext > -1+1e-10) then
        if cosHouNoon <= -1 then
          s0 := 1;
        elseif cosHouMidNext >= 1 then
          s0 := 0;
        else
          s0 := invPi*Modelica.Math.acos(0.5*(cosHouNoon+cosHouMidNext));
        end if;
        tEst := tNoon+s0*43200;
        (cosHouEst,timCor) := solarCosHourAngle(
          t=tEst,
          timDifLocCiv=timDifLocCiv,
          lat=lat);
        houAng := Modelica.Math.acos(min(1-1e-12, max(-1+1e-12, cosHouEst)));
        nextSunSet := (iDay+0.5)*86400+houAng*radToSec-timCor;
        found := nextSunSet > tMin;
      end if;
      iDay := iDay+1;
      nIter := nIter+1;
    end while;
  end computeSunSet;

initial equation
  timDifLocCiv=lon*radToSec-timZon;
  nextSunRise=computeSunRise(
    t=time,
    timDifLocCiv=timDifLocCiv,
    lat=lat,
    tMin=time);
  nextSunSet=computeSunSet(
    t=time,
    timDifLocCiv=timDifLocCiv,
    lat=lat,
    tMin=time);

equation
  //When time passes the current sunrise/sunset, output the next sunrise/sunset
  when time >= pre(nextSunRise) then
    nextSunRise=computeSunRise(
      t=time,
      timDifLocCiv=timDifLocCiv,
      lat=lat,
      tMin=time+60);
  end when;
  when time >= pre(nextSunSet) then
    nextSunSet=computeSunSet(
      t=time,
      timDifLocCiv=timDifLocCiv,
      lat=lat,
      tMin=time+60);
  end when;
  sunUp=nextSunSet < nextSunRise;
  annotation (
    defaultComponentName="sunRiseSet",
    Documentation(
      info="<html>
<p>
This block outputs the next sunrise and sunset time.
The sunrise time keeps constant until the model time reaches the next sunrise,
at which time the output gets updated.
Similarly, the output for the next sunset is updated at each sunset.
</p>
<p>
The time zone parameter is based on UTC time; for instance, Eastern Standard Time is -5h.
Note that daylight savings time is not considered in this component.
</p>
<h4>Validation</h4>
<p>
A validation can be found at
<a href=\"modelica://Buildings.Controls.OBC.CDL.Utilities.Validation.SunRiseSet\">
Buildings.Controls.OBC.CDL.Utilities.Validation.SunRiseSet</a>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Anchored solar declination and event search in <code>computeSunRise</code> and <code>computeSunSet</code> to local solar midnight and solar noon with strict future-time filtering.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
January 4, 2022, by Michael Wetter:<br/>
Changed implementation to avoid NaN in OpenModelica.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/2835\">Buildings, issue 2835</a>.
</li>
<li>
November 12, 2020, by Michael Wetter:<br/>
Reformulated to remove dependency to <code>Modelica.Units.SI</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/2243\">Buildings, issue 2243</a>.
</li>
<li>
November 27, 2018, by Kun Zhang:<br/>
First implementation.
This is for
issue <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/829\">829</a>.
</li>
</ul>
</html>"),
    Icon(
      graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,160},{100,106}},
          textColor={0,0,255},
          textString="%name"),
        Ellipse(
          extent={{70,-100},{-70,20}},
          lineColor={238,46,47},
          startAngle=0,
          endAngle=180),
        Line(
          points={{-94,-40},{92,-40},{92,-40}},
          color={28,108,200},
          thickness=0.5),
        Line(
          points={{0,60},{0,32}},
          color={238,46,47}),
        Line(
          points={{60,40},{40,20}},
          color={238,46,47}),
        Line(
          points={{94,-6},{70,-6}},
          color={238,46,47}),
        Line(
          points={{10,10},{-10,-10}},
          color={238,46,47},
          origin={-50,30},
          rotation=90),
        Line(
          points={{-70,-6},{-94,-6}},
          color={238,46,47})}));
end SunRiseSet;
