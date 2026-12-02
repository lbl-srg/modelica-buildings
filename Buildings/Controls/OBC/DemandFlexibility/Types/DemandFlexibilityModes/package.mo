within Buildings.Controls.OBC.DemandFlexibility.Types;
package DemandFlexibilityModes "Demand flexibility modes"
  constant Integer default = 1 "Default";
  constant Integer loadShed = 2 "Load-shed";
  constant Integer loadRebound = 3 "Load-rebound";
  constant Integer preCool = 4 "Pre-cool";
  constant Integer preHeat = 5 "Pre-heat";

  annotation (Documentation(revisions="<html>
<ul>
<li>
December 01, 2026, by Weiping Huang:<br/>
Separated the pre-condition mode to become the pre-cool mode and the pre-heat mode.
</li>
<li>
June 22, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This package defines integer constants that represent demand flexibility operation
modes. Integer constants are used instead of enumerations because the demand
flexibility control sequences involves changing the demand flexibility operation
modes through time, which requires integer input variables to compare against the
integer constants that represent the demand flexibility operation modes.
</p>
</html>"));
end DemandFlexibilityModes;
