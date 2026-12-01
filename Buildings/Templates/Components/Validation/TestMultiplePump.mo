within Buildings.Templates.Components.Validation;
model TestMultiplePump
  record PumpCurve
    parameter Modelica.Units.SI.PressureDifference dp[:];
  end PumpCurve;

  parameter Boolean have_pum = false
    annotation(Evaluate=true);
  parameter Integer nPum(start=1)
    annotation (Dialog(enable=have_pum));
  final parameter Integer nPum_actual =
    if have_pum then nPum else 0
    annotation(Evaluate=true);
  parameter Modelica.Units.SI.PressureDifference dp_nominal[nPum_actual](
    start=zeros(nPum_actual))
    annotation (Dialog(enable=have_pum));
  parameter PumpCurve per[max(1, nPum_actual)](
    dp=if have_pum then {{1.14, 1, 0.42} * dp_nominal[i] for i in 1:nPum_actual}
      else [0])
    annotation (Dialog(enable=have_pum));
end TestMultiplePump;
