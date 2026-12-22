import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showServerQuotaDialog(String host) =>
    dialogs.showCommonDialog<void>(child: ServerQuotaDialog(host: host));

int? parseResetDay(String text) {
  final day = int.tryParse(text.trim());
  return day != null && day >= 1 && day <= 31 ? day : null;
}

double? parseLimitGb(String text) {
  final limit = double.tryParse(text.trim().replaceAll(',', '.'));
  return limit != null && limit.isFinite && limit > 0 ? limit : null;
}

/// Every digit the limit was saved with, so saving it unchanged keeps it.
String editableGb(double gb) {
  final text = gb.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

String formatGb(num gb) {
  final fixed = gb.toStringAsFixed(1);
  return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
}

class ServerQuotaDialog extends ConsumerStatefulWidget {
  const ServerQuotaDialog({super.key, required this.host});

  final String host;

  @override
  ConsumerState<ServerQuotaDialog> createState() => _ServerQuotaDialogState();
}

class _ServerQuotaDialogState extends ConsumerState<ServerQuotaDialog> {
  final _formKey = GlobalKey<FormState>();
  late final ServerQuota? _quota = ref.read(serverQuotasProvider)[widget.host];
  late final _resetDay = TextEditingController(
    text: '${_quota?.resetDay ?? 1}',
  );
  late final _limit = TextEditingController(
    text: _quota == null ? '' : editableGb(_quota.limitGb),
  );

  @override
  void dispose() {
    _resetDay.dispose();
    _limit.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() != true) return;
    ref
        .read(serverQuotasProvider.notifier)
        .set(
          widget.host,
          resetDay: parseResetDay(_resetDay.text)!,
          limitGb: parseLimitGb(_limit.text)!,
        );
    Navigator.of(context).pop();
  }

  void _remove() {
    ref.read(serverQuotasProvider.notifier).remove(widget.host);
    Navigator.of(context).pop();
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required List<TextInputFormatter> formatters,
    required TextInputType keyboardType,
    required FormFieldValidator<String> validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(label, style: AppTextStyle.footnote.of(context)),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: formatters,
          validator: validator,
          onFieldSubmitted: (_) => _save(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return AlertDialog(
      title: appLocalizations.setTrafficQuota,
      hasFields: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.cancel),
        ),
        if (_quota != null)
          TextButton(onPressed: _remove, child: Text(appLocalizations.remove)),
        TextButton(onPressed: _save, child: Text(appLocalizations.save)),
      ],
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(
              widget.host,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
            _field(
              label: appLocalizations.quotaResetDay,
              controller: _resetDay,
              keyboardType: TextInputType.number,
              formatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              validator: (value) => parseResetDay(value ?? '') == null
                  ? appLocalizations.quotaResetDayInvalid
                  : null,
            ),
            _field(
              label: appLocalizations.quotaLimit,
              controller: _limit,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              formatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(9),
              ],
              validator: (value) => parseLimitGb(value ?? '') == null
                  ? appLocalizations.quotaLimitInvalid
                  : null,
            ),
            Text(
              appLocalizations.quotaLocalOnlyDesc,
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: context.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

Color quotaColor(ColorScheme colorScheme, Color danger, double share) {
  if (share >= 0.9) return danger;
  if (share >= 0.7) return colorScheme.warning;
  return colorScheme.success;
}

String quotaUsedText(
  AppLocalizations appLocalizations,
  ServerQuota quota,
  DateTime at,
) => appLocalizations.quotaUsed(
  formatGb(quota.usedGbAt(at)),
  editableGb(quota.limitGb),
);

/// The share of the period's allowance used at [host], as a bar; nothing for a
/// host with no quota.
class ServerQuotaBar extends ConsumerWidget {
  const ServerQuotaBar({super.key, required this.host});

  static const height = 4.0;

  final String host;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quota = ref.watch(
      serverQuotasProvider.select((quotas) => quotas[host]),
    );
    if (quota == null) return const SizedBox.shrink();
    final colors = SkyColors.of(context);
    final share = quota.shareAt(DateTime.now());
    return Container(
      height: height,
      alignment: AlignmentDirectional.centerStart,
      decoration: ShapeDecoration(color: colors.well, shape: AppShape.full),
      child: FractionallySizedBox(
        widthFactor: share,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: quotaColor(context.colorScheme, colors.danger, share),
            shape: AppShape.full,
          ),
        ),
      ),
    );
  }
}
