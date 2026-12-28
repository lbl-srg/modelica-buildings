within Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.Validation;
model WaterBasin "Water basin"
  extends Modelica.Icons.Example;
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.WaterBasin watBas(
    basHei=0.5,
    basBasAre=2,
    mMakUpWat_flow_nominal=0.5,
    dpRecLoo_nominal(displayUnit="Pa") = 40000,
    mRecLoo_flow_nominal=1.261,
    cycCon=4,
    numRecPum=2,
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8
      perRecPum) "Water basin"
                 annotation (Placement(transformation(extent={{60,0},{80,20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Sin mEvaWat_flow(
    amplitude=0.01,
    freqHz=1/86400,
    offset=0.12)
    "Mass flow of water evaporation that leaves the water recirculation loop"
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse wetMod(period=86400)
    "True: the basin is operating on the wet mode; false: the basin is operating on the dry mode"
    annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
equation
  connect(mEvaWat_flow.y, watBas.mEvaWat_flow) annotation (Line(points={{-18,50},
          {20,50},{20,16},{58,16}}, color={0,0,127}));
  connect(wetMod.y, watBas.wetMod) annotation (Line(points={{-18,-30},{20,-30},
          {20,4},{58,4}}, color={255,0,255}));
  annotation (experiment(
      StopTime=86400,
      Interval=60,
      __Dymola_Algorithm="Dassl"),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/Humidifiers/EvaporativeCoolers/BaseClasses/Validation/WaterBasin.mos"
      "Simulate and plot"),
    Documentation(info="<html>
<p>
This model validates
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.WaterBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.WaterBasin</a>.
</p>
<p>
The validation considers the basin operating first in the wet mode and then in the
dry mode, with a time-varying water evaporation rate as input.
</p>
</html>", revisions="<html>
<ul>
<li>
November 27, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end WaterBasin;
