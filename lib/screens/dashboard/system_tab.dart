import '../../l10n/app_strings.dart';
import '../../state/language_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'esp_settings_tab.dart';
import 'ota_tab.dart';
import 'terminal_tab.dart';

/// Gom 3 khu vuc ky thuat/it dung hang ngay (Cap Nhat firmware CH32+ESP32,
/// Cai Dat ESP32/WiFi, Terminal) vao 1 muc bottom-nav duy nhat "He Thong",
/// dieu huong bang tab con ben trong - giu bottom nav chinh o muc 5 muc
/// theo chuan Material. [FIX] Tab dau tien truoc day chi co CH32 ("Nap
/// CH32") - gio gop CA ESP32 vao chung 1 tab "Cap Nhat" (xem ota_tab.dart),
/// vi ca 2 chip deu co the OTA tu xa qua MQTT (DOWNLOAD:/ESPOTA:), khong can
/// tach rieng theo chip nua.
class SystemTab extends StatelessWidget {
  const SystemTab({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6))),
            ),
            child: TabBar(
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
              indicatorColor: theme.colorScheme.primary,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              tabs: [
                Tab(text: '🔄 Cập Nhật'.tr(context)),
                Tab(text: '📶 ESP32 & WiFi'),
                Tab(text: '📟 Terminal'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                OtaTab(),
                EspSettingsTab(),
                TerminalTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
