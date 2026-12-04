import 'package:flutter/material.dart';
import 'package:code_way/MVVM/model/mydata.dart';
import 'package:code_way/core/models/client_model.dart';
import 'package:code_way/core/utils/validators.dart';

class ClientLinkOption {
  final String label;
  final String subtitle;
  final IconData icon;
  final String? assetIconPath;
  final Color accentColor;
  final String url;

  const ClientLinkOption({
    required this.label,
    required this.subtitle,
    required this.icon,
    this.assetIconPath,
    required this.accentColor,
    required this.url,
  });
}

class ClientNavigationHandler {
  static List<ClientLinkOption> availableLinks(ClientModel client) {
    final options = <ClientLinkOption>[];

    final play = client.playStoreUrl.trim();
    if (play.isNotEmpty &&
        AppValidators.isValidLaunchUrl(play, allowMailTel: false)) {
      options.add(
        ClientLinkOption(
          label: 'Google Play',
          subtitle: 'View Android app on Play Store',
          icon: Icons.shop_outlined,
          assetIconPath: 'assets/images/playstore_icon.png',
          accentColor: const Color(0xFF16A34A),
          url: play,
        ),
      );
    }

    final appStore = client.appStoreUrl.trim();
    if (appStore.isNotEmpty &&
        AppValidators.isValidLaunchUrl(appStore, allowMailTel: false)) {
      options.add(
        ClientLinkOption(
          label: 'App Store',
          subtitle: 'View iOS app on Apple App Store',
          icon: Icons.apple,
          accentColor: const Color(0xFF0F172A),
          url: appStore,
        ),
      );
    }

    final website = client.websiteUrl.trim();
    if (website.isNotEmpty &&
        AppValidators.isValidLaunchUrl(website, allowMailTel: false)) {
      options.add(
        ClientLinkOption(
          label: 'Website',
          subtitle: 'Open official website',
          icon: Icons.language_outlined,
          accentColor: const Color(0xFF2563EB),
          url: website,
        ),
      );
    }

    return options;
  }

  static Future<void> handleClientTap(
    BuildContext context,
    ClientModel client,
  ) async {
    final links = availableLinks(client);
    if (links.isEmpty) return;

    if (links.length == 1) {
      await _launchSafely(context, links.first.url);
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => _ClientLinksDialog(
        clientName: client.name,
        options: links,
        onSelect: (option) async {
          Navigator.of(ctx).pop();
          await _launchSafely(context, option.url);
        },
      ),
    );
  }

  static Future<void> _launchSafely(BuildContext context, String url) async {
    try {
      await Mydata.launchUrlLink(url);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open link right now.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

class _ClientLinksDialog extends StatelessWidget {
  final String clientName;
  final List<ClientLinkOption> options;
  final ValueChanged<ClientLinkOption> onSelect;

  const _ClientLinksDialog({
    required this.clientName,
    required this.options,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 16,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 410),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.open_in_new_rounded,
                      size: 19,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          clientName.isNotEmpty ? clientName : 'Open Link',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Choose a platform to open',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 16),
              ...List.generate(options.length, (i) {
                final option = options[i];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: i == options.length - 1 ? 0 : 10,
                  ),
                  child: Material(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      hoverColor: option.accentColor.withValues(alpha: 0.06),
                      splashColor: option.accentColor.withValues(alpha: 0.12),
                      onTap: () => onSelect(option),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: option.assetIconPath != null
                                    ? Colors.white
                                    : option.accentColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(11),
                                border: option.assetIconPath != null
                                    ? Border.all(color: const Color(0xFFE2E8F0))
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: option.assetIconPath != null
                                  ? Image.asset(
                                      option.assetIconPath!,
                                      width: 24,
                                      height: 24,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Icon(
                                        option.icon,
                                        size: 22,
                                        color: option.accentColor,
                                      ),
                                    )
                                  : Icon(
                                      option.icon,
                                      size: 22,
                                      color: option.accentColor,
                                    ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    option.label,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    option.subtitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
