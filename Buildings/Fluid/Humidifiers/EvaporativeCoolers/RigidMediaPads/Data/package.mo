within Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads;
package Data "Package containing data for real rigid media pads"

  annotation (Documentation(info="<html>
<p>
This package contains data for rigid media pads.
</p>
</html>"),
  Icon(graphics={
        Rectangle(
          lineColor={200,200,200},
          fillColor={248,248,248},
          fillPattern=FillPattern.HorizontalCylinder,
          extent={{-100.0,-100.0},{100.0,100.0}},
          radius=25.0),
        Rectangle(
          lineColor={128,128,128},
          extent={{-100.0,-100.0},{100.0,100.0}},
          radius=25.0),
        Ellipse(
          lineColor={102,102,102},
          fillColor={204,204,204},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Sphere,
          extent={{-60.0,-60.0},{60.0,60.0}})}));
end Data;
