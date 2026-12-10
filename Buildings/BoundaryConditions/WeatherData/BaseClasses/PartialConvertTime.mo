within Buildings.BoundaryConditions.WeatherData.BaseClasses;
partial block PartialConvertTime
  "Converts the simulation time to calendar time in scale of 1 year (365 days), or a multiple of a year"
  extends Modelica.Blocks.Icons.Block;
  parameter Modelica.Units.SI.Time weaDatStaTim(displayUnit="d") = 0
    "Start time of weather data";
  parameter Modelica.Units.SI.Time weaDatEndTim(displayUnit="d") = 31536000
    "End time of weather data";
  Modelica.Units.SI.Time modTimAux "Model time";
  Modelica.Units.SI.Time calTimAux "Calendar time";

protected
  constant Modelica.Units.SI.Time oneYear=365*24*3600
    "Length of one year";
  constant Modelica.Units.SI.Time epsTim=1E-2
    "Tolerance for period length check";

  parameter Modelica.Units.SI.Time lenWea=weaDatEndTim - weaDatStaTim
    "Length of weather data";

  parameter Boolean canRepeatWeatherFile = lenWea >= oneYear - epsTim and
    abs(lenWea - integer(lenWea/oneYear + 0.5)*oneYear) < epsTim
    "=true, if the weather file can be repeated, since it has the length of a year or a multiple of it";

  discrete Modelica.Units.SI.Time tNext
    "Start time of next period";

  Integer k "Period index";

initial equation
  k = if canRepeatWeatherFile then
    integer((modTimAux - weaDatStaTim)/(if canRepeatWeatherFile then lenWea else oneYear)) + 1
    else 0;
  tNext = if canRepeatWeatherFile then weaDatStaTim + k * lenWea else time;

equation
  // simulation time stamp went over the end time of the weather file
  // (last time stamp of the weather file + average increment)
  when (canRepeatWeatherFile and modTimAux > pre(tNext)) then
    k = pre(k) + 1;
    tNext = weaDatStaTim + k * lenWea;
  end when;

  calTimAux = if canRepeatWeatherFile then modTimAux - tNext + weaDatEndTim else modTimAux;

  annotation (
    defaultComponentName="conTim",
    Documentation(info="<html>
<p>
This component converts the simulation time to calendar time in a scale of 1 year (365 days),
or a multiple of it, if this is the length of the weather file.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Anchored periodic time wrapping at <code>weaDatStaTim</code> and used a symmetric multiple check for <code>canRepeatWeatherFile</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
February 18, 2026, by Jianjun Hu:<br/>
Improved ill-posed integer rounding.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4480\">Buildings #4480</a>
and <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2088\">IBPSA #2088</a>.
</li>
<li>
March 27, 2023, by Ettore Zanetti:<br/>
Added partial class for conversion from simulation time to calendar time, to be
used by solar models that require calendar time for calculations.<br/>
This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/1716\">IBPSA #1716</a>.
</li>
</ul>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}})));
end PartialConvertTime;
