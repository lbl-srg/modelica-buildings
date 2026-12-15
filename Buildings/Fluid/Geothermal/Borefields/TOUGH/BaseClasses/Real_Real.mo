within Buildings.Fluid.Geothermal.Borefields.TOUGH.BaseClasses;
model Real_Real
  "Block that exchanges a vector of real values with a Python function"
  extends Modelica.Blocks.Interfaces.DiscreteBlock(
    startTime=0,
    firstTrigger(fixed=true, start=false));

  parameter String moduleName
    "Name of the python module that contains the function";
  parameter String functionName=moduleName "Name of the python function";

  parameter Integer nDblWri(min=1) "Number of double values to write to Python";
  parameter Integer nDblRea(min=1)
    "Number of double values to be read from the Python";
  final parameter Integer nStrWri(min=0)=1
     "Number of strings to write to Python";
  parameter String  strWri[max(1, nStrWri)]={""} "String values to write"
    annotation (Dialog(enable=nStrWri>0));
  parameter Integer flag = 0
    "Flag for double values (0: use current value, 1: use average over interval, 2: use integral over interval)";
  final parameter Integer flaDblWri[nDblWri] = fill(flag, nDblWri)
    "Flag for double values (0: use current value, 1: use average over interval, 2: use integral over interval)";

  parameter Boolean passPythonObject = false
    "Set to true if the Python function returns and receives an object, see User's Guide";

  Modelica.Blocks.Interfaces.RealInput uR[nDblWri]
    "Real inputs to be sent to Python"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput yR[nDblRea]
    "Real outputs received from Python"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

  Real uRInt[nDblWri] "Value of integral";
  Real uRIntPre[nDblWri] "Value of integral at previous sampling instance";
  Real uRWri[nDblWri] "Value to be sent to Python";
  Real uRWri_temp[nDblWri] "Internal value";
protected
  Buildings.Utilities.IO.Python_3_12.Functions.BaseClasses.PythonObject pytObj=
    Buildings.Utilities.IO.Python_3_12.Functions.BaseClasses.PythonObject()
    "Python object, used to avoid instantiating Python in each call, and to pass python object if passPythonObject=true";
initial equation
   uRWri    =  pre(uR);
   uRWri_temp = pre(uR);
   uRInt    =  zeros(nDblWri);
   uRIntPre =  zeros(nDblWri);
   for i in 1:nDblWri loop
     assert(flaDblWri[i]>=0 and flaDblWri[i]<=2,
        "Parameter flaDblWri out of range for " + String(i) + "-th component.");
   end for;
   // The assignment of yR avoids the warning
   // "initial conditions for variables of type Real are not fully specified".
   // At startTime, the sampleTrigger is true and hence this value will
   // be overwritten.
   yR = zeros(nDblRea);
equation
   for i in 1:nDblWri loop
      der(uRInt[i]) = if (flaDblWri[i] > 0) then uR[i] else 0;
   end for;

  when {sampleTrigger} then
     // Compute value that will be sent to Python
      for i in 1:nDblWri loop
        if (flaDblWri[i] == 0) then
          uRWri_temp[i] = pre(uR[i]);
          uRWri[i] = pre(uR[i]);                 // Send the current value.
        else
          if (time > startTime) then
            uRWri_temp[i] = uRInt[i] - pre(uRIntPre[i]); // Integral over the sampling interval
            if (flaDblWri[i] == 2) then
              uRWri[i] = uRWri_temp[i];
            else
              uRWri[i] = uRWri_temp[i]/samplePeriod;  // Average value over the sampling interval
            end if;
          else
            uRWri[i] = pre(uR[i]);
            uRWri_temp[i] = pre(uR[i]);
          end if;
        end if;
      end for;
    // Exchange data
    yR = Buildings.Utilities.IO.Python_3_12.Functions.exchange(
      moduleName=moduleName,
      functionName=functionName,
      dblWri=uRWri,
      intWri={0},
      nDblWri=nDblWri,
      nDblRea=nDblRea,
      nIntWri=0,
      nIntRea=0,
      nStrWri=nStrWri,
      strWri=strWri,
      pytObj=pytObj,
      passPythonObject = passPythonObject);
    // Store current value of integral
    uRIntPre= uRInt;
  end when;

  annotation (defaultComponentName="pyt",
 Icon(coordinateSystem(
          preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={Bitmap(
            extent={{-88,82},{80,-78}}, fileName="modelica://Buildings/Resources/Images/Utilities/IO/Python_3_12/python.png")}),
    Documentation(info="<html>
<p>
Block that exchanges data with a Python function that does not need to pass
an object from one call to the next.
</p>
<p>
For each element in the input vector <code>uR[nDblWri]</code>,
the value of the flag <code>flaDblWri[nDblWri]</code> determines whether
the current value, the average over the sampling interval or the integral
over the sampling interval is sent to Python. The following three options are allowed:
</p>
<br/>
<table summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\" style=\"border-collapse:collapse;\">
<tr>
<td>
flaDblWri[i]
</td>
<td>
Value sent to Python
</td>
</tr>
<tr>
<td>
0
</td>
<td>
Current value of uR[i]
</td>
</tr>
<tr>
<td>
1
</td>
<td>
Average value of uR[i] over the sampling interval
</td>
</tr>
<tr>
<td>
2
</td>
<td>
Integral of uR[i] over the sampling interval
</td>
</tr>
</table>
<p>
If the function needs to pass an object from one invocation to the
next, set <code>passPythonObject = true</code>.
Otherwise, leave it at its default value <code>passPythonObject = false</code>.
</p>
<p>
Note that the model is same as
<a href=\"modelica://Buildings.Utilities.IO.Python_3_12.Real_Real\">
Buildings.Utilities.IO.Python_3_12.Real_Real</a>,
except the model propagates the parameters for strings writing to Python.
</p>
</html>", revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Checked <code>time &gt; startTime</code> instead of <code>time &gt; 0</code>
when computing interval integrals and averages.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
June 23, 2026, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end Real_Real;