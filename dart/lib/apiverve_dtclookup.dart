/// DTC Lookup API client for Dart/Flutter
///
/// DTC Lookup explains OBD-II diagnostic trouble codes such as P0301 or U0100. It returns the code's system and standard title, which warning light it turns on, and on paid plans the full description, likely causes ranked by likelihood, symptoms, repair difficulty, estimated cost and labor hours, and related codes. Carmaker codes cover 73 car, truck, bus and motorcycle makes, plus VW 5-digit VCDS codes (00532), BMW hex codes (2A82), Tesla alerts and J1939 truck faults (SPN 110 FMI 0).
///
/// For more information, visit: https://apiverve.com/marketplace/dtclookup?utm_source=dart&utm_medium=referral&utm_content=readme
library apiverve_dtclookup;

export 'src/client.dart';
export 'src/models.dart';
