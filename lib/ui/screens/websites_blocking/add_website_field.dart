/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/extensions/ext_num.dart';
import 'package:mindful/core/services/method_channel_service.dart';
import 'package:mindful/providers/restrictions/wellbeing_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/ui/common/styled_text.dart';

/// Inline "Add a website" pill field with an Add button (replaces the old FAB
/// + dialog, matching the Blocking mockup).
class AddWebsiteField extends ConsumerStatefulWidget {
  const AddWebsiteField({super.key});

  @override
  ConsumerState<AddWebsiteField> createState() => _AddWebsiteFieldState();
}

class _AddWebsiteFieldState extends ConsumerState<AddWebsiteField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final url = _controller.text.trim();
    if (url.isEmpty) return;

    final host =
        await MethodChannelService.instance.parseHostFromUrl(url.toLowerCase());
    if (!mounted) return;

    if (host.isNotEmpty && host.contains('.') && !host.contains(' ')) {
      final wellbeing = ref.read(wellBeingProvider);
      if (wellbeing.blockedWebsites.contains(host) ||
          wellbeing.nsfwWebsites.contains(host)) {
        context.showSnackAlert(
          context.locale.add_website_already_exist_snack_alert,
        );
        return;
      }

      ref.read(wellBeingProvider.notifier).insertRemoveBlockedSite(host, true);
      _controller.clear();
      FocusScope.of(context).unfocus();
    } else {
      context.showSnackAlert(
        context.locale.add_website_invalid_url_snack_alert,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final haveAccessibilityPermission = ref.watch(
      permissionProvider.select((v) => v.haveAccessibilityPermission),
    );
    if (!haveAccessibilityPermission) return 0.vBox;

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StyledText(
            "Add a website",
            fontSize: 13,
            fontWeight: FontWeight.w500,
            isSubtitle: true,
          ),
          8.vBox,
          TextField(
            controller: _controller,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              hintText: "example.com",
              contentPadding: const EdgeInsets.fromLTRB(22, 0, 4, 0),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(4),
                child: FilledButton(
                  onPressed: _add,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  child: const Text("Add"),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
