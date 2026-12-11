# Architectural & Requirement Assumptions

1. **Flutter Package Compatibility**:
   - Use `flutter_blue_plus` (latest stable ^1.34+), `drift` + `sqlite3_flutter_libs`, `go_router`, `flutter_riverpod`, `fl_chart`, `web_socket_channel`, `multicast_dns`, `wifi_iot`, `shared_preferences`, `flutter_local_notifications`, `permission_handler`, `csv`, `share_plus`, `pdf`, `printing`, `flutter_animate`.
   - For Bluetooth Classic SPP (Section 2C): No actively maintained cross-platform Flutter package supports Android+iOS SPP cleanly alongside `flutter_blue_plus` without deprecated v1 embedding issues; therefore documented as future work in README and Device screen.

2. **Units & Persistence**:
   - All internal domain calculations use SI/prompt units: ADC `0..4095`, temperature `°C`, time `s` and `min`, exposure `WEU`. Settings allows switching display temperature between `°C` and `°F` without altering domain math.
   - 1 Hz aggregates are persisted in Drift SQLite whenever a session is active (live device or CSV replay marked as replay-only in memory unless imported).

3. **CSV Export / Replay Format**:
   - CSV export writes a header row with timestamp (`tsMs`), sequence (`seq`), 5 raw FSR values (`fsr0..fsr4`), `tempC`, `wet`, `activity`, plus computed `flri` and `ptrMin` for user inspection. Replay reads `tsMs, seq, fsr0..fsr4, tempC, wet, activity` from an exported CSV and feeds them into the exact same `SignalPipeline` as a live transport.

4. **Font Bundling**:
   - Inter font TTF files (`Inter-Regular.ttf`, `Inter-Medium.ttf`, `Inter-SemiBold.ttf`, `Inter-Bold.ttf`) will be downloaded/bundled into `assets/fonts/` and declared in `pubspec.yaml`.

5. **Step Detection & COP Edge Cases**:
   - When total smoothed pressure `sum(s_i) < 1e-6`, COP defaults to foot center `(0.48, 0.50)` (mirrored for left foot) and load distribution % returns `[0, 0, 0, 0, 0]` to avoid division by zero.
   - Forefoot:rearfoot and medial:lateral ratios guard against zero denominator by clamping denominator to `max(denom, 1e-4)` or returning `0.0` when total load is negligible.
