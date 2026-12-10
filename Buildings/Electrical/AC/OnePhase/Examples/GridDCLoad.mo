within Buildings.Electrical.AC.OnePhase.Examples;
model GridDCLoad "Model of a DC load connected to the grid"
  extends Modelica.Icons.Example;
  Buildings.Electrical.AC.OnePhase.Sources.Grid
               grid(
    f=60,
    phiSou=0,
    V=120)
    annotation (Placement(transformation(extent={{-80,-20},{-60,0}})));
  Buildings.Electrical.AC.OnePhase.Conversion.ACDCConverter
                                                   idealACDCConverter1(
                               eta=0.9,
    ground_AC=false,
    conversionFactor=12/120)
    annotation (Placement(transformation(extent={{-50,-40},{-30,-20}})));
  Buildings.Electrical.DC.Loads.Resistor    resistor(R=1, V_nominal=12)
                                                          annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        origin={10,-30})));
equation
  connect(grid.terminal, idealACDCConverter1.terminal_n) annotation (Line(
      points={{-70,-20},{-70,-30},{-50,-30}},
      color={0,120,120},
      smooth=Smooth.None));
  connect(idealACDCConverter1.terminal_p, resistor.terminal) annotation (Line(
      points={{-30,-30},{0,-30}},
      color={0,0,255},
      smooth=Smooth.None));
  annotation (experiment(
      StopTime=1.0,
      Tolerance=1e-6),
    __Dymola_Commands(file=
          "modelica://Buildings/Resources/Scripts/Dymola/Electrical/AC/OnePhase/Examples/GridDCLoad.mos"
        "Simulate and plot"),
Documentation(info="<html>
<p>
This example illustrates a DC resistive load connected to a single-phase AC
grid through an AC/DC converter.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Replaced unrelated copy-pasted documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
January 2, 2013, by Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));
end GridDCLoad;
