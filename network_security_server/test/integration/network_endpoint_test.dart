import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given NetworkEndpoint', (sessionBuilder, endpoints) {
    test(
      'when calling scanApartment in demo mode then 8 apartment devices and initial incidents are seeded in PostgreSQL',
      () async {
        final snapshot = await endpoints.network.scanApartment(
          sessionBuilder,
          mode: 'demo',
        );
        expect(snapshot.scanMode, 'demo');
        expect(snapshot.devices.length, 8);
        expect(snapshot.incidents.isNotEmpty, isTrue);
        expect(
          snapshot.devices.any((d) => d.name.contains('Apple Watch Ultra')),
          isTrue,
        );
        expect(
          snapshot.devices.any((d) => d.name.contains('Living Room Smart Cam')),
          isTrue,
        );
        expect(
          snapshot.devices.any((d) => d.name.contains('Robot Vacuum')),
          isTrue,
        );
      },
    );

    test(
      'when calling scanApartment in live mode outside development then LIVE LAN returns empty LOCAL-ONLY snapshot for privacy',
      () async {
        final snapshot = await endpoints.network.scanApartment(
          sessionBuilder,
          mode: 'live',
        );
        expect(snapshot.scanMode, 'live');
        expect(snapshot.devices, isEmpty);
        expect(snapshot.incidents, isEmpty);
        expect(snapshot.subnetCidr, 'LOCAL-ONLY');
        expect(snapshot.hostIp, '0.0.0.0');
      },
    );

    test(
      'when toggling quarantine on a device then PostgreSQL state updates and bandwidth drops to 0',
      () async {
        final initial = await endpoints.network.scanApartment(
          sessionBuilder,
          mode: 'demo',
        );
        final target = initial.devices.firstWhere(
          (d) => d.deviceKey == 'smart_cam',
        );
        expect(target.isQuarantined, isFalse);

        final afterQuarantine = await endpoints.network.toggleQuarantine(
          sessionBuilder,
          target.id!,
          true,
        );
        final quarantinedCam = afterQuarantine.devices.firstWhere(
          (d) => d.id == target.id,
        );
        expect(quarantinedCam.isQuarantined, isTrue);
        expect(quarantinedCam.bandwidthMbps, 0.0);

        final afterRestore = await endpoints.network.toggleQuarantine(
          sessionBuilder,
          target.id!,
          false,
        );
        final restoredCam = afterRestore.devices.firstWhere(
          (d) => d.id == target.id,
        );
        expect(restoredCam.isQuarantined, isFalse);
        expect(restoredCam.bandwidthMbps, greaterThan(0.0));
      },
    );
  });
}
