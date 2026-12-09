within Buildings.Electrical.Transmission.LowVoltageCables;
record PvcAl70 "Aluminum cable 70mm^2"
  extends Buildings.Electrical.Transmission.LowVoltageCables.Generic(
    material=Types.Material.Al,
    M=228.1 + 273.15,
    Amp=140,
    RCha=0.443e-003,
    XCha=0.072e-003);
  annotation (Documentation(info="<html>
<p>
Aluminum cable with a cross-sectional area of 70 mm<sup>2</sup>.
This type of cable has the following properties (ampacity per IEC 60364-5-52
Table B.52.4, Method C, and DC resistance at 20 &deg;C per IEC 60228):
</p>
<pre>
Amp  = 140        // Ampacity [A]
RCha = 0.443e-003 // Characteristic resistance [Ohm/m]
XCha = 0.072e-003 // Characteristic reactance [Ohm/m]
</pre>
</html>", revisions="<html>
<ul>
<li>
December 8, 2026, by Michael Wetter:<br/>
Corrected <code>RCha</code> to the IEC 60228 value at 20 &deg;C.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
</li>
<li>
December 5, 2026, by Michael Wetter:<br/>
Added ampacity <code>Amp</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
</li>
<li>
September 24, 2014, by Marco Bonvini:<br/>
Revised structure of the record, now the temperature constant <code>M</code>
is directly specified in the record.
</li>
<li>
Sept 19, 2014, by Marco Bonvini:<br/>
Added User's guide.
</li>
</ul>
</html>"));
end PvcAl70;